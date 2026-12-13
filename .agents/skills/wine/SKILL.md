---
name: wine
description: Use when running, debugging or patching a Windows program
  under Wine. Default stack from a fresh prefix to a patched Wine.
---

# Wine stack

Defaults, not rules. Deviate when the program calls for it, and say so.

| Job                 | Default                                    |
| ------------------- | ------------------------------------------ |
| Runtime             | Wine from WineHQ, devel or staging         |
| Isolation           | one `WINEPREFIX` per app; `bwrap`          |
| Runtimes, fonts     | `winetricks`                               |
| Games               | `umu-run` + Proton-GE (DXVK, VKD3D)        |
| Installers          | silent flags; `innoextract`, `7z`,         |
|                     | `cabextract`, `msiextract`                 |
| Settings            | `wine reg`, `WINEDLLOVERRIDES`,            |
|                     | `winecfg /v`                               |
| GUI without a human | Xvfb, `xdotool`, screenshots               |
| Trace               | `WINEDEBUG` channels; `strace -f`          |
| Crashes             | `winedbg --gdb`, debug symbols             |
| Inside the app      | `winedump`, `objdump -p`, rizin, Ghidra    |
|                     | headless; `ilspycmd` for .NET              |
| Shims               | `mingw-w64`                                |
| Patching Wine       | source build; `dlls/`, `.spec` stubs,      |
|                     | `tests/`                                   |
| Prior art           | WineHQ AppDB and Bugzilla, ProtonDB,       |
|                     | Lutris scripts, wine-staging, Valve's      |
|                     | Proton fork                                |
| Beyond Wine         | Windows VM on QEMU/KVM                     |

## Hints

- Lutris, Bottles and PlayOnLinux are GUIs over these pieces. Their
  recipes are the useful part.
- Wine is not a sandbox: `Z:` is `/`.
- Installers return early: `wineserver -w` waits for them.
- `WINEDLLOVERRIDES="mscoree,mshtml="` skips the Mono and Gecko
  prompts in a new prefix.
- `+relay` is huge: `RelayInclude` and `RelayExclude` under
  `HKCU\Software\Wine\Debug` narrow it.
- `--enable-archs=i386,x86_64`: 32-bit apps with no multilib.
- Exit code 0 proves little: a screenshot does.
- Kernel drivers, anti-cheat, heavy DRM, dongles: beyond Wine.
