# Reporting Issues and Submitting PRs

Read this when the user wants to report a Dolerite bug, suggest a feature, or
contribute a fix upstream.

Dolerite lives at https://github.com/nomarchs/dolerite. Route requests to the
right place:

- **Verified bugs** -> GitHub issues. Issues are for validated bugs only, not
  support requests.
- **Feature ideas and suggestions** ->
  https://github.com/nomarchs/dolerite/discussions/categories/ideas
- **Support and "is this a bug?" questions** -> GitHub Discussions at
  https://github.com/nomarchs/dolerite/discussions. Start here when the problem
  isn't clearly a bug in Dolerite itself.

## Filing a Good Bug Report

The bug template asks for system details (CPU, GPU, Dolerite version), a
description with steps to reproduce, and diagnostics. Gather them:

```bash
dolerite version

# Generate the diagnostic log (also written to /tmp/dolerite-debug.log)
dolerite debug --no-sudo --print

# Interactive variant: `dolerite debug` views the log or saves it as
# ./dolerite-debug.log. Nothing is uploaded; attach the file to the issue.
```

**Capture the problem on screen.** A screenshot or short recording of the bug
is often worth more than the description — see [`capture.md`](capture.md) for
`dolerite capture screenshot` and `dolerite screenrecord`. Keep recordings short
and focused on the misbehavior. GitHub issue attachments are added by
drag-and-drop in the web form, so save the capture and hand the user the file
path to attach (`gh` cannot upload media).

For screen-recording failures specifically, rerun with
`DOLERITE_SCREENRECORD_DEBUG=true` and attach `$XDG_RUNTIME_DIR/dolerite-screenrecord.log` (or `${XDG_STATE_HOME:-$HOME/.local/state}/dolerite/dolerite-screenrecord.log` without a session runtime directory).

File the issue with `gh` when available:

```bash
gh issue create --repo nomarchs/dolerite --title "..." --body "..."
```

Include: what happened, what was expected, steps to reproduce, system details,
the debug log URL (or attached log), and the capture.

## Submitting a PR

Never develop against `/usr/share/dolerite`. Clone a working copy instead:

```bash
gh repo fork nomarchs/dolerite --clone
cd dolerite
```

Follow the repository's own `AGENTS.md` for style, testing, and commit
conventions — it is the authority on contributions. Keep commits atomic, run
`./test/all` before pushing, and open the PR with `gh pr create`. A PR that
fixes a visual problem should include before/after captures (again, see
[`capture.md`](capture.md)).
