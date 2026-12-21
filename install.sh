#!/bin/sh
# Install telegram-router-bot on OpenWrt/ImmortalWrt. Run on the router:
#   sh install.sh
set -e
cd "$(dirname "$0")"

command -v curl >/dev/null 2>&1 || {
	echo "curl লাগবে: apk add curl  (বা opkg update && opkg install curl)" >&2
	exit 1
}

cp files/usr/bin/telegram-router-bot /usr/bin/
cp files/etc/init.d/telegram-router-bot /etc/init.d/
[ -f /etc/config/telegram_router_bot ] ||
	cp files/etc/config/telegram_router_bot /etc/config/
chmod +x /usr/bin/telegram-router-bot /etc/init.d/telegram-router-bot

# Survive sysupgrade
for p in /usr/bin/telegram-router-bot /etc/init.d/telegram-router-bot \
	/etc/config/telegram_router_bot /etc/telegram-router-bot.offset; do
	grep -qx "$p" /etc/sysupgrade.conf 2>/dev/null || echo "$p" >> /etc/sysupgrade.conf
done

cat <<'EOF'
✅ Installed. এখন নিজে token বসাও (chat-এ পাঠিও না):
  1. Telegram-এ @BotFather → /newbot → token নাও
  2. @userinfobot থেকে নিজের numeric chat id নাও
  3. Router-এ:
       uci set telegram_router_bot.main.token='<token>'
       uci set telegram_router_bot.main.chat_id='<chat_id>'
       uci set telegram_router_bot.main.enabled='1'
       uci commit telegram_router_bot
       /etc/init.d/telegram-router-bot enable
       /etc/init.d/telegram-router-bot start
  4. Bot-কে /help পাঠিয়ে test করো।
EOF
