# ─── AIBound: port-forwards, db tunnels, service helpers ────────────────
# Moved from ~/.zshrc:17-48, 100-101, 107-114, 134-138, 329-490
# The port-forward / tunnel machinery below is carried over as-is; only the
# proddb -> stagingdb rename is new. See the note at "db tunnels".

# ─── postgres client defaults (non-secret) ──────────────────────────────
# PGPASSWORD lives in ~/.config/zsh/.zshrc.secrets, not here.
export PGUSER=aibuser
export PGHOST=localhost
export PGPORT=5432
export PGDATABASE=aibound

# ─── scan ids / long runs ───────────────────────────────────────────────
newscan() {
  local uuid
  uuid=$(uuidgen | tr '[:upper:]' '[:lower:]')
  export SCAN_ID="$uuid"
  echo "SCAN_ID set to $SCAN_ID"
}

runlong() {
  newscan
  logdir="logs"
  mkdir -p "$logdir"
  logfile="$logdir/run_$(date +%Y%m%d_%H%M%S).log"

  echo "Logging to $logfile"

  caffeinate -dimsu "$@" > "$logfile" 2>&1 &
  cmd_pid=$!

  echo "PID: $cmd_pid"

  # Follow log in background
  tail -f "$logfile" &
  tail_pid=$!

  # Kill both on Ctrl+C
  trap "kill $cmd_pid $tail_pid 2>/dev/null" INT TERM

  # Wait for main command to finish
  wait $cmd_pid

  # Stop tail once command finishes
  kill $tail_pid 2>/dev/null
}

# ─── service helpers ────────────────────────────────────────────────────
# FIXED: `sc` pointed at ~/Work/scripts, which no longer exists. The real
# path is ~/Work/aibound/scripts.
alias sc="cd ~/Work/aibound/scripts/"

# `rds` used to be `~/Work/scripts/run_discovery.sh`. That whole directory is
# gone from this machine and the script was never migrated into
# ~/Work/aibound/scripts (an nvim undo file at
# .local/state/nvim/undo/%Users%gynnko%Work%scripts%run_discovery.sh is the
# only trace left). Rather than alias a path that cannot resolve, look in the
# plausible locations and say so plainly if it is missing.
rds() {
  local candidates=(
    "$HOME/Work/aibound/scripts/run_discovery.sh"
    "$HOME/Work/aibound/discovery/run_discovery.sh"
    "$HOME/Work/aibound/discovery/scripts/run_discovery.sh"
    "$HOME/Scripts/run_discovery.sh"
  )
  local c
  for c in "${candidates[@]}"; do
    [[ -x "$c" ]] && { "$c" "$@"; return $? }
  done
  print -ru2 -- "rds: run_discovery.sh not found on this machine. Looked in:"
  printf '  %s\n' "${candidates[@]}" >&2
  print -ru2 -- "It used to live in ~/Work/scripts/, which no longer exists."
  print -ru2 -- "If it survives on your other machine, drop it in ~/Work/aibound/scripts/."
  return 127
}
alias upk8s="python3 ~/Scripts/update-images.py"
# $PGWEB_URL is set in .zshrc.secrets (it embeds a password).
alias pgweb='./pgweb --url "$PGWEB_URL"'

# Individual service forwards (kept — muscle memory). `port-forward-all`
# below starts the whole set at once.
alias appclassifypfwd="kubectl port-forward svc/app-classification-service 8080:80 -n app-classification"
alias appriskpfwd="kc port-forward svc/risk-analyser-service 8081:80 -n nucleus-risk-analyser"
alias nwclassifypfwd="kubectl port-forward svc/network-analyser-service 8082:80 -n nucleus-network-analyser"
alias nwriskpfwd="kubectl port-forward svc/network-risk-analyser-service 8083:80 -n nucleus-network-risk-analyser"

