#!/usr/bin/env bash
# zts014：关掉旧实例 → 启动平板(5556)+电视(5558)窗口
# 用法: bash ~/cola-chess/scripts/cola-zts014-emulators.sh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

pick_xauth() {
  local a
  if [[ -n "${XAUTHORITY:-}" && -r "${XAUTHORITY}" ]]; then
    echo "$XAUTHORITY"
    return 0
  fi
  a="$(ls -t /run/user/"$(id -u)"/.mutter-Xwaylandauth.* 2>/dev/null | head -1 || true)"
  if [[ -n "$a" && -r "$a" ]]; then
    echo "$a"
    return 0
  fi
  if [[ -r "$HOME/.Xauthority" ]]; then
    echo "$HOME/.Xauthority"
    return 0
  fi
  return 1
}

export DISPLAY="${DISPLAY:-:0}"
if ! XAUTH="$(pick_xauth)"; then
  echo "找不到 XAUTHORITY（Wayland 下应为 /run/user/\$UID/.mutter-Xwaylandauth.*）" >&2
  exit 1
fi
export XAUTHORITY="$XAUTH"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
export PATH="$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools:$PATH"
export QT_QPA_PLATFORM=xcb
export COLA_EMULATOR_HEADLESS=0
export COLA_EMULATOR_NO_AUDIO=1
export COLA_EMULATOR_GPU="${COLA_EMULATOR_GPU:-swangle}"
export COLA_EMULATOR_CORES="${COLA_EMULATOR_CORES:-4}"
export COLA_TABLET_RAM_MB="${COLA_TABLET_RAM_MB:-4096}"
export COLA_TV_RAM_MB="${COLA_TV_RAM_MB:-3072}"
export COLA_STAGGER_TV_SEC="${COLA_STAGGER_TV_SEC:-60}"
export COLA_DEVICES=tablet,tv
export COLA_STOP_OLD_EMULATORS=1
export COLA_SKIP_SMOKE=1
export COLA_PROPS="$ROOT/cola-avd.properties"
export COLA_APK="${COLA_APK:-$ROOT/ColaChess-debug.apk}"

if ! xdpyinfo -display "$DISPLAY" >/dev/null 2>&1; then
  echo "打不开 $DISPLAY（XAUTHORITY=$XAUTHORITY）。请在 zts014 已登录桌面时运行。" >&2
  exit 1
fi

echo "[cola] DISPLAY=$DISPLAY XAUTHORITY=$XAUTHORITY GPU=$COLA_EMULATOR_GPU"
echo "[cola] 启动平板+电视（约 2～4 分钟）…"
exec bash "$ROOT/scripts/cola-avd-node.sh"