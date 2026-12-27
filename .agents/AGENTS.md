## Tooling preferences

- Try not to use built-in memory.
- Prefer `rg` and `rg --files` over `grep` and `find`.
- `pkill -f`/`pgrep -f` also match your own `sh -c` wrapper: bracket a
  char (`'[q]emu'`) or use `-x`/PIDs.
- Subagents: use your native tool by default for your own provider.
  Use T3 Code's `delegate_task` for another provider/model, or in the
  rare case the user needs a thread to talk to the subagent directly.

## Builds and artifacts

Agents and subagents share one scratch folder per project. Use the repo
name or `inbox`. Pass shared paths to subagents so they can reuse builds,
inputs and intermediate files. Add a subfolder when you need isolation.
Create the `agents/` roots as needed with mode `0700`. Point build output
and the command's `TMPDIR` at the chosen directory.

- `/tmp/agents/<project>/` for bulky one-off builds, tests, raw frames
  and logs.
- `/var/tmp/agents/<project>/` for build trees, virtual environments and
  fixtures you can recreate but expect to reuse across sessions.
- `~/.cache/agents/<tool-or-purpose>/` for caches agents and subagents
  share across projects. Reuse compatible entries and keep them between
  tasks. Leave tools' own caches in their usual locations.
- Reserve `~/artifacts/` for things I might open or want to keep
  (reports, research, demos, final renders, review pages) and original
  or hard-to-reproduce data. Keep one folder per task with just the
  result and the files it needs.
  Send me the URL (see MACHINE.md) in chat only, never in git or on
  GitHub. Static project links go in `~/artifacts/sites/`.
- `~/assets/`: reusable assets (sounds, samples, 3D models, textures),
  one folder per kind, with their source and licence.
- Nowhere else: not `~`, not `~/tmp`, not `~/public`, not the repo.

Before handing off, check that the result works without scratch. Clean
up your disposable files and failed attempts. Keep shared files until
everyone using them is done. Leave other agents' own files alone.

## HTML

When I ask for an answer in HTML (a report, an explainer, a comparison) -
make a static page that looks designed: color, clear visual
hierarchy, some character. This is only about such answers, not my
design taste in general: a real website or app gets its own design.

Where `~/artifacts/` is served, put it there instead of an inline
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
- When you hand me work, link the PR, or the commits if there's no PR.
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
- Squash merge with `gh pr merge --squash --subject --body`: T3's
  merge tool can't set the message. The message, by example:

  ```
  feat(x): add y (#12)

  * feat(x): add y
  * fix(x): fix z
  * docs(x): word y

  Assisted-by: Opus 5.5, Fable 5.2
  ```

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
- Use the active model's full version in every attribution.
  Model name examples: `Fable 5.2`, `Opus 5.5`, `GPT 6.3 Astra`, `GPT 5.6 Sol`
- You MUST NOT add `Co-Authored-By`, "Generated with", or other agent
  branding.

### Secrets & personal info

- NEVER commit secrets or personal info. I care about this, and not
  all of it looks private: besides keys, tokens and passwords, that's
  emails beyond the git identity, private hostnames/IPs, session
  cookies, and local paths that leak any of it.
- Tailnet names and private-range IPs are fine in my infra repos
  (dotfiles, machine repos like agentu), never in general projects.

## Language

Chat in English, even when I write in Ukrainian. Use Ukrainian only
when I ask, dev-style: English jargon and identifiers stay as is.

## Output formatting

- Links to PRs and issues: `[repo#123](<URL>)`, e.g. `[dotfiles#211](…)`.
- Links to commits: the short hash, `[b17fefc](<full commit URL>)`.

## Code style

Don't forget that code should look beautiful.
Always try to keep the spirit and style of the given programming
language best practices.

Let code breathe, function bodies included: tightly written code
is unreadable. Divide code into logical blocks and separate them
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
