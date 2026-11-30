#!/usr/bin/env bash
# zts014 桌面入口：独立 user 服务启动，避免脚本结束杀掉模拟器
set -euo pipefail
MAIN="$HOME/cola-chess/scripts/cola-zts014-emulators.sh"
LOG="$HOME/cola-chess/build/zts014-emulators.log"
mkdir -p "$(dirname "$LOG")"
: >"$LOG"

export DISPLAY="${DISPLAY:-:0}"
if [[ -z "${XAUTHORITY:-}" || ! -r "${XAUTHORITY}" ]]; then
  XAUTHORITY="$(ls -t /run/user/"$(id -u)"/.mutter-Xwaylandauth.* 2>/dev/null | head -1 || true)"
fi
export XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"

systemctl --user reset-failed 'cola-zts014-emulators*' 2>/dev/null || true
UNIT="cola-zts014-emulators-$(date +%s)"

systemd-run --user \
  --unit="$UNIT" \
  --working-directory="$HOME" \
  --setenv=DISPLAY="$DISPLAY" \
  --setenv=XAUTHORITY="$XAUTHORITY" \
  --setenv=HOME="$HOME" \
  --setenv=USER="${USER:-zts014}" \
  --setenv=ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}" \
  --setenv=COLA_TABLET_RAM_MB=4096 \
  --setenv=COLA_TV_RAM_MB=3072 \
  --setenv=COLA_EMULATOR_CORES=4 \
  --property=KillMode=process \
  --property=StandardOutput=append:"$LOG" \
  --property=StandardError=append:"$LOG" \
  /bin/bash "$MAIN"

echo "已启动 $UNIT（平板 4G / 电视 3G / 4 核）"
echo "日志: $LOG"
echo "约 2～4 分钟后应出现窗口。弹「无响应」可先点 Wait。"
if [[ -t 0 ]]; then
  read -r -p "按 Enter 关闭…" _
fi
