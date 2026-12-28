#!/bin/bash
# 2027 毛选日历（在线版）· Mac 桌面每日自动更新一键安装脚本
set -euo pipefail

BASE_URL="https://chenwei-vera.github.io/maoxuan-calendar-2027"
CACHE_DIR="$HOME/.cache/maoxuan-calendar-2027"
BIN_DIR="$HOME/.local/bin"
RUNNER="$BIN_DIR/maoxuan-2027-online-wallpaper.sh"
PLIST="$HOME/Library/LaunchAgents/com.maoxuan.calendar2027.online.plist"

mkdir -p "$CACHE_DIR" "$BIN_DIR" "$HOME/Library/LaunchAgents"

cat > "$RUNNER" <<EOF
#!/bin/bash
BASE_URL="$BASE_URL"
CACHE_DIR="$CACHE_DIR"
mkdir -p "\$CACHE_DIR"

TODAY=\$(date +%Y-%m-%d)
YEAR=\$(date +%Y)

if [ "\$YEAR" = "2027" ]; then
  TARGET="\$TODAY"
elif [ "\${1:-}" = "--preview" ]; then
  TARGET="2027-01-01"
else
  exit 0
fi

IMG="\$CACHE_DIR/\$TARGET.jpg"
URL="\$BASE_URL/mac/\$TARGET.jpg"

# 若本地缓存还没有当天图片，则从在线托管下载
if [ ! -s "\$IMG" ]; then
  TMP="\$IMG.tmp"
  if /usr/bin/curl -fsSL --connect-timeout 10 --max-time 30 "\$URL" -o "\$TMP"; then
    mv "\$TMP" "\$IMG"
  else
    rm -f "\$TMP"
    exit 0
  fi
fi

# 清理 7 天前的旧缓存，保持零冗余占用
find "\$CACHE_DIR" -name "*.jpg" -mtime +7 -delete 2>/dev/null || true

/usr/bin/osascript <<APPLESCRIPT
tell application "System Events"
  tell every desktop
    set picture to POSIX file "\$IMG"
  end tell
end tell
APPLESCRIPT
EOF

chmod +x "$RUNNER"

cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.maoxuan.calendar2027.online</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/bash</string>
    <string>$RUNNER</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>StartCalendarInterval</key>
  <array>
    <dict>
      <key>Hour</key>
      <integer>0</integer>
      <key>Minute</key>
      <integer>5</integer>
    </dict>
    <dict>
      <key>Hour</key>
      <integer>6</integer>
      <key>Minute</key>
      <integer>30</integer>
    </dict>
  </array>
  <key>StandardOutPath</key>
  <string>/tmp/maoxuan-calendar-2027-online.log</string>
  <key>StandardErrorPath</key>
  <string>/tmp/maoxuan-calendar-2027-online.err</string>
</dict>
</plist>
EOF

launchctl unload "$PLIST" 2>/dev/null || true
launchctl load "$PLIST"

echo "正在拉取壁纸并设置桌面..."
"$RUNNER" --preview

echo ""
echo "✅ 已开启「2027 毛选日历（在线版）」Mac 桌面每日自动更新！"
echo "   每天 00:05、06:30 及每次开机登录会自动联网同步当天壁纸（仅缓存近期数张，不占空间）。"
echo "   （若当前尚未进入 2027 年，已为你先行切换 2027 元旦壁纸预览效果。）"
echo ""
read -r -p "按回车键关闭窗口..."