# ─── db tunnel entrypoints ──────────────────────────────────────────────
# RENAMED: the old `proddb` tunnelled to bastion-staging in project
# aibound-staging — it is a *staging* tunnel, not prod. `proddb` is kept
# below as a warning shim so muscle memory doesn't break silently.
alias pocdb='gcloud compute ssh --zone "us-central1-b" "bastion-host-1" --tunnel-through-iap --project "aibound-poc" -- -N -L 5433:10.0.32.69:5432'
alias stagingdb='gcloud compute ssh --zone "us-central1-f" "bastion-staging" --tunnel-through-iap --project "aibound-staging"  -- -N -L 9998:10.0.32.7:5432'

proddb() {
  print -ru2 -- "!! 'proddb' is deprecated — it tunnels to bastion-staging in"
  print -ru2 -- "   project aibound-staging, i.e. STAGING, not prod."
  print -ru2 -- "   Use 'stagingdb'. Running it for you this time."
  stagingdb
}

# ─── shared helpers for backgrounded forwards ────────────────────────────
# Tag each line of a background forward's stderr and put it on *this*
# terminal, so failures are visible instead of buried in a log file.
_pf_tag() {
  local name="$1" line
  while IFS= read -r line; do
    print -ru2 -- "[$name] $line"
  done
}

# True if something is already listening on the given localhost port.
_pf_listening() { nc -z -G 1 localhost "$1" 2>/dev/null }

# Poll until the port answers. Gives up early if the forward's pid dies, so a
# broken tunnel reports immediately instead of burning the whole timeout.
_pf_wait_port() {
  local port="$1" pid="$2" timeout="${3:-40}" i
  for (( i = 0; i < timeout; i++ )); do
    _pf_listening "$port" && return 0
    if [[ -n "$pid" ]] && ! kill -0 "$pid" 2>/dev/null; then return 1; fi
    sleep 1
  done
  return 1
}

# Name any tracked pid that died on startup. Its stderr is already on the
# terminal above, so this just points at the casualty.
_pf_report_dead() {
  local pidfile="$1" pid name rc=0
  [[ -s "$pidfile" ]] || return 0
  while read -r pid name; do
    if ! kill -0 "$pid" 2>/dev/null; then
      print -ru2 -- "  [failed] $name — exited during startup (see [$name] error above)"
      rc=1
    fi
  done < "$pidfile"
  return $rc
}

# ─── discovery: port-forwards ────────────────────────────────────────────
# One function instead of firing pfwd/appclassifypfwd/appriskpfwd/etc by hand.
# Covers every classify/risk/mcp/skill service discovery/.env expects.
# DB tunnels are NOT started here — use `all-db-up` for those.
DISCOVERY_PF_DIR="$HOME/.discovery-port-forwards"
DISCOVERY_PF_PIDFILE="$DISCOVERY_PF_DIR/pids"

port-forward-all() {
  mkdir -p "$DISCOVERY_PF_DIR"
  : > "$DISCOVERY_PF_PIDFILE"

  _pf_start() {
    local name="$1"; shift
    # stdout is chatty ("Handling connection for ...") -> log file.
    # stderr is what you actually need to see -> terminal.
    "$@" > "$DISCOVERY_PF_DIR/$name.log" 2> >(_pf_tag "$name") &
    print -r -- "$! $name" >> "$DISCOVERY_PF_PIDFILE"
  }

  _pf_start classify    kubectl port-forward -n app-classification svc/app-classification-service 8080:80
  _pf_start app-risk    kubectl port-forward -n nucleus-risk-analyser svc/risk-analyser-service 8081:80
  _pf_start nw-classify kubectl port-forward -n nucleus-network-analyser svc/network-analyser-service 8082:80
  _pf_start nw-risk     kubectl port-forward -n nucleus-network-risk-analyser svc/network-risk-analyser-service 8083:80
  _pf_start mcp-target  kubectl port-forward -n nucleus-mcp-target svc/mcp-target-service 8084:80
  _pf_start skill-risk  kubectl port-forward -n nucleus-skill-scanner svc/skill-scanner-service 8085:80
  _pf_start nats        kubectl port-forward -n nats svc/nats 4222:4222

  unset -f _pf_start
  sleep 2
  print -r -- "Started $(wc -l < "$DISCOVERY_PF_PIDFILE" | tr -d ' ') port-forwards."
  _pf_report_dead "$DISCOVERY_PF_PIDFILE"
  local rc=$?
  port-forward-status
  return $rc
}

