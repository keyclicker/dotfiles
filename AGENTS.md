# Dotfiles

## `local-master`

The main worktree (`$DOTFILES`) is live config. It may sit on
`local-master`: `origin/master` plus PR branches that aren't merged yet.

- Never commit on it, push it, or PR from it. Block pushes:
  `git config branch.local-master.pushRemote no_push`.
- After opening or updating a dotfiles PR, merge its branch into it.
- Sync by merging `origin/master`. Once they are equal, reset to it.
- `dots upgrade` fails while it diverges. That's expected.
