**Update both MGS4 Ultra120 plugins for Steam 1.4.2 (build 26451734).** Alpha.8 skips this executable. With alpha.9 the camera could widen while the game still drew a 16:9 image with black bars. Alpha.10 restores full-width output and retains the Steam 1.4.1 profile.

## Choose a download

- **Already using alpha.8 or alpha.9?** [Download the small update ZIP](https://github.com/drbermejor/mgs4Ultra120/releases/download/v0.3.4-alpha.10/MGS4Ultra120-v0.3.4-alpha.10-update.zip). Close MGS4, back up both ASIs outside the game folder, then copy `MGS4Ultra120.asi` and `MGS4NativeCenteredHUD.asi` from the extracted `scripts` folder into `MGS4/scripts`. Replace both files, even if the HUD is disabled. Keep your loader and INIs.
- **Fresh Windows install** — use the [manual ZIP](https://github.com/drbermejor/mgs4Ultra120/releases/download/v0.3.4-alpha.10/MGS4Ultra120-v0.3.4-alpha.10-windows-manual.zip) for a copy-only installation at normal FPS. The setup EXE and portable ZIP offer guided setup. The complete ZIP includes the manual files and documentation.
- **Linux/Proton** — use the [Linux archive](https://github.com/drbermejor/mgs4Ultra120/releases/download/v0.3.4-alpha.10/MGS4Ultra120-v0.3.4-alpha.10-linux.tar.gz) and [installation guide](https://github.com/drbermejor/mgs4Ultra120/blob/v0.3.4-alpha.10/docs/INSTALL_LINUX.md).
- The **16x9 supersampling** preset deliberately disables ultrawide. Use it only for 16:9 output.

## What changed and how to check it

The resolution patch now verifies four size getters on this build. The controller and inventory preview checks also match 1.4.2. Launch through Steam and check `MGS4/mgs4_ultrawide.log` for the 1.4.2 profile, `Resolution getters fixed before surface initialization` and `0 unresolved`. Check a 3D scene, as some videos and artwork have their own borders.

On Windows DX12 at 3440×1440, the game reported 3440×1440 render and compositor surfaces with zero horizontal offset. All four enabled core groups resolved. With Native Centered HUD enabled, all six HUD groups installed. DX11 and Proton gameplay remain unverified on this build.

## Known limitations

- Native Centered HUD stays experimental and off by default. Live Codec portraits may still look narrow. Mission Briefing control text may extend past its panel. Some startup artwork may appear compressed with the HUD enabled.
- The optional [MGSFPSUnlock](https://github.com/cipherxof/MGSFPSUnlock) is separate. This release leaves it unchanged. The Windows test used normal FPS. Start at 60 FPS when troubleshooting.

Thanks to the players who reported [#11](https://github.com/drbermejor/mgs4Ultra120/issues/11) and [#12](https://github.com/drbermejor/mgs4Ultra120/issues/12). If the problem persists, include your resolution, renderer and patch logs in a report. [Full changes](https://github.com/drbermejor/mgs4Ultra120/compare/v0.3.4-alpha.9...v0.3.4-alpha.10)
