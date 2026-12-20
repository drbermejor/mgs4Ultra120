# Compatibility

## Steam 1.4.2 (build 26451734)

Use v0.3.4-alpha.10 for this build. Alpha.9 misses the resolution group even
when projection and FOV work. The patch checks each instruction window before
installing a feature. For unknown builds, set `SignatureRelocation=0` and
leave `AllowUnsupportedExecutable=0` to disable all changes.

| Field | Value |
|---|---|
| Executable | `MGS4/mgs4.exe` |
| SHA-256 | `8eb981d296ef37706f5c5990b9558b78932623acf83086169a4f453ddc06a1b0` |
| File size | 25,340,488 bytes |
| PE timestamp | `0x6ae07392` |
| PE image size | `0x23aa6000` |
| Internal version ID | `Pela_[MPA]_x64_BGFX_0.0.8_Release_ww_[Code]6d450a00_[DataNew]4d159b49_2026_1027` |

See [resolver validation](SIGNATURE_RESOLVER.md) for the 1.4.2 checks.
The following profile and gameplay notes describe earlier builds.

## Steam 1.4.1

| Field | Supported value |
|---|---|
| Store | Steam |
| Executable | `MGS4/mgs4.exe` |
| SHA-256 | `656ede900b03467e4ed05a00eca35f0ac306ce57a8f29a76a20e5a5410d02900` |
| File size | `32,684,616` bytes |
| PE timestamp | `0x6aa36b7c` (2026-09-11) |
| PE image size | `0x241be000` |
| Internal version ID | `Pela_[MPA]_x64_BGFX_0.0.16_Release_ww_[Code]e9923cfe_[DataNew]4a9b66e6_2026_0911` |

The native-Windows alpha.3 acceptance setup is an RTX 4090, a 3440x1440 240 Hz
primary monitor at 125% scaling, a 2560x1440 144 Hz secondary monitor at 150%,
DirectX 12, Auto HDR disabled and G-SYNC disabled. The separately maintained
Linux/Proton line was tested at 3440x1440
with GE-Proton10-34. World projection and output-resolution hooks are common
engine code and also apply to DirectX 11. The unverified UI safe-area prototype
is not included in current release builds.

The alpha.4 ASI release was migrated in place from the installed alpha.3 on
the same system. Steam loaded the pinned Ultimate ASI Loader, the real system
WinMM and `scripts/MGS4Ultra120.asi`; the stable log reported all hooks active
at physical 3440x1440/60. DWM measured the primary frame at exactly
3440x1440 physical pixels while the expected DPI-virtualized API view was
2752x1152. Ten cross-monitor focus cycles (20 confirmed foreground changes)
passed with the game responding, clean physical captures, no new dump and no
new reliability/display event. G-SYNC remained disabled during that automated
run. A subsequent manual focus-change pass completed without an apparent
recurrence; this still does not establish a universal result for every
driver/display setup.

## Test status

- New-game cemetery/menu scenes: correct Hor+ proportions at 3440x1440.
- A current save loaded into 3440x1440 gameplay at 60 FPS with full-screen
  output and no repeated/corrupt right-side surface.
- The load-complete screen waits at `PULSE CUALQUIER BOTÓN` until explicit
  confirmation.
- Native-input FOV at 3440x1440: route `0x0ba363` is the sole owner of the
  multiplier; downstream camera rebuild routes are left untouched. `1.200`
  kept natural character proportions, a working aiming crosshair, an
  undistorted WeaponWindow and clean problematic cinematics. It is the tested
  recommendation; `1.000` framed Snake too tightly. Higher values are allowed
  but untested and remain the user's responsibility.
- The game now builds projection and CPU visibility planes from the same
  adjusted input. The withdrawn tall/thin alpha.6 regression came from editing
  already-produced camera state; that code is absent.
- Native FOV remains experimental. Leave it disabled for the most stable
  configuration; at 21:9, `1.200` is the tested recommendation. Higher values
  can produce scene-specific geometry, animation or culling artifacts.
- UI: original game behavior; the previous centered 16:9 prototype was removed.
- Optional experimental supersampling at 3440x1440 output,
  1.50x/5160x2160 render resolution and windowed presentation passed the
  internal/output-size check. Follow-up aiming tests isolated the old reticle
  failure to signed 16-bit X/Y coordinate conversions. The four conversions
  now keep their full 32-bit values, and native Windows gameplay validation
  confirmed the reticle working at 5160x2160 internal. Supersampling remains
  experimental and disabled by default because GPU, VRAM and presentation
  limits vary by system.
- The single-owner native-input candidate was compared against the renderer-only and
  withdrawn post-return implementations. It eliminated their respective
  continuity and aspect issues without reconstructing camera state.
- 60 FPS/core: previously validated Windows path remains available without the
  optional high-FPS component.
- Corrected 120 FPS: supplied by optional `cipherxof/MGSFPSUnlock` 0.1.0 and
  verified here for package installation/coexistence. Under GE-Proton10-34 all
  MGS4 timing hooks initialized after the verified local `PAGE_WRITECOPY`
  adaptation. A full playthrough is not yet certified by this project.
- Controller profile fix: native controller profile, full disconnect and
  reconnection were exercised under Proton without a virtual controller layer.
- Native Windows: clean install through the unsigned EXE, Steam launch with no
  visible child arguments, all stable modules at physical 3440x1440/60 FPS,
  repeated dual-monitor focus changes and setup-manager update/uninstall smoke
  paths passed. The test is not a full playthrough.
- Multi-monitor focus: ten transitions passed with G-SYNC disabled, including
  five at physical 3440x1440 with all stable modules active. Earlier runs with
  G-SYNC active produced a red sweep and Windows display WATCHDOG reports even
  after Auto HDR/windowed optimizations were disabled.
- Direct-launch wrapper: exercised through Steam on native Windows and
  Linux/Proton. The native child command line remained clean while launch data
  was consumed from the official bootstrap file.
- Language persistence: static inspection of the official IL2CPP launcher
  confirmed its one-based `Def.LANGUAGE` values and its exact `-lan` tokens.
  Package tests verify all seven mappings, retention in the INI, normalization
  in the 14-token bootstrap, mirroring into `launcher_sv` and preservation when
  the configurator's recommended settings are applied.
- A full playthrough is not yet certified; back up saves and treat the project
  as alpha software.
