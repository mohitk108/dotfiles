---
description: Branch, single-line commit, push, then MR with a title only
---

Ship the current work. $ARGUMENTS

Steps, in order. Stop and report if any step fails — do not improvise past a failure.

1. `git status` and `git diff` to see what's actually changed. Show me a one-line summary of the change before committing.
2. If on `main` (or the repo's default branch), create a branch first. Name it after the change, not after a ticket you're guessing at.
3. Stage the relevant files. Do **not** `git add -A` blindly — call out anything unrelated that's dirty and leave it alone.
4. Commit with **exactly one** `-m`, one line, no body, no trailers, no `Co-Authored-By`, no mention of Claude.
5. Push.
6. If a push to a protected branch is rejected, open an MR instead: `glab mr create --title "..."` with **no `--description`**.
7. Before finishing, check the MR won't conflict: `git fetch origin && git merge-tree $(git merge-base HEAD origin/<default>) HEAD origin/<default>` — or a plain `--no-commit --no-ff` dry-run merge — and tell me if it would conflict. Past MRs built on top of an unmerged MR have conflicted on merge; catch that here.

Report the branch name, the commit subject, and the MR URL if one was created.

Never force-push. If a rebase looks needed, tell me and stop.
