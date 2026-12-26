#!/bin/zsh
# 桌面「抖音小手」里的按钮都走这里
H=${0:A:h}; source "$H/ctl.conf"; U=gui/$(id -u)
ON=$HOME/Library/LaunchAgents/$L.plist; OFF=$H/$L.plist
running() { launchctl print $U/$L >/dev/null 2>&1; }
start() {
  local p=$OFF; [ -f "$ON" ] && p=$ON
  running || launchctl bootstrap $U "$p" || { echo "没启动成功，看看 $H/logs/err.log"; return 1; }
  for i in {1..15}; do curl -s -m 2 --noproxy '*' http://127.0.0.1:$PORT/health >/dev/null && { echo "开着了。"; return 0; }; sleep 1; done
  echo "启动了但没有回应，看看 $H/logs/err.log"; return 1
}
stop() { running && launchctl bootout $U/$L; for i in {1..15}; do running || return 0; sleep 1; done; return 1; }
case "$1" in
  start) start ;;
  stop) stop && echo "已经关掉了。" ;;
  auto-on) [ -f "$ON" ] || { mkdir -p "$HOME/Library/LaunchAgents"; mv "$OFF" "$ON"; }; echo "以后开机会自动启动。"; start ;;
  auto-off) [ -f "$ON" ] && mv "$ON" "$OFF"; echo "以后开机不会自动启动了，现在开着的不受影响。" ;;
  info)
    echo "地址：http://$(scutil --get LocalHostName).local:$PORT/mcp"
    printf 'Bearer %s' "$(sed -n 's/^DOUYIN_MCP_TOKEN=//p' "$H/.env")" | pbcopy
    echo "令牌已经复制到剪贴板了，直接去粘贴（不会显示在这里，截图也别截到它）。" ;;
  rename)
    echo "输入你自己大号的抖音昵称（一字不差，直接回车就不改）："; read -r n
    [ -z "$n" ] && { echo "没有改。"; exit 0; }
    "$NODE" -e 'require("fs").writeFileSync(process.argv[1],JSON.stringify({bossName:process.argv[2].trim()},null,2))' "$H/config.json" "$n" && echo "改成了：$n"
    running && { stop; start; } ;;
esac
