#!/bin/sh
# quick check for the update parser: sh tests/test_parse.sh
set -e
BOT="$(dirname "$0")/../files/usr/bin/telegram-router-bot"

out=$(printf '%s' '{"ok":true,"result":[{"update_id":101,"message":{"message_id":5,"from":{"id":999,"is_bot":false},"chat":{"id":12345,"type":"private"},"date":1,"text":"/status"}},{"update_id":102,"message":{"message_id":6,"from":{"id":777},"chat":{"id":-100555,"type":"group"},"date":2,"text":"/wifi off"}}]}' | sh "$BOT" --parse)

echo "$out"
printf '%s\n' "$out" | grep -qx "$(printf '101\t12345\t/status')"
printf '%s\n' "$out" | grep -qx "$(printf '102\t-100555\t/wifi off')"
echo "parse test ok"

# button labels: raw emoji, variation selector, JSON-escaped emoji
[ "$(sh "$BOT" --map '📊 Status')" = "/status" ]
[ "$(sh "$BOT" --map '🌡️ Temp')" = "/temp" ]
[ "$(sh "$BOT" --map '🛡️ AdGuard')" = "/adguard" ]
[ "$(sh "$BOT" --map '\ud83d\udcca Status')" = "/status" ]
[ "$(sh "$BOT" --map '👥 Clients')" = "/clients" ]
[ "$(sh "$BOT" --map '🌐 PPPoE')" = "/pppoe" ]
[ "$(sh "$BOT" --map '🚀 Speed')" = "/speed" ]
[ "$(sh "$BOT" --map '❓ Help')" = "/help" ]
[ "$(sh "$BOT" --map '/wifi on')" = "/wifi on" ]
echo "button map test ok"
