#!/usr/bin/env bash
set -euo pipefail

PACKAGE_DIR="${1:?Usage: linux_package_smoke.sh EXTRACTED_PACKAGE_DIR [OFFICIAL_MGSFPSUNLOCK_ZIP]}"
FPS_ARCHIVE="${2:-}"
[[ -x "$PACKAGE_DIR/scripts/linux/install.sh" ]]
[[ -x "$PACKAGE_DIR/scripts/linux/configure.sh" ]]
[[ -x "$PACKAGE_DIR/scripts/linux/uninstall.sh" ]]
[[ -x "$PACKAGE_DIR/scripts/linux/game_dir.py" ]]
[[ -x "$PACKAGE_DIR/MGS4Ultra120-Linux-Setup.sh" ]]
[[ -x "$PACKAGE_DIR/MGS4Ultra120-Linux-Configure.sh" ]]
[[ -x "$PACKAGE_DIR/MGS4Ultra120-Linux-Uninstall.sh" ]]
[[ -f "$PACKAGE_DIR/bin/winmm.dll" ]]
[[ -f "$PACKAGE_DIR/bin/MGS4Ultra120.asi" ]]
[[ -f "$PACKAGE_DIR/bin/MGS4NativeCenteredHUD.asi" ]]
grep -qx 'v0.3.4-alpha.10' "$PACKAGE_DIR/VERSION"

FIXTURE="$(mktemp -d -t mgs4ultra120-linux-package-XXXXXX)"
cleanup() {
  if [[ "$FIXTURE" == /tmp/mgs4ultra120-linux-package-* ]]; then
    rm -rf -- "$FIXTURE"
  fi
}
trap cleanup EXIT

GAME_DIR="$FIXTURE/steamapps/common/METAL GEAR SOLID 4/MGS4"
LAUNCHER_DIR="$FIXTURE/steamapps/common/METAL GEAR SOLID 4/Launcher"
CONFIG="$FIXTURE/localconfig.vdf"
LOCAL_PACKAGE="$FIXTURE/local-package"
XDG_DATA="$FIXTURE/xdg-data"
XDG_CONFIG="$FIXTURE/xdg-config"
DESKTOP_DIR="$FIXTURE/Desktop"
STEAM_HOME="$FIXTURE/steam-home"
TEST_HOME="$FIXTURE/home"
mkdir -p -- "$GAME_DIR" "$LAUNCHER_DIR" "$DESKTOP_DIR" \
  "$STEAM_HOME/steamapps" "$TEST_HOME"
touch "$GAME_DIR/mgs4.exe"
printf 'original launcher fixture' >"$LAUNCHER_DIR/launcher.exe"
cat >"$STEAM_HOME/steamapps/libraryfolders.vdf" <<VDF
"libraryfolders"
{
  "1"
  {
    "path"  "$FIXTURE"
    "apps"
    {
      "2492670"  "1"
    }
  }
}
VDF
cat >"$FIXTURE/steamapps/appmanifest_2492670.acf" <<'VDF'
"AppState"
{
  "appid"       "2492670"
  "installdir"  "METAL GEAR SOLID 4"
}
VDF
cat >"$CONFIG" <<'VDF'
"UserLocalConfigStore"
{
  "Software"
  {
    "Valve"
    {
      "Steam"
      {
        "apps"
        {
          "2492670"
          {
            "LaunchOptions"  "PROTON_LOG=1 %command%"
          }
        }
      }
    }
  }
}
VDF

install_environment=(
  HOME="$TEST_HOME"
  STEAM_DIR="$STEAM_HOME"
  STEAM_LOCALCONFIG="$CONFIG"
  MGS4_CONFIGURE_AFTER_INSTALL=0
  MGS4_PACKAGE_INSTALL_DIR="$LOCAL_PACKAGE"
  XDG_DATA_HOME="$XDG_DATA"
  XDG_CONFIG_HOME="$XDG_CONFIG"
  MGS4_DESKTOP_DIR="$DESKTOP_DIR"
)
if [[ -n "$FPS_ARCHIVE" ]]; then
  install_environment+=(MGS4_FPS_UNLOCK_ARCHIVE="$FPS_ARCHIVE")
else
  install_environment+=(MGS4_INSTALL_FPS_UNLOCK=0)
fi

# Simulate an installer-owned alpha.5 HUD companion. The upgrade must retire
# this exact managed file and its old config before installing the native path.
mkdir -p "$GAME_DIR/scripts" "$GAME_DIR/.mgs4ultra120-backup"
printf '%s\n' 'managed alpha.5 HUD fixture' \
  >"$GAME_DIR/scripts/MGS4CenteredHUD16x9.asi"
sha256sum "$GAME_DIR/scripts/MGS4CenteredHUD16x9.asi" | awk '{print $1}' \
  >"$GAME_DIR/.mgs4ultra120-backup/MGS4CenteredHUD16x9.asi.installed.sha256"
