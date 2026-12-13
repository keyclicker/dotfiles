---
name: wine
description: Use when running, debugging or patching a Windows program
  under Wine. Default toolkit and the shape of a good session, with no
  GUI launchers.
---

# Wine

Hints, not rules. Lutris, Bottles and PlayOnLinux are GUIs over a
prefix, env vars and `winetricks`: drive those directly. Their
knowledge is still worth reading first: Lutris install scripts,
ProtonDB, WineHQ AppDB and Bugzilla.

## Toolkit

| Job               | Default                                        |
| ----------------- | ---------------------------------------------- |
| Runtime           | Wine from WineHQ's repo, devel or staging      |
| Isolation         | one `WINEPREFIX` per app                       |
| Runtimes, fonts   | `winetricks -q <verb>`                         |
| Unpack installers | `innoextract`, `7z`, `cabextract`,             |
|                   | `msiextract`                                   |
| Settings          | `wine reg`, `WINEDLLOVERRIDES`,                |
|                   | `winecfg /v win10`                             |
| Display           | Xvfb, `xdotool`, screenshots                   |
| Games             | `umu-run` with Proton-GE (DXVK, VKD3D)         |
| Trace             | `WINEDEBUG` channels, log to a file            |
| Crashes           | `winedbg --gdb`; `strace -f` for the Unix side |
| Inspect the app   | `winedump`, `objdump -p`, rizin, Ghidra        |
|                   | headless; `ilspycmd` for .NET                  |
| Shim DLLs         | `mingw-w64`                                    |

## A good session

1. Look before you run: 32 or 64 bit, .NET or native, imports
   (`winedump -j import`), installer type. Search the app's name in
   AppDB, ProtonDB and Bugzilla.
2. Make a fresh prefix. `WINEDLLOVERRIDES="mscoree,mshtml="` skips the
   Mono and Gecko prompts.
3. Install without clicking: `/S` (NSIS), `/VERYSILENT` (Inno),
   `msiexec /i x.msi /qn`. Or unpack the installer and skip it.
4. Run with stderr in a file. Start with the default channels plus
   `+loaddll`. Add `+seh`, `+file`, `+reg` or `+module` when the
   question calls for one.
5. Read the log from the death backwards: the last `err:`, a missing
   DLL (`err:module:import_dll`), `Call ... to unimplemented function`,
   a repeating `fixme:`.
6. Fix with the cheapest thing that works:
   1. a `winetricks` verb or a native DLL override
   2. a registry key or another Windows version
   3. a shim DLL, or a patch to the app's binary
   4. a patch to Wine
7. Prove it works: the process is alive, the window exists, a
   screenshot shows the app. Exit code 0 proves little.

## Hints

- Wine is not a sandbox: `Z:` is `/`. Run an untrusted binary in
  `bwrap`, with only the prefix and the app's directory bound.
- Installers fork and return early: `wineserver -w` waits for them,
  `wineserver -k` kills what is left between runs.
- `+relay` traces every API call and is huge. Narrow it with
  `RelayInclude` and `RelayExclude` under
  `HKCU\Software\Wine\Debug`.
- `+pid,+tid,+timestamp` make a multi-process log readable.
- Console programs need no display.
- `winepath -w` and `winepath -u` convert paths.

## Patching Wine

- Look for an existing fix first: wine-staging's patches, Valve's
  Proton fork, patches attached to the Bugzilla entry.
- Build out of tree with `--enable-archs=i386,x86_64`: 32-bit apps
  run with no multilib. Run `./wine` from the build tree on the same
  prefix.
- After an edit, `make` rebuilds only what changed: the loop takes
  seconds.
- An unimplemented function is a `stub` line in
  `dlls/<name>/<name>.spec`. The tests in `dlls/<name>/tests` show
  what Windows does.

## Not a job for Wine

Kernel drivers, anti-cheat, heavy DRM, USB dongles. Say so early and
offer a Windows VM on QEMU/KVM, which scripts just as well.
