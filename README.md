# telegram-router-bot

Lightweight Telegram control bot for OpenWrt / ImmortalWrt routers
(built for a Radxa Cubie A5E 1GB main router; works on any OpenWrt 22.03+).

**Why shell?** The firmware has `curl` baked in but no Python/jq. This bot is
one POSIX `sh` script + `curl` long-polling — a few hundred KB RAM, no extra
packages, no cloud middleman: the router talks straight to `api.telegram.org`
(works behind CGNAT, since it's outbound-only).

## Commands

| Command | What it does |
|---|---|
| `/status` | uptime, load, RAM, root free, WAN IP, temperature |
| `/clients` | DHCP clients (IP / name / MAC) + Wi-Fi station count |
| `/pppoe` | PPPoE state, WAN IP, gateway, RX/TX |
| `/speed` | speedtest via `speedtest-go` (already in the Cubie builds) |
| `/temp` | thermal-zone temperatures |
| `/adguard` | AdGuard Home queries / blocked % / avg time |
| `/wifi on` · `/wifi off` | toggle the Wi-Fi radio (reports if the build has none) |
| `/reboot confirm` | reboot (two-step, so a stray tap can't do it) |
| `/help` | command list |

## Security model

- **Only one chat can control the router.** Messages from any other
  `chat_id` are silently ignored.
- **No token in code or git.** Token + chat id live in UCI
  (`/etc/config/telegram_router_bot`), entered by the owner on the router.
- Token is passed to curl via stdin config, so it never appears in `ps`
  output or logs.
- Update offset is persisted *before* a command runs, so a reboot can
  never replay `/reboot confirm`.

## Install

Copy this folder to the router (scp / LuCI file manager), then:

```sh
sh install.sh
```

Then follow the printed steps: create a bot with **@BotFather**, get your
numeric chat id from **@userinfobot**, set both via `uci`, enable + start
the service, send `/help` to your bot.

Optional: if AdGuard stats return nothing, set
`telegram_router_bot.main.adguard_user` / `.adguard_pass`.

Files survive `sysupgrade` (installer adds them to `/etc/sysupgrade.conf`),
and can be baked into a firmware image by copying `files/` into the build
overlay — the bot stays disabled until a token is set.

## Layout

```
files/usr/bin/telegram-router-bot        the bot (sh + curl)
files/etc/init.d/telegram-router-bot     procd service (respawn)
files/etc/config/telegram_router_bot     UCI config (token/chat_id)
install.sh                               on-router installer
tests/test_parse.sh                      getUpdates parser tests
```

No name. No face. Just commits.
