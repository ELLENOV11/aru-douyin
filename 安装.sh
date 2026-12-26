#!/bin/zsh
# 抖音小手 安装脚本（macOS）  整理：Elle & Levin
S=${0:A:h}; H=${DOUYIN_DIR:-$HOME/douyin-mcp}; PORT=${DOUYIN_PORT:-8910}; L=${DOUYIN_LABEL:-com.local.douyin-mcp}; B=${DOUYIN_BUTTONS:-$HOME/Desktop/抖音小手}
NODE=$(command -v node); [ -z "$NODE" ] && { echo "没找到 Node.js，先去 nodejs.org 装 LTS 版，再运行一次。"; exit 1; }
[ "$("$NODE" -p 'process.versions.node.split(".")[0]')" -ge 20 ] || { echo "Node.js 版本太旧，要 20 以上。"; exit 1; }
[ -d "/Applications/Google Chrome.app" ] || { echo "没找到 Google Chrome，先装一下。"; exit 1; }
[ -e "$H" ] && { echo "$H 已经有了，为了不覆盖你的东西，先停在这里。"; exit 1; }
[ -e "$B" ] && { echo "$B 已经有了，先改个名字再运行。"; exit 1; }
curl -s -m 2 --noproxy '*' http://127.0.0.1:$PORT/health >/dev/null && { echo "$PORT 端口已经有别的程序在用。"; exit 1; }
echo "输入你自己大号的抖音昵称（一字不差，TA 只会给这个号发私信）："; read -r n; [ -z "$n" ] && { echo "没填，先不装。"; exit 1; }
# 中途失败就把刚建的文件夹收掉，修好后可以直接重装
fail() { echo "$1"; cd "$HOME"; rm -rf "$H"; exit 1; }
mkdir -p "$H"/{assets,logs,data,素材} && chmod 700 "$H" && cp "$S"/{douyin-mcp.mjs,package.json,ctl.sh,授权说明.txt} "$H/" && cp "$S/assets/blank.png" "$H/assets/" || fail "文件没复制过去。如果弹过「终端想访问文件夹」，点允许，再运行一次。"
cd "$H" || exit 1
echo "正在装依赖，等一两分钟……"
export PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 PATH="${NODE:h}:$PATH"
N=(npm install --no-fund --no-audit --no-update-notifier --loglevel=error --fetch-retries=1 --fetch-timeout=60000)
$N || { echo "默认下载源没连上，换国内镜像再试……"; $N --registry=${DOUYIN_MIRROR:-https://registry.npmmirror.com}; } || fail "依赖没装上，检查网络后再运行一次。"
(umask 077; echo "DOUYIN_MCP_TOKEN=$(openssl rand -hex 16)" > .env; [ "$PORT" = 8910 ] || echo "DOUYIN_MCP_PORT=$PORT" >> .env)
"$NODE" -e 'require("fs").writeFileSync("config.json",JSON.stringify({bossName:process.argv[1].trim()},null,2))' "$n"
printf 'L=%q\nPORT=%q\nNODE=%q\n' "$L" "$PORT" "$NODE" > ctl.conf
"$NODE" -e '
const [f,L,N,H]=process.argv.slice(1),x=s=>s.replace(/&/g,"&amp;").replace(/</g,"&lt;");
require("fs").writeFileSync(f,`<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>${x(L)}</string>
<key>ProgramArguments</key><array><string>${x(N)}</string><string>--env-file=${x(H)}/.env</string><string>${x(H)}/douyin-mcp.mjs</string></array>
<key>WorkingDirectory</key><string>${x(H)}</string>
<key>RunAtLoad</key><true/><key>KeepAlive</key><true/><key>ThrottleInterval</key><integer>10</integer>
<key>LimitLoadToSessionType</key><string>Aqua</string>
<key>StandardOutPath</key><string>${x(H)}/logs/out.log</string><key>StandardErrorPath</key><string>${x(H)}/logs/err.log</string>
</dict></plist>`)' "$H/$L.plist" "$L" "$NODE" "$H"
mkdir -p "$B"; ln -s "$H/素材" "$B/素材"
btn() { printf '#!/bin/zsh\nzsh %q %s\n' "$H/ctl.sh" "$2" > "$B/$1.command"; chmod +x "$B/$1.command"; }
btn 手动开启 start; btn 手动关闭 stop; btn 开机自启 auto-on; btn 开机不自启 auto-off; btn 复制令牌和看地址 info; btn 改我的抖音昵称 rename
zsh "$H/ctl.sh" start || exit 1
echo; echo "装好了。桌面多了一个「抖音小手」文件夹。"; zsh "$H/ctl.sh" info
