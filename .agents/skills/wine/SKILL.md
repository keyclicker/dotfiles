---
name: wine
description: Use when running, debugging or patching a Windows program
  under Wine. Sets the direction of the session, not a manual: you
  already know the tools.
---

# Wine

Hints, not rules. You know Wine well, its source included: this is
about direction, not facts.

Before the first command, ask yourself what an expert's ideal session
for this program would look like, then run that one. The first idea
that comes to mind is usually a forum recipe.

- You are not the user that Lutris, Bottles and PlayOnLinux were made
  for. Drive the prefix, the env vars and `winetricks` yourself. Read
  their recipes, AppDB and ProtonDB as notes, not as scripts.
- Look before you run: the binary tells you its bitness, runtime,
  imports and installer type for free.
- Diagnose, don't guess: one trace, one hypothesis, one change. No
  shotgun of `winetricks` verbs and DLL overrides.
- The log points into source you can read. A `fixme:` or an
  unimplemented function is a file in `dlls/`: open it before you
  search forums.
- Wine and the app are both patchable. Pick the cheapest fix you can
  explain: a verb or an override, a setting, a shim or a binary
  patch, a patch to Wine. Check staging, Proton and Bugzilla before
  you write one.
- The prefix is disposable, the recipe is the result. Leave a script
  that rebuilds the working setup from nothing, not a prefix massaged
  by hand.
- Skip the GUI where you can: silent flags, or unpack the installer.
  Where you can't, drive it and look at screenshots.
- Prove it works by looking at it. Exit code 0 and a quiet log prove
  little.
- Wine is not a sandbox: `Z:` is `/`. Isolate a binary you don't
  trust.
- Kernel drivers, anti-cheat, heavy DRM, dongles: say early that Wine
  is the wrong tool, and offer a Windows VM.
