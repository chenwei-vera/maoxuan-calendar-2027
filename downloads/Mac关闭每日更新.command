#!/bin/bash
# 2027 毛选日历（在线版）· 关闭 Mac 每日自动更新
set -euo pipefail

PLIST="$HOME/Library/LaunchAgents/com.maoxuan.calendar2027.online.plist"
RUNNER="$HOME/.local/bin/maoxuan-2027-online-wallpaper.sh"
CACHE_DIR="$HOME/.cache/maoxuan-calendar-2027"

launchctl unload "$PLIST" 2>/dev/null || true
rm -f "$PLIST" "$RUNNER"
rm -rf "$CACHE_DIR"

echo ""
echo "✅ 已关闭「2027 毛选日历（在线版）」Mac 每日自动更新并清理缓存。"
echo ""
read -r -p "按回车键关闭窗口..."
