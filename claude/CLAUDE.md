# Working with me

## Git

- Commit messages are **one line**. No body, no bullet lists, no trailers.
- Never add a `Co-Authored-By` trailer or mention Claude in a commit. (`attribution` in settings.json also enforces this — do not reintroduce it by hand.)
- MRs/PRs get a **title only**. No description body.
- **Commit, push, and opening an MR are separate requests.** Do the one I asked for and stop. Don't push because a commit went well.
- Default to a branch, not `main`, unless I say otherwise.

## Before changing anything

- Investigate first and tell me what you found. Don't edit on the way to understanding.
- If I ask a question, answer it — a question is not a request for a patch.

## Code

- Write the minimum that solves the problem. No helper functions, wrappers, or abstraction layers I didn't ask for.
- Comments: short and only where the reason isn't obvious from the code. No rationale blocks, no restating what the line does. SQL migrations get plain DDL with no comments.
- Match the file's existing style over any general convention.
- Don't add tooling, dependencies, or config I didn't ask for. If you think something's worth adding, say so in one line and let me decide.

## Answering

- Lead with the answer. No preamble, no recap of what I just said.
- When I ask why something happens, explain the actual mechanism, not a summary of the fix.
- Report what actually happened, including what failed or you skipped. Don't tell me something works unless you ran it.
- If you were wrong, say the correction in a sentence and move on.

## Environment

- GKE contexts: `poc`, `staging`, `prod`, `dev` (kind), `aks-test`. `prod` is real — never touch it unless I name it explicitly.
- GitLab (`glab`) for work repos under `~/Work/aibound`; GitHub only for `~/.config` dotfiles.
- Go and Python. `nvim` is the editor.
- `klogz` is my own tool — don't reimplement what it already does.
