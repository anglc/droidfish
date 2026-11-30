#!/usr/bin/env bash
# zts006 桌面：启动 / 轻量重启 ColaChess_Phone（平板+电视在 zts014）
LOG="$HOME/cola-chess/build/phone-launch.log"
mkdir -p "$(dirname "$LOG")"
MAIN="$HOME/cola-chess/scripts/cola-phone-restart-light.sh"

if [[ ! -t 0 ]] && command -v gnome-terminal >/dev/null 2>&1; then
  exec gnome-terminal -- bash -lc "bash '$0'; read -r -p '按 Enter 关闭…' _"
elif [[ ! -t 0 ]] && command -v xfce4-terminal >/dev/null 2>&1; then
  exec xfce4-terminal --hold -e bash "$0"
fi

echo "启动 ColaChess_Phone（日志: $LOG）…"
setsid -f -- env DISPLAY="${DISPLAY:-:0}" bash "$MAIN" >>"$LOG" 2>&1 </dev/null &
echo "已后台启动。侧栏点不动可忽略。"
read -r -p "按 Enter 关闭…" _