# Changelog

## v0.3.4-alpha.10 - Steam 1.4.2 compatibility

- Restore resolution override and Hor+ together on Steam build 26451734.
  Alpha.9 could widen the camera while retaining 16:9 pillarboxing (#12).
- Resolve both size pairs through four checked getters on this build.
  Preserve the 1.4.1 profile and keep unknown builds subject to signature checks.
- Update the controller table and native HUD preview signatures for 1.4.2.
  Existing settings and the optional FPS component are unchanged.

## v0.3.4-alpha.9 - Signature resolver (pre-release)

- Every code, caller and data address used by both ASIs is now resolved from
  generated masked signatures instead of fixed offsets. Relative call and
  RIP-relative displacements are wildcards, so ordinary code and data
  movement in a future game update does not break them.
- Addresses are resolved and cross-checked by feature group: caller routes
  must call the resolved function, and data references must agree across
  independent native readers and writers. A group that does not resolve
  completely is not installed.
- On the supported executable every signature is required at its known
  address. On an unrecognized executable, the new `SignatureRelocation=1`
  default installs each group only if all of its signatures match exactly
  once and pass their cross-checks, and the log states that the build is not
  validated. `SignatureRelocation=0` applies nothing instead.
- `AllowUnsupportedExecutable` no longer applies fixed offsets; it now enables
  the same signature relocation.
- Added the `SignatureAudit` and `ForceSignatureRelocation` diagnostics, the
  signature generator and an offline resolver test.
- No feature, default or visual behavior changed on the supported executable.

## v0.3.4-alpha.8 - Steam 2026-09-11 executable

- Ported both ASIs to the Steam executable updated on 2026-09-11
  (`0x6aa36b7c`, SHA-256 `656ede90...02900`). The previous 2026-08-25 build is
  no longer the supported profile; an unknown executable still fails closed.
- Relocated every core code target (resolution getters and setter, projection
  setter, native camera builder and its caller routes, cinematic camera owner,
  controller-profile setter and the four reticle truncation sites) and every
  Native Centered HUD function and caller route. Each target was located from
  its existing expected bytes and confirmed by its native call relationships.
- Relocated the render-state data that moved in the new build: the
  controller connection mask and two resolution mirrors. The remaining data
  addresses were confirmed unchanged from their native readers and writers.
- No feature, default or INI behavior changed.
- Made ownership of the current FPS implementation prominent: the original
  limited MGS4 Ultra120 override was retired, and the corrected high-frame-rate
  patch and its FPS-specific timing hooks are Cipherxof's independent
  MGSFPSUnlock work.
- Added direct upstream source and release links plus explicit confirmation
  that MGS4 Ultra120 does not repackage or claim authorship of MGSFPSUnlock.
- Documented manual Windows installation of the current upstream 0.1.3 pre-release
  while clearly distinguishing it from Easy Setup's validated 0.1.0 pin.

## v0.3.4-alpha.7 - Native interface coverage

- Corrected the verified pause-map plane and its live markers without changing
  the surrounding centered menu or legend.
- Added a guarded adjustment for the exact auxiliary render target used by the
  observed live in-engine Codec feed. The outer frame and static/prerendered
  content center correctly, but live 3D content can remain horizontally
  compressed.
- Added guarded adjustments for the observed Mission Briefing UI root,
  persistent owner rectangles and four child surfaces while leaving full-output
  clears untouched. Control and ticker text can still overflow the safe canvas.
- Added strict caller, resource, allocation, topology and coordinate-domain
  guards. Unknown or changed states fall back to the alpha.6 native-layout
  behavior instead of receiving a guessed correction.
- Added independent INI switches for the pause map, live Codec feed and Mission
  Briefing. Windows and Linux updates preserve explicit values and add safe
  defaults for the new keys.
- Replaced the former limitation screenshots with current 3440x1440 captures.
  These document the corrected pause map and the remaining Codec and Mission
  Briefing limitations.
- Kept Native Centered HUD experimental and disabled by default. Native Windows
  validation is limited to observed states; the live Codec feed can remain
  compressed and Mission Briefing text can overflow. Proton visuals, other
  acts, languages, Codec content and briefing transitions remain
  non-exhaustive.
- Preserved the existing ultrawide, native/cinematic FOV, supersampling,
  high-resolution reticle, controller, direct-launch and corrected-FPS paths.

## v0.3.4-alpha.6 - Native Centered HUD

- Removed the obsolete renderer-level centered-HUD companion and its draw,
  viewport, transform-cache and graphics-resource classifiers.
- Added the independent `MGS4NativeCenteredHUD.asi` companion. It corrects the
  game's native 1280x720 layout plus guarded subtitle, movie, inventory-preview
  and modal-background producers before D3D11/D3D12.
- Kept Native Centered HUD experimental and disabled by default. Native Windows
  3440x1440 validation covers the main menu, gameplay HUD, pause/menu frames,
  subtitles and observed inventory previews.
- Documented the current visible gaps honestly: map and Codec auxiliary content
  can remain horizontally compressed, original title artwork can remain
  pillarboxed, and Proton visual validation is pending.
- Added ownership-safe Windows and Linux migration from the retired HUD ASI.
  Managed files are removed during upgrade; unknown or modified files stop the
  install instead of being overwritten.
- Replaced the old HUD screenshots with current gameplay, map-limitation and
  Codec-limitation captures.
- Preserved all alpha.5 ultrawide, native/cinematic FOV, supersampling, reticle,
  controller, direct-launch, corrected-FPS and installer behavior.

## v0.3.4-alpha.5 - high-resolution reticle and safer setup

- Removed the aiming reticle's signed 16-bit truncation at X RVAs `0xe39816`
  and `0xe3990c` and matching Y RVAs `0xe39830` and `0xe398f1`. The X
  truncation is the cause of the 4096 px internal-width boundary
  reported in v0.3.1-alpha.6. A centred reticle stores `width/2 * 16`, so the
  value overflows int16 at exactly 2048 px of half-width; at 5120 wide it wraps
  to -24576 and lands off the left edge. Keeping the full 32-bit value places
  it at the canvas centre. All four sites are prevalidated before any bytes are
  changed, and the full 32-bit correction has no axis-specific 16-bit ceiling.
  Native Windows gameplay validation confirmed the reticle working at
  3440x1440 output with a 1.50x/5160x2160 internal render.
- Added public Windows/MSVC and Linux/MinGW-w64 CI with tests and downloadable
  pull-request binaries so contributors can validate builds without a local
  native toolchain.
- Added direct Linux game-folder arguments and current-directory detection for
  custom Steam libraries. Managed installs now record their installed version
  and reject a mismatched/stale configurator instead of silently presenting an
  unrelated package version.
- Changed the controller-profile workaround to opt-in. New installations,
  recommended profiles and managed updates keep it disabled so keyboard/mouse
  and controller-plus-mouse/gyro setups are not locked to controller-only
  input. Users who specifically need the workaround can enable it again.
- Relabelled the centered 16:9 HUD as a known-broken development preview. It
  remains disabled by default, and managed updates reset a previous opt-in to
  the safe disabled state; the normal HUD is the recommended configuration.

## v0.3.4-alpha.4 - complete centered HUD composition

- Replaced the experimental centered HUD's late per-draw correction with one
  complete common-emitter batch transform, covering both of the game's UI
  submission paths without the earlier stretch/shrink flicker.
- Kept positively identified fullscreen effects outside the HUD transform.
- Added indexed text and scaled/animated 2D affine support so menu text,
  subtitles, frames and panels remain in one coordinate system.
- Added a separate uniform viewport/scissor fit for the tested weapon and item
  3D previews without changing their camera, FOV or projection.
- Made the preview scissor pairing single-use so later unrelated scissor calls
  cannot reuse stale state.
- Kept the immutable transform arena bounded and made exhaustion disable the
  centered HUD coherently for the rest of that run instead of mixing layouts.
- Validated 3440x1440 gameplay, load screens, the weapon menu, AK-102 and knife
  previews on Windows. The option remains experimental, DX12-only and disabled
  by default; Linux/Proton uses the same binary and still needs broader visual
  coverage.

## v0.3.4-alpha.3 - centered HUD runtime stability

- Fixed the experimental centered 16:9 HUD briefly stretching and shrinking
  back to the ultrawide layout after the game had been running for a while.
- Restricted HUD reconstruction tracking to D3D12 buffers instead of filling
  the fixed table with unrelated textures.
- Preserved multiple dynamic weapon/item HUD updates by promoting confirmed UI
  buffers to offset-correct full-resource mirrors.
- Added bounded LRU recycling that protects active UI resources and handles
  reused D3D12 resource and pipeline addresses safely.
- Reset cached draw state when command lists are created or reused.
- Added automated cache-policy and lifecycle stress coverage.
- Validated repeated gameplay, weapon/item HUD and pause-menu use at 3440x1440
  on Windows without reproducing the earlier pulse.
- Kept the centered HUD experimental, DX12-only and disabled by default.

## v0.3.4-alpha.2 - Linux Steam-library detection

- Added automatic Linux discovery of Steam libraries through
  `libraryfolders.vdf` and the MGS4 app manifest.
- Added native Steam, common symlink and Flatpak Steam locations.
- Added a Zenity folder selector when automatic discovery cannot identify one
  game installation.
- Persisted the selected game folder in the user's XDG configuration so the
  desktop configurator and uninstaller work without repeating
  `MGS4_GAME_DIR`.
- Kept `MGS4_GAME_DIR` as the highest-priority advanced override.
- Added automated coverage for an external Steam library, a custom Steam
  install-directory name, paths containing spaces, persistence and removal.
- Added a documented 16:9 4K-to-1080p supersampling profile to both
  configurators and a dedicated preconfigured Windows portable ZIP. Ultrawide,
  FOV and centered-HUD changes are disabled in that profile.

## v0.3.4-alpha.1 - optional cinematic FOV and centered HUD

- Promoted the validated real-time cinematic camera route into the complete
  Windows and Linux/Proton packages, still disabled by default.
- Added a separate cinematic multiplier with `inherit` support in both GUIs.
- Added the opt-in DX12 centered 16:9 HUD companion as an independently
  reversible module, disabled by default.
- Made recommended/command-line profiles disable cinematic FOV, centered HUD
  and supersampling so users can return to the reference behavior without
  reinstalling.
- Added managed install, update, backup, conflict and uninstall ownership for
  the HUD ASI and its independent INI on Windows and Linux.
- Preserved FOV values above the `1.200` recommendation during Linux updates,
  matching the already corrected Windows behavior.
- Kept `v0.3.3-alpha.1` available as the complete legacy fallback.

## v0.3.3-alpha.2-cinematic-fov-preview

- Added an opt-in real-time cinematic FOV path with either the gameplay
  multiplier (`inherit`) or an independent cinematic multiplier.
- Added a Linux/Proton preview package using the same ASI, with cinematic FOV
  controls in the Linux configurator and preservation across managed updates.
- Kept the stable behavior as the default and documented possible authored
  scene pop-in or early visibility separately from projection/frustum culling.

## Unreleased maintenance correction

- Removed the unintended `FOVMultiplier=1.200` hard ceiling. Finite values of
  `0.500` or greater now keep the patch active; values above the tested `1.200`
  21:9 recommendation produce a warning and remain the user's responsibility.
- Updated the Windows configurator, managed-update migration and automated
  package/ASI-loader tests so above-recommendation user values are neither
  clamped, rejected nor silently overwritten.
- Kept above-recommendation FOV feedback non-modal: the configurator saves
  valid values directly and the ASI records the untested-value notice only in
  `mgs4_ultrawide.log`.

## v0.3.3-alpha.1 - single-owner experimental FOV and language persistence

- Replaced post-return matrix/frustum reconstruction with a single native
  camera-input adjustment before the game builds projections, combined
  matrices and visibility planes.
- Kept the final renderer hook as an aspect-only correction while native mode
  is active, with the ceiling-free FOV path retained as an automatic fallback.
- Validated the native-input path at 3440x1440 on Windows, including a wider
  development stress profile: 760 native camera adjustments, 950 final aspect
  corrections, no fallback, correct proportions and no new crash.
- Restricted native FOV ownership to the primary camera route (`0x0ba3a3`).
  This removes repeated multiplication in downstream camera rebuild routes and
  fixes WeaponWindow distortion without losing gameplay or cinematic FOV.
- Set `1.200` as the tested 21:9 default and recommendation under the corrected
  single-owner model. `1.000` framed Snake too tightly. Higher values are
  untested and can reveal content near cinematic edges.
- Fixed the configurator language selector, including the incorrect legacy
  German code (`ge` -> `gr`), added Portuguese, and synchronized the selected
  language with both the direct-launch bootstrap and the official Unity
  launcher's `prevPlayLanguage` state.
- Fixed **Recommended settings** silently changing the selected game language
  back to English. Rendering defaults now preserve the user's language.
- Reconstructed the original Unity launcher's exact `CreateProcessW` protocol.
  The wrapper no longer writes Steam's temporary `mgs4_param` interception
  file; `-lan` now reaches the game through the original child command line,
  fixing the English fallback without touching saves.
- Aligned Linux `stable` and `ultrawide-only` with the documented Windows
  `1.200` default, and skipped display detection in explicitly non-interactive
  setup runs.
- Added friendly English language names, migration of legacy settings,
  rollback-safe launcher metadata and regression coverage for all seven
  supported language mappings and the recommended-settings button.
- Added visible and embedded `v0.3.3-alpha.1` version information to the ASI,
  legacy proxy, direct-launch wrapper, Windows GUIs and Linux shortcuts.
- Unified the single-owner FOV build and optional experimental supersampling in
  one Windows/Linux release; supersampling remains off by default.
- Marked native FOV as experimental and made it independently reversible in
  both configurators. Disabling it retains Hor+ aspect correction with the
  game's original vertical FOV.
- Added a pre-install conflict gate for duplicate Ultimate ASI Loader proxies
  and old renamed MGS4 Ultra120 ASIs; setup lists the files and never removes
  third-party DLLs automatically.

## v0.3.2-alpha.1 - unified Linux ASI setup

- Replaced the legacy combined Proton proxy in the Linux package with the same
  pinned Ultimate ASI Loader and separate-plugin layout used on Windows.
- Added automatic, hash-pinned download of the official MGSFPSUnlock 0.1.0
  release. Its binary remains excluded from downloads because upstream does not
  declare a redistribution license.
- Added a deterministic local one-byte Proton adaptation for Wine's
  `PAGE_WRITECOPY` report, with pinned source archive, input ASI, instruction
  signature and final adapted-binary hashes.
- Validated all MGS4 timing hooks under GE-Proton10-34: target FPS, spherical
  camera, character control, polygon demos, wind, SPURS tasks, hair, cloth,
  rigid bodies and ragdolls.
- Exposed resolution, FOV, ultrawide, experimental supersampling, 30/60/120 FPS,
  controller profile, direct launch and Gamescope fullscreen in the Linux GUI.
- Added easy setup/configure/uninstall launchers at the root of the Linux
  archive and retained reversible backups for the loader, plugins, INIs,
  launcher and Steam options.
- Validated 3440x1440 output, 3956x1656 internal supersampling and an exact
  3440x1440 Gamescope client/outer window without the KDE panel.

## v0.3.1-alpha.6 - experimental supersampling preview

- Removed the early central-camera/frustum rewrite after reproducing a native
  Windows aspect-ratio regression: characters became unnaturally tall and thin
  with supersampling both on and off. Restored the renderer projection behavior
  of the alpha.5 binary actually published and validated FOV 1.150 visually.
- Corrected the release history: the downloadable alpha.5 ASI used the
  renderer-only path despite later source/release notes claiming synchronized
  culling. Side-pop-in and extreme close-up continuity are again documented as
  open limitations rather than shipped fixes.
- Added optional internal-resolution supersampling while keeping the Windows
  output and game window at the configured physical resolution.
- Added a disabled-by-default configurator control with a live internal-size
  preview and an explicit performance, VRAM, stability and UI-size warning.
- Supersampling disabled now follows the published alpha.5 projection path;
  supersampling changes only internal/output resolution handling.
- Validated 3440x1440 physical output with 1.50x/5160x2160 internal rendering,
  windowed presentation and FOV 1.150 on native Windows.
- Isolated the depth-aware aiming-reticle boundary through same-session tests:
  stable at 3956x1656, flickering at exactly 4096 pixels wide and conditionally
  absent above it. The configurator and runtime log now advise keeping internal
  width below 4096 without enforcing a hard limit.
- Added render-extent unit tests, update/configuration smoke coverage and a
  simple manual INI fallback. Alpha.6 now includes a separate unvalidated
  Linux/Proton test package; alpha.5 remains the recommended stable package.

## v0.3.1-alpha.5 - synchronized FOV/culling refresh

> Packaging correction: the downloadable alpha.5 ASI did not contain the
> central camera/frustum hook described below. It retained the earlier
> renderer-only correction. These entries describe the attempted source change,
> not a capability that should be claimed for the published alpha.5 binary.

- Moved the primary ultrawide/FOV correction into the central camera builder at
  RVA `0x0b9bb0`, before combined view-projection matrices and CPU frustum
  planes are consumed.
- Rebuilt the primary and secondary combined matrices and all six normalized
  visibility planes from the corrected projection, eliminating the known
  render-FOV/culling mismatch that caused side pop-in above `1.000`.
- Retained the renderer projection hook only as a 16:9 fallback and prevented
  target-aspect camera matrices from receiving the FOV multiplier twice.
- Added projection/frustum unit coverage and runtime counters. Native Windows
  testing at 3440x1440 completed hundreds of synchronized camera builds without
  a crash or late fallback.
- Changed the recommended 21:9 framing to `FOVMultiplier=1.150`. `1.000` remains
  available as the original vertical-FOV option; `1.150` is visually wider and
  closely matches the established RPCS3 21:9 framing.
- Kept the reported 5120x2160 aiming-crosshair case open until that exact
  resolution and controller transition are reproduced.

- Refreshed the existing tag/assets in place while preserving the core/normal-
  FPS route and making corrected 120 FPS an optional additive installation.
- Delegated high-FPS timing to `cipherxof/MGSFPSUnlock` 0.1.0, thanked and
  credited upstream, disabled the old single-field writer and added direct
  upstream download plus pinned archive/ASI verification.
- Removed the unverified UI safe-area experiment from release builds and the
  configurator; original UI/effect behavior remains active.
- Fixed stale Steam libraries on disconnected drive letters aborting Windows
  discovery, and added locale-independent FOV parsing with actionable logs.
- Removed unconditional `gamemoderun` from generated Linux Gamescope commands,
  added a Gamescope availability check and published a separate Linux core
  package using the game's normal FPS behavior.
- Replaced the earlier projection-only FOV path that could reveal side
  pop-in/culling above `1.000`; projection and visibility bounds are now rebuilt
  together, and `1.150` is the recommended 21:9 framing.
- Removed standalone checksum files from GitHub release assets to keep the
  download list simple; developers can calculate a temporary hash when needed.
- Promoted the native-Windows ASI architecture validated in alpha.4 to `main`.
- Kept the tested `MGS4Ultra120.asi` and pinned Ultimate ASI Loader binaries
  unchanged.
- Added a ready-to-drag `Manual-Install` directory to the Windows ZIP, with
  matching loader, configuration and `scripts/MGS4Ultra120.asi` payloads.
- Simplified unsigned-binary guidance and documented source inspection, local
  compilation, ZIP/CMD setup and copy-only installation as equal choices.
- Completed a manual focus-change validation pass after the automated checks.
- Accepted official `launcher_sv` variants that omit the redundant
  `WindowSizeW`/`WindowSizeH` fields when `ResolutionWindowW`/`H` are present.
- Synchronized every available official display field without inventing absent
  keys and retained strict requirements for exclusive fullscreen.
- Caught configurator save errors inside the GUI and stopped Easy Setup from
  reporting success when settings were not saved.
- Split Windows downloads into minimal manual, portable and complete ZIPs.

## v0.3.1-alpha.4 - Native Windows ASI release

- Split the Windows patch into pinned Ultimate ASI Loader `v9.7.4` as the x64
  `winmm.dll` proxy and `scripts/MGS4Ultra120.asi` as the project plugin.
- Added hash-verified upstream fetching, MIT attribution and redistributable
  metadata without committing the third-party executable to source control.
- Preserved the alpha.3 proxy build/test target as a reproducible legacy gate.
- Migrated installed alpha.3 ownership and original backups in place; retained
  supported INI values and the existing GUI/CMD configuration path.
- Added collision-safe ASI backup/restore and compatible-loader reuse so setup
  does not overwrite or uninstall an Ultimate ASI Loader owned by another mod.
- Added direct plugin load, loader-to-ASI integration, update/uninstall and
  external-loader coexistence smoke tests.
- Passed a native Steam launch at physical 3440x1440/60 with every stable hook,
  20 confirmed cross-monitor foreground changes, zero new dumps and zero new
  reliability/display events. G-SYNC remained disabled; no universal flicker
  fix is claimed.

## v0.3.1-alpha.3

- Replaced the two-export WinMM shim with a complete 181-export x64 proxy, so
  native Steam can resolve `waveOutGetDevCapsW` and all other WinMM imports.
- Fixed a native-Windows `0xc0000005` crash caused by restoring a transient
  non-executable protection after installing hooks in decrypted game code.
- Ignored unavailable/stale Steam library drives during automatic detection.
- Preserved supported user INI values across install/update operations.
- Enabled the reversible Unity-launcher bypass in the stable default profile
  and stopped duplicating bootstrap tokens on the child command line, avoiding
  Steam's repeated custom-arguments/launcher loop on affected clients.
- Added an unsigned persistent Windows setup EXE with Start-menu/desktop
  shortcuts and safe uninstall; retained the portable ZIP/CMD route.
- Simplified the Windows flow into one validated **Install/update and
  configure** action, added clear game-path status, recommended/default and
  save-and-close actions, using consistent English-only UI text to avoid
  locale-dependent encoding problems.
- Added a documented manual DLL+INI route compatible with the graphical
  configurator.
- Added separate Windows presentation profiles: a primary-monitor physical-size
  window is the stable default, while exclusive fullscreen is an explicitly
  warned advanced option.
- Synchronized the official launcher's full/window dimensions and mode before
  launch, with conditional restoration during uninstall so later user changes
  are preserved.
- Corrected the wrapper after native tracing showed that `-resolution` is a
  resolution slot, not the `WindowMode` flag; both stock presentation modes use
  slot `0` while `launcher_sv` controls windowed/fullscreen state.
- Isolated the moving red band/flicker to the G-SYNC/VRR presentation path on
  the tested mixed-refresh NVIDIA dual-monitor system. Auto HDR and windowed
  optimizations did not prevent recurrence, Windows recorded display WATCHDOG
  events, and ten focus transitions passed with G-SYNC disabled, including the
  final physical 3440x1440 test with every stable module enabled.
- Added explicit Auto HDR and NVIDIA multi-monitor warnings; the configurator
  documents the relevant settings but never changes Windows or driver state.
- Read the primary monitor's current physical mode through Win32 instead of
  DPI-scaled desktop bounds, so 3440x1440 at 125% is no longer saved as
  2752x1152.
- Added an installed-DLL hash marker so package updates retain the true
  pre-install backup and clean uninstall never restores an older project DLL.
- Added native proxy export/smoke checks and recorded the Windows failures as
  mandatory release gates for future CachyOS development.

## v0.3.1-alpha.2

- Fixed the Windows configurator crashing while initializing render widths
  above the WinForms default maximum of 100.
- Confirmed the width and height controls accept values through 16384,
  including 5120x1440 displays.

## v0.3.1-alpha.1

- Added a Windows easy-setup window launched by double-clicking
  `MGS4Ultra120-Setup.cmd`.
- Added automatic discovery of the game across the default Steam folder and
  additional libraries listed in `libraryfolders.vdf`.
- Combined reversible install/update, configuration and uninstall entry points
  in the easy-setup window.
- Rewrote the Windows guide so the normal path requires no terminal commands
  or manual file copying.
- Kept the in-progress proportional/anchored UI rewrite out of release builds;
  only the previously documented legacy 16:9 UI experiment remains available.

## v0.3.0-alpha.1 - 2026-08-28

- Added an independent controller-profile fix that preserves the game's native
  connected pad family without emulation, polling or a system input layer.
- Added an optional Steam-path direct-launch wrapper with reversible,
  update-aware launcher backups.
- Added a configurable event-driven hotkey to switch the FPS module between 60
  and experimental 120 FPS.
- Expanded both graphical configurators so ultrawide, FPS, controller fix,
  launcher and UI choices can be combined independently.
- Added a warned `AllowUnsupportedExecutable` override while retaining hook
  signature checks and the safe blocked default.
- Documented Bink video behavior, the planned anchored UI design, controller
  behavior and all supported option combinations.

## v0.2.1-alpha.1 - 2026-08-27

- Added engine-level Hor+ correction at arbitrary aspect ratios for the common
  DirectX 11/DirectX 12 projection path.
- Corrected native render-surface dimensions before renderer initialization;
  the patch is event-driven and does not rewrite memory every few milliseconds.
- Added a proportion-preserving FOV multiplier with `1.000` as the original
  vertical-FOV profile.
- Added independent ultrawide/FOV and FPS override modules. Either can be
  disabled completely, including ready-made `fps-only-120` and
  `ultrawide-only` profiles.
- Added stable 60 FPS, optional 30 FPS and experimental 120 FPS values. The 120
  mode remains experimental because scripted-scene stalls have been observed.
- Added an optional centered 16:9 D3D12 UI path. It remains experimental
  because some fullscreen effects share the identified shader.
- Added reversible Windows and Linux installers, graphical configurators,
  executable validation, and reversible Linux native/Gamescope launch modes.
- Added fail-closed compatibility checks for unknown executable updates.