printf '%s\n' '[MGS4Ultra120HUD]' 'Mode=CenteredHUD16x9Preview1' 'Enabled=1' \
  >"$GAME_DIR/mgs4_centered_hud_16x9.ini"

env "${install_environment[@]}" "$PACKAGE_DIR/MGS4Ultra120-Linux-Setup.sh" "$GAME_DIR"
[[ -x "$LOCAL_PACKAGE/MGS4Ultra120-Linux-Configure.sh" ]]
[[ -f "$GAME_DIR/winmm.dll" ]]
[[ -f "$GAME_DIR/mgs4_ultrawide.ini" ]]
[[ -f "$GAME_DIR/mgs4_native_centered_hud.ini" ]]
[[ -f "$GAME_DIR/scripts/MGS4Ultra120.asi" ]]
[[ -f "$GAME_DIR/scripts/MGS4NativeCenteredHUD.asi" ]]
[[ ! -e "$GAME_DIR/scripts/MGS4CenteredHUD16x9.asi" ]]
[[ ! -e "$GAME_DIR/mgs4_centered_hud_16x9.ini" ]]
cmp -s "$PACKAGE_DIR/bin/launcher.exe" "$LAUNCHER_DIR/launcher.exe"
if [[ -n "$FPS_ARCHIVE" ]]; then
  [[ -f "$GAME_DIR/scripts/MGSFPSUnlock.asi" ]]
  [[ -f "$GAME_DIR/scripts/MGSFPSUnlock.ini" ]]
  grep -q '^TargetFrameRate = 120$' "$GAME_DIR/scripts/MGSFPSUnlock.ini"
else
  [[ ! -e "$GAME_DIR/scripts/MGSFPSUnlock.asi" ]]
  [[ ! -e "$GAME_DIR/scripts/MGSFPSUnlock.ini" ]]
fi
grep -q 'WINEDLLOVERRIDES=\\"winmm=n,b\\" PROTON_LOG=1 %command%' "$CONFIG"
[[ -x "$XDG_DATA/applications/mgs4ultra120-configure.desktop" ]]
[[ -x "$DESKTOP_DIR/MGS4 Ultra120 Configurator.desktop" ]]
grep -q "Exec=\"$LOCAL_PACKAGE/MGS4Ultra120-Linux-Configure.sh\"" \
  "$DESKTOP_DIR/MGS4 Ultra120 Configurator.desktop"
grep -q '^Name=MGS4 Ultra120 v0.3.4-alpha.10 Configurator$' \
  "$DESKTOP_DIR/MGS4 Ultra120 Configurator.desktop"
grep -Fxq "$GAME_DIR" "$XDG_CONFIG/mgs4Ultra120/game-dir"
grep -Fxq 'v0.3.4-alpha.10' "$GAME_DIR/.mgs4ultra120-backup/installed-version"

printf '%s\n' 'v0.3.4-alpha.1' \
  >"$GAME_DIR/.mgs4ultra120-backup/installed-version"
if XDG_CONFIG_HOME="$XDG_CONFIG" \
    "$LOCAL_PACKAGE/scripts/linux/configure.sh" stable \
    >"$FIXTURE/stale-configurator.out" 2>&1; then
  echo "A mismatched Linux configurator was not rejected." >&2
  exit 1
fi
grep -q 'mismatched/stale\|configurator belongs to' \
  "$FIXTURE/stale-configurator.out"
printf '%s\n' 'v0.3.4-alpha.10' \
  >"$GAME_DIR/.mgs4ultra120-backup/installed-version"

XDG_CONFIG_HOME="$XDG_CONFIG" \
  "$LOCAL_PACKAGE/scripts/linux/configure.sh" stable
grep -q '^FPSOverrideEnabled=0$' "$GAME_DIR/mgs4_ultrawide.ini"
grep -q '^FOVMultiplier=1.200$' "$GAME_DIR/mgs4_ultrawide.ini"
grep -q '^NativeCameraFOV=1$' "$GAME_DIR/mgs4_ultrawide.ini"
grep -q '^ExperimentalCinematicFOV=0$' "$GAME_DIR/mgs4_ultrawide.ini"
grep -q '^CinematicFOVMultiplier=inherit$' "$GAME_DIR/mgs4_ultrawide.ini"
grep -q '^SupersamplingEnabled=0$' "$GAME_DIR/mgs4_ultrawide.ini"
grep -q '^ControllerProfileFixEnabled=0$' "$GAME_DIR/mgs4_ultrawide.ini"
grep -q '^Enabled=0$' "$GAME_DIR/mgs4_native_centered_hud.ini"
grep -q '^CenterSubtitles=1$' "$GAME_DIR/mgs4_native_centered_hud.ini"
grep -q '^CenterMovies=1$' "$GAME_DIR/mgs4_native_centered_hud.ini"
grep -q '^CenterTVMovies=1$' "$GAME_DIR/mgs4_native_centered_hud.ini"
grep -q '^CenterInventoryPreviews=1$' "$GAME_DIR/mgs4_native_centered_hud.ini"
grep -q '^CorrectPauseMapAspect=1$' "$GAME_DIR/mgs4_native_centered_hud.ini"
grep -q '^CorrectCodecRealtimeAspect=1$' "$GAME_DIR/mgs4_native_centered_hud.ini"
grep -q '^CorrectMissionBriefingAspect=1$' "$GAME_DIR/mgs4_native_centered_hud.ini"
grep -q '^ExpandVerifiedFullscreenBackgrounds=1$' "$GAME_DIR/mgs4_native_centered_hud.ini"

