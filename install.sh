#!/bin/sh
# OpenWrt Telegram Bot installer.
# Works on any OpenWrt / ImmortalWrt 22.03+ router with curl.
# Run it on the router:
#   sh install.sh
# It asks for your bot token and user id, then starts the bot.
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
chmod 600 /etc/config/telegram_router_bot

# keep these across sysupgrade
for p in /usr/bin/telegram-router-bot /etc/init.d/telegram-router-bot \
	/etc/config/telegram_router_bot /etc/telegram-router-bot.offset; do
	grep -qx "$p" /etc/sysupgrade.conf 2>/dev/null || echo "$p" >> /etc/sysupgrade.conf
done

echo
echo "Bot installed. A few quick questions:"
echo "  token   -> talk to @BotFather on Telegram, /newbot"
echo "  user id -> ask @userinfobot on Telegram"
echo

old_token=$(uci -q get telegram_router_bot.main.token || true)
old_id=$(uci -q get telegram_router_bot.main.chat_id || true)

# --- bot token (hidden while typing) ---
while :; do
	if [ -n "$old_token" ]; then
		printf 'Enter your bot token (press Enter to keep the current one): '
	else
		printf 'Enter your bot token: '
	fi
	if [ -t 0 ]; then stty -echo 2>/dev/null || true; fi
	read -r token || token=""
	if [ -t 0 ]; then stty echo 2>/dev/null || true; echo; fi
	[ -n "$token" ] || token=$old_token
	case "$token" in
	*:*) break ;;
	*) echo "That does not look like a bot token (it has a colon in it). Try again." ;;
	esac
done

# --- user id ---
while :; do
	if [ -n "$old_id" ]; then
		printf 'Enter your user ID (press Enter to keep %s): ' "$old_id"
	else
		printf 'Enter your user ID: '
	fi
	read -r user_id || user_id=""
	[ -n "$user_id" ] || user_id=$old_id
	# plain number, or a negative group id like -100123456
	digits=${user_id#-}
	case "$digits" in
	''|*[!0-9]*) echo "User ID is just a number, like 123456789. Try again." ;;
	*) break ;;
	esac
done

uci set telegram_router_bot.main.token="$token"
uci set telegram_router_bot.main.chat_id="$user_id"
uci set telegram_router_bot.main.enabled='1'
uci commit telegram_router_bot

/etc/init.d/telegram-router-bot enable
/etc/init.d/telegram-router-bot restart

echo
echo "Done, the bot is running."
echo "Send /help to your bot on Telegram to check it works."
echo "Keep the token to yourself, do not paste it in chat or git."
