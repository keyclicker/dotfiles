---
name: wine
description: Use when running, debugging or patching a Windows program
  under Wine. Keywords to have in mind, tools and sources, with no
  process to follow.
---

# Wine

Keywords, not instructions. You know all of this already: the list
only brings it to mind. Take what the task needs, ignore the rest.

- Run: Wine from WineHQ (devel, staging), a `WINEPREFIX` per app,
  `winetricks`. Games: `umu-run`, Proton-GE, DXVK, VKD3D.
- Installers: silent flags, `innoextract`, `7z`, `cabextract`,
  `msiextract`.
- GUI without a human: Xvfb, `xdotool`, screenshots.
- Settings: `wine reg`, `WINEDLLOVERRIDES`, `winecfg /v`.
- Trace: `WINEDEBUG` channels (`+loaddll`, `+seh`, `+relay`, `+file`,
  `+reg`, `+pid`, `+timestamp`), `strace -f`.
- Crashes: `winedbg --gdb`, debug symbols.
- Inside the app: `winedump`, `objdump -p`, rizin, Ghidra headless,
  `ilspycmd`.
- Patch: DLL overrides, `mingw-w64` shims, the app's binary, Wine's
  source (`dlls/`, `.spec` stubs, `tests/`).
- Prior art: WineHQ AppDB and Bugzilla, ProtonDB, Lutris install
  scripts, wine-staging, Valve's Proton fork.
- Isolation: `bwrap`. Wine is not a sandbox, `Z:` is `/`.
- Beyond Wine: a Windows VM on QEMU/KVM, for kernel drivers,
  anti-cheat, heavy DRM, dongles.

Lutris, Bottles and PlayOnLinux are GUIs over the same pieces, built
for humans.
