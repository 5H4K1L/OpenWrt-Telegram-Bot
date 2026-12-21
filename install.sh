#!/bin/sh
# OpenWrt Telegram Bot installer.
# Works on any OpenWrt / ImmortalWrt 22.03+ router with curl.
# Run it on the router:
#   sh install.sh
set -e
cd "$(dirname "$0")"

if ! command -v curl >/dev/null 2>&1; then
	echo "curl is missing. Install it first: apk add curl" >&2
	echo "(older builds: opkg update && opkg install curl)" >&2
	exit 1
fi

cp files/usr/bin/telegram-router-bot /usr/bin/
cp files/etc/init.d/telegram-router-bot /etc/init.d/
# keep the old config if there is one, it may hold the token
[ -f /etc/config/telegram_router_bot ] ||
	cp files/etc/config/telegram_router_bot /etc/config/
chmod +x /usr/bin/telegram-router-bot /etc/init.d/telegram-router-bot

# keep these across sysupgrade
for p in /usr/bin/telegram-router-bot /etc/init.d/telegram-router-bot \
	/etc/config/telegram_router_bot /etc/telegram-router-bot.offset; do
	grep -qx "$p" /etc/sysupgrade.conf 2>/dev/null || echo "$p" >> /etc/sysupgrade.conf
done

cat <<'EOF'
Installed. Now set up the bot:

  1. Talk to @BotFather on Telegram, /newbot, copy the token.
  2. Get your numeric chat id from @userinfobot.
  3. On the router run:

       uci set telegram_router_bot.main.token='your-token-here'
       uci set telegram_router_bot.main.chat_id='your-chat-id'
       uci set telegram_router_bot.main.enabled='1'
       uci commit telegram_router_bot
       /etc/init.d/telegram-router-bot enable
       /etc/init.d/telegram-router-bot start

  4. Send /help to your bot to check it works.

Keep the token to yourself, do not paste it in chat or git.
EOF