# Managed updates preserve explicit rendering, input and native-HUD choices.
sed -i 's/^NativeCameraFOV=.*/NativeCameraFOV=0/' "$GAME_DIR/mgs4_ultrawide.ini"
sed -i 's/^ExperimentalCinematicFOV=.*/ExperimentalCinematicFOV=1/' "$GAME_DIR/mgs4_ultrawide.ini"
sed -i 's/^CinematicFOVMultiplier=.*/CinematicFOVMultiplier=1.100/' "$GAME_DIR/mgs4_ultrawide.ini"
sed -i 's/^FOVMultiplier=.*/FOVMultiplier=1.350/' "$GAME_DIR/mgs4_ultrawide.ini"
sed -i 's/^ControllerProfileFixEnabled=.*/ControllerProfileFixEnabled=1/' "$GAME_DIR/mgs4_ultrawide.ini"
sed -i 's/^Enabled=.*/Enabled=1/' "$GAME_DIR/mgs4_native_centered_hud.ini"
sed -i 's/^CorrectPauseMapAspect=.*/CorrectPauseMapAspect=0/' "$GAME_DIR/mgs4_native_centered_hud.ini"
sed -i '/^CorrectCodecRealtimeAspect=/d;/^CorrectMissionBriefingAspect=/d' \
  "$GAME_DIR/mgs4_native_centered_hud.ini"
env "${install_environment[@]}" "$PACKAGE_DIR/MGS4Ultra120-Linux-Setup.sh" "$GAME_DIR"
grep -q '^NativeCameraFOV=0$' "$GAME_DIR/mgs4_ultrawide.ini"
grep -q '^ExperimentalCinematicFOV=1$' "$GAME_DIR/mgs4_ultrawide.ini"
grep -q '^CinematicFOVMultiplier=1.100$' "$GAME_DIR/mgs4_ultrawide.ini"
grep -q '^FOVMultiplier=1.350$' "$GAME_DIR/mgs4_ultrawide.ini"
grep -q '^ControllerProfileFixEnabled=1$' "$GAME_DIR/mgs4_ultrawide.ini"
grep -q '^Enabled=1$' "$GAME_DIR/mgs4_native_centered_hud.ini"
grep -q '^CorrectPauseMapAspect=0$' "$GAME_DIR/mgs4_native_centered_hud.ini"
grep -q '^CorrectCodecRealtimeAspect=1$' "$GAME_DIR/mgs4_native_centered_hud.ini"
grep -q '^CorrectMissionBriefingAspect=1$' "$GAME_DIR/mgs4_native_centered_hud.ini"

STEAM_LOCALCONFIG="$CONFIG" XDG_CONFIG_HOME="$XDG_CONFIG" \
  XDG_DATA_HOME="$XDG_DATA" MGS4_DESKTOP_DIR="$DESKTOP_DIR" \
  "$LOCAL_PACKAGE/scripts/linux/uninstall.sh"
[[ ! -e "$GAME_DIR/winmm.dll" ]]
[[ ! -e "$GAME_DIR/mgs4_ultrawide.ini" ]]
[[ ! -e "$GAME_DIR/mgs4_native_centered_hud.ini" ]]
[[ ! -e "$GAME_DIR/scripts/MGS4Ultra120.asi" ]]
[[ ! -e "$GAME_DIR/scripts/MGS4NativeCenteredHUD.asi" ]]
[[ ! -e "$GAME_DIR/scripts/MGSFPSUnlock.ini" ]]
[[ ! -e "$GAME_DIR/scripts/MGSFPSUnlock.asi" ]]
grep -q 'original launcher fixture' "$LAUNCHER_DIR/launcher.exe"
grep -q '"LaunchOptions"[[:space:]]*"PROTON_LOG=1 %command%"' "$CONFIG"
[[ ! -e "$XDG_DATA/applications/mgs4ultra120-configure.desktop" ]]
[[ ! -e "$DESKTOP_DIR/MGS4 Ultra120 Configurator.desktop" ]]
[[ ! -e "$XDG_CONFIG/mgs4Ultra120/game-dir" ]]

echo "Linux package install/configure/uninstall smoke test passed."
