# telegram-router-bot

Small Telegram bot to control my OpenWrt / ImmortalWrt router.
I run it on a Radxa Cubie A5E (1GB), but it should work on any
OpenWrt 22.03+ box.

It is just a shell script using `curl`. No Python, no jq, nothing
extra to install. The router polls Telegram itself, so it works
fine behind CGNAT - no port forwarding needed.

## Commands

- `/status` - uptime, load, RAM, free space, WAN IP, temperature
- `/clients` - DHCP clients and Wi-Fi stations
- `/pppoe` - PPPoE state, IP, gateway, traffic
- `/speed` - run a speedtest (needs `speedtest-go`)
- `/temp` - CPU temperature
- `/adguard` - AdGuard Home stats
- `/wifi on` / `/wifi off` - turn the Wi-Fi radio on or off
- `/reboot confirm` - reboot the router
- `/menu` - show the button menu
- `/help` - list commands

There is also a reply-keyboard menu (Status, Clients, PPPoE, Temp,
AdGuard, Speed, Help), so most things are one tap. It is not
persistent: the grid button in the message box toggles it
show/hide, and `/menu` brings it back.

## Notes

- Only my own chat id can control it. Messages from anyone else
  are ignored.
- The bot token is not in this repo. It lives in UCI on the router:
  `/etc/config/telegram_router_bot`
- The token is passed to curl through stdin, so it does not show
  up in `ps`.
- The update offset is saved before a command runs. That way a
  reboot command is not replayed after the router comes back.

## Install

Copy this folder to the router and run:

```sh
sh install.sh
```

Then:

1. Create a bot with @BotFather and get the token.
2. Get your numeric chat id from @userinfobot.
3. Set both on the router (the installer prints the exact commands).
4. Enable and start the service, then send `/help` to your bot.

For `/adguard` full stats, AdGuard wants a login. Set
`adguard_user` and `adguard_pass` in the UCI config — a separate
AdGuard user just for the bot works fine, no need to use your
admin password. Without a login the bot falls back to counting
the local query log.

The installer adds the files to `/etc/sysupgrade.conf`, so they
survive a sysupgrade. You can also copy `files/` into a firmware
build overlay. The bot stays off until a token is set.

## Files

```
files/usr/bin/telegram-router-bot     the bot itself
files/etc/init.d/telegram-router-bot  procd service
files/etc/config/telegram_router_bot  UCI config
install.sh                            installer
tests/test_parse.sh                   parser test
```
