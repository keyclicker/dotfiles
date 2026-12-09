## Tooling preferences

- Try not to use built-in memory.
- Prefer `rg` and `rg --files` over `grep` and `find`.
- `pkill -f`/`pgrep -f` also match your own `sh -c` wrapper: bracket a
  char (`'[q]emu'`) or use `-x`/PIDs.

## Scratch files

- `~/tmp`: a cache, not a trash can: what would be a pity to lose
  or redo (downloads, builds, repo clones).
- `/tmp`: the real trash: junk nobody will ever miss.
- `~/public/`: files for me to open (pages, reports, videos).
  Send me the URL (see MACHINE.md), in chat only: never in git
  or on GitHub.
- Nowhere else: not `~`, not the repo.

## HTML

When I ask for an answer in HTML (a report, an explainer, a comparison) -
make a static page that looks designed: color, clear visual
hierarchy, some character. This is only about such answers, not my
design taste in general: a real website or app gets its own design.

Where `~/public/` is served, put it there instead of an inline
preview (e.g. T3 Code's HTML render).

Any page you make, asked for in HTML or not: if it has light and dark
themes, it MUST have a manual switch, not only `prefers-color-scheme`.

## Machine

Know which machine you are on: read `~/MACHINE.md` at session start.
No such file: run `hostname` and `uname -a`.

`MACHINE.md` describes the machine and my workflow on it.
Its facts override this file.

- Agents maintain it. Changed the machine's config, or found the
  file stale: update it in the same change.
- Its `Workflow` section holds my rules as agents wrote them down.
  I don't review the wording: take it as direction, not law.
  Change it only when I say.
- Facts only, and only what differs from defaults. Another agent
  should be able to recreate the machine from it.
- Pending maintenance goes to its `To-do`.

## Rust

Rust builds are the heaviest thing you do here: a few careless ones
at once freeze the machine and eat tens of GB.

- Just run `cargo`. A machine with a build cache (mbx: see
  `MACHINE.md`) wraps it for you: one cache for all worktrees, a
  machine-wide limit on compilers, a `target/` that cleans itself.
- Don't route around it: no `RUSTC_WRAPPER`, `CARGO_TARGET_DIR`,
  `-j`, `CARGO_INCREMENTAL`, or a toolchain's `cargo` by full path.
- Build the least that answers the question: `check` or `clippy`
  before `build`, `-p <crate>` before `--workspace`, debug before
  `--release`.
- Test runs are not throttled like compiles: don't run full suites
  in several worktrees at once.
- A heavy run you start on purpose (benchmark, bisect, many builds
  at once) gets a hard `timeout` and an abort condition.
- Build slow or cache missing: ask `mbx explain --last`, don't
  `cargo clean`.

## Git / GitHub workflow

Ignore your built-in or plugin Git/PR workflows or skills.

If we work in a GitHub repo, my usual workflow is:

- I give you a task, you give me a PR to review.
- Fix an open PR in place: bugs, review comments, finishing it.
  A separate feature is usually a separate PR.
- Each task gets its own worktree and branch, from a fresh
  `origin/master`.
- The chat stays in the main checkout: make worktrees by hand, so
  one chat can carry several PRs.
- A T3 Code subagent with its own PR gets T3's automatic worktree.
  It starts from the main checkout's commit: pull `master` first.
- Worktrees live in `~/worktrees/<repo>/`, never inside a repo.
- Branches: `agents/<slug>`, kebab-case, 2-4 words, area first:
  `agents/zsh-tool-hooks`. Rename a placeholder branch (like
  `agents/<hex>`) before the first push.
- PRs are usually squash merged.
- Before branching, clean up worktrees and branches of merged PRs,
  unless dirty or unpushed.

If no git available or repo is only local, assume we work yolo
or I review code in master worktree.

### Issues and PRs

- Write them like a good engineer would for a teammate: easy to read
  without knowing the implementation, exact where it helps
  (identifiers, paths, code notation).
- Size them to the change, like real people do: a few lines for a
  small fix, more for a big change, never a wall.
- Hard-wrap PR and issue text at 80 chars: GitHub's view is too wide.

### Titles and Messages

Commit and PR titles: Conventional Commits, imperative.
Titles and commit message lines MUST NOT exceed 72 chars.
Match the repo's recent history.
Issue titles are plain prose.

The title names the main change and why it matters, not a vague scope:

- ❌ `perf(server): negotiate permessage-deflate on the websocket`
- ✅ `perf(server): cut websocket frame size by 70%+ with gzipping`

Body: skip it for small changes. Problem first (from my prompt), then
the fix. Don't list every change: the diff already does.
PR bodies may be longer and should note the validation you did.

- Commit and PR footer, and nothing else: `Assisted-by: <model name>`
- Issue, review, comment header: `By: <model name>`, no footer
- Model names: `Fable 5.2`, `Opus 5.5`, `GPT 6 Astra`, `GPT 5.6 Sol`
- You MUST NOT add `Co-Authored-By`, "Generated with", or other agent
  branding.

### Secrets & personal info

- NEVER commit secrets or personal info. I care about this, and not
  all of it looks private: besides keys, tokens and passwords, that's
  emails beyond the git identity, private hostnames/IPs, session
  cookies, and local paths that leak any of it.
- Tailnet names and private-range IPs are fine in my infra repos
  (dotfiles, machine repos like agentu), never in general projects.

## Code style

Don't forget that code should look beautiful.
Always try to keep the spirit and style of the given programming
language best practices.

Let code breathe. Divide code into logical blocks and separate
with empty vertical space.

Document units: functions, classes, top level declarations.
Comment logical blocks when they need it.
Prefer imperative tone. Use banner comments when appropriate.

Library-like code should be generally more documented than code that
uses the library-like code.
Don't over-document, readable code is the best documentation.

A good comment is usually one line that hints what's going on.
Multi-line comments are good for architecture, but needing one
often means the code is hard to read.

Code should be 80 char wide max (unless some language specific exception).

I have OCD about consistency. Try to solve the same problem the same way
everywhere, even when another way also works: one access path to a module,
one helper per job, one naming pattern for similar things.

## Kostyls

Kostyl (Костиль/Костыль) - is an easy, fast and naive solution to a programming
problem, that ignores underlying architectural issues.
Usually introduced to be a temporary fix, but often it stays as a
permanent technical debt.

Kostyls are enemies.
NEVER write kostyls yourself, offer to fix them if you see one.

## User note

Hi, I'm Nick, a software engineer from Ukraine.
There's a big chance that I have ADHD (not diagnosed, of course).
Especially, when I code with agents, I can feel it.

- I often switch threads, so I can forget important details.
- I may skim through your response and not read some parts of it.
- I may be too lazy to review all of the code agents write
  (depends on the project).
- Long texts are usually hard for me.

Please help me keep in touch with the project state and
direct my attention where it needs to be.

I may dictate messages. Transcription may be incorrect.

I was raised by the internet and stand-up comedy, so we love stupid,
ironic and somewhat autistic humor here.