port-forward-stop() {
  if [[ -f "$DISCOVERY_PF_PIDFILE" ]]; then
    awk '{print $1}' "$DISCOVERY_PF_PIDFILE" | xargs kill 2>/dev/null
    rm -f "$DISCOVERY_PF_PIDFILE"
    print -r -- "Stopped discovery port-forwards."
  else
    print -r -- "No tracked discovery port-forwards."
  fi
}

port-forward-status() {
  local pair port name
  for pair in 8080:classify 8081:app-risk 8082:nw-classify 8083:nw-risk 8084:mcp-target 8085:skill-risk 4222:nats; do
    port="${pair%%:*}"; name="${pair##*:}"
    if _pf_listening "$port"; then
      print -r -- "  [up]   $name (localhost:$port)"
    else
      print -r -- "  [down] $name (localhost:$port)"
    fi
  done
}

# ─── db tunnels ──────────────────────────────────────────────────────────
# `all-db-up` backgrounds the same `pocdb` (5433) and `stagingdb` (9998) IAP
# tunnels you'd otherwise run by hand in two terminals. All output goes to
# this terminal — no log files — so gcloud/ssh errors are immediately visible.
DB_TUNNEL_PIDFILE="$HOME/.db-tunnels-pids"

all-db-up() {
  : > "$DB_TUNNEL_PIDFILE"
  local poc_pid="" staging_pid="" rc=0

  if _pf_listening 5433; then
    print -r -- "  [skip] pocdb  — localhost:5433 already in use"
  else
    pocdb  < /dev/null > >(_pf_tag pocdb)  2> >(_pf_tag pocdb) &
    poc_pid=$!
    print -r -- "$poc_pid pocdb" >> "$DB_TUNNEL_PIDFILE"
  fi

  if _pf_listening 9998; then
    print -r -- "  [skip] stagingdb — localhost:9998 already in use"
  else
    stagingdb < /dev/null > >(_pf_tag stagingdb) 2> >(_pf_tag stagingdb) &
    staging_pid=$!
    print -r -- "$staging_pid stagingdb" >> "$DB_TUNNEL_PIDFILE"
  fi

  # IAP negotiation can take 20s+. Poll for the listener rather than guessing
  # with a fixed sleep, which reported [down] on tunnels that were merely slow.
  # gcloud's "Existing host keys found" / NumPy notes on stderr are harmless.
  _pf_wait_port 5433 "$poc_pid"     || rc=1
  _pf_wait_port 9998 "$staging_pid" || rc=1

  _pf_report_dead "$DB_TUNNEL_PIDFILE" || rc=1
  all-db-status
  return $rc
}

all-db-down() {
  if [[ -f "$DB_TUNNEL_PIDFILE" ]]; then
    local pid name
    # Kill the whole process group: gcloud forks an `ssh` child that shares its
    # pgid and would otherwise survive and keep holding the port.
    while read -r pid name; do
      kill -TERM -"$pid" 2>/dev/null || kill -TERM "$pid" 2>/dev/null
    done < "$DB_TUNNEL_PIDFILE"
    rm -f "$DB_TUNNEL_PIDFILE"
    print -r -- "Stopped db tunnels."
  else
    print -r -- "No tracked db tunnels."
  fi
}

all-db-status() {
  local pair port name
  for pair in 5433:pocdb 9998:stagingdb; do
    port="${pair%%:*}"; name="${pair##*:}"
    if _pf_listening "$port"; then
      print -r -- "  [up]   $name (localhost:$port)"
    else
      print -r -- "  [down] $name (localhost:$port)"
    fi
  done
}
