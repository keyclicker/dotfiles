---
name: catch-up
description: Trigger this if the user says 'catch up' or 'catch me up'.
---

# Catch Up

Get the user back into flow on an old thread with minimal cognitive load, or
clear it out if the work is no longer needed.

First verify live state (latest `origin`/GitHub, or current files for non-git
threads). Recommend **DROP** only when clearly obsolete; otherwise **CONTINUE**.

- **Authorized:** rebasing this thread's own open PRs (`--force-with-lease`
  against the fetched head after checking base for conceptual conflicts; stop
  if it no longer fits or checks fail), removing clean merged worktrees with
  no unpushed commits, unwatching merged/closed PRs, and stopping task-started
  processes strictly by recorded handle (never by port/pattern; leave dirty
  edits untouched).
- **Propose first:** closing open PRs/issues and settling the thread.
- **On DROP:** give a one-line reason, note any cleanup done, and propose
  closing/settling (skip the 4-bullet summary).
- **On CONTINUE (15-second scan, no commit play-by-play):**
  - **What this is:** one sentence on the problem and why it still matters.
  - **Where it's at:** what's built, links/paths, rebase/CI/review state.
  - **What's left:** 1–3 bullets on real blockers or remaining work.
  - **Next step:** one concrete action or decision, recommendation first.
