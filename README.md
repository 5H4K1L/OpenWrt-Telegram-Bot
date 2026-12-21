<div align="center">

# OpenWrt Telegram Bot

**Control any OpenWrt / ImmortalWrt router from Telegram.**

*Status · Clients · PPPoE · Temperature · AdGuard · Speedtest · Wi-Fi · Reboot*

[![Platform](https://img.shields.io/badge/OpenWrt%20%2F%20ImmortalWrt-22.03%2B-C8EC2E?style=flat-square&labelColor=1a1a1a)](#requirements)
[![Any router](https://img.shields.io/badge/any%20OpenWrt%20router-arm%20%7C%20mips%20%7C%20x86-C8EC2E?style=flat-square&labelColor=1a1a1a)](#requirements)
[![Stack](https://img.shields.io/badge/stack-shell%20%2B%20curl-C8EC2E?style=flat-square&labelColor=1a1a1a)](#how-it-works)
[![CGNAT](https://img.shields.io/badge/CGNAT-no%20port%20forwarding-C8EC2E?style=flat-square&labelColor=1a1a1a)](#how-it-works)

</div>

![Demo](assets/demo.svg)

---

## Overview

A small Telegram bot that runs **on the router itself** and lets you
check and control it from your phone: is the PPPoE up, who is
connected, how hot is the board, what is AdGuard blocking, how fast
is the line right now.

It is just a POSIX shell script using `curl` — no Python, no jq,
nothing heavy to install. The router polls Telegram itself, so it
works fine behind CGNAT with no port forwarding.

It is not tied to any board or vendor: if your router runs
OpenWrt / ImmortalWrt 22.03+ and has `curl`, it should run this.
It was built and hardware-tested on a Radxa Cubie A5E (1GB), and
the script is plain POSIX shell, so arm, mips and x86 routers are
all fine. A few commands depend on what your router has — `/temp`
needs a thermal sensor, `/wifi` needs a radio, `/pppoe` needs a
PPPoE WAN — the rest work everywhere.

## Highlights

| | |
|---|---|
| 📊 **Status** | Uptime, load, RAM, free space, WAN IP and temperature in one message |
| 👥 **Clients** | DHCP clients and Wi-Fi stations with IP and MAC |
| 🌐 **PPPoE** | Connection state, IP, gateway and traffic counters |
| 🌡 **Temperature** | Hottest sensor, one clean line |
| 🛡 **AdGuard** | Query / blocked stats from AdGuard Home |
| 🚀 **Speedtest** | Download, upload, ping and packet loss via `speedtest-go` |
| 📶 **Wi-Fi toggle** | Turn the radio on or off from chat |
| 🔁 **Reboot** | Behind a confirmation word, so it never fires by accident |
| ⌨️ **Button menu** | Reply-keyboard menu — most things are one tap |

## Commands

| Command | What it does |
|---|---|
| `/status` | Uptime, load, RAM, storage, WAN IP, temperature |
| `/clients` | Connected DHCP / Wi-Fi clients |
| `/pppoe` | PPPoE state, IP, gateway, traffic |
| `/speed` | Run a speedtest (needs `speedtest-go`) |
| `/temp` | Board temperature |
| `/adguard` | AdGuard Home statistics |
| `/wifi on` · `/wifi off` | Turn the Wi-Fi radio on or off |
| `/reboot confirm` | Reboot the router |
| `/menu` | Show the button menu |
| `/help` | List commands |

The reply-keyboard menu (Status, Clients, PPPoE, Temp, AdGuard,
Speed, Help) is toggleable: the grid button in the message box
shows/hides it, and `/menu` brings it back.

## How it works

- One shell script, long-polling Telegram's `getUpdates` with `curl`.
  Outbound only — no inbound ports, works behind CGNAT.
- Replies use Telegram HTML formatting with emoji labels, so the
  output reads well on a phone.
- Only one configured chat id can control it. Messages from anyone
  else are silently ignored.
- The update offset is saved before a command runs, so a reboot
  command is never replayed after the router comes back.

## Requirements

- Any router running OpenWrt / ImmortalWrt 22.03+
- `curl` — `apk add curl` on new builds,
  `opkg update && opkg install curl` on older ones
- Optional: `speedtest-go` for `/speed`, AdGuard Home for `/adguard`

## Install

Clone the repo and copy it to the router:

```sh
git clone https://github.com/5H4K1L/OpenWrt-Telegram-Bot.git
scp -r OpenWrt-Telegram-Bot root@192.168.1.1:/tmp/
ssh root@192.168.1.1
cd /tmp/OpenWrt-Telegram-Bot && sh install.sh
```

Use your router's own LAN address instead of `192.168.1.1`.
No git on the router? That is fine — clone on your computer and
copy the folder over, or download the repo zip from GitHub.

Before you start, create a bot with
[@BotFather](https://t.me/BotFather) and get your numeric user id
from [@userinfobot](https://t.me/userinfobot).

The installer then asks, right in the terminal:

```
Enter your bot token:
Enter your user ID:
```

Paste the token (it stays hidden while you type), press Enter,
type your user id, press Enter — it writes the UCI config,
enables and starts the service for you. Send `/help` to your bot
to check it works. Re-running the installer keeps your current
token/id if you just press Enter.

For full `/adguard` stats, AdGuard wants a login. Set
`adguard_user` and `adguard_pass` in the UCI config — a separate
AdGuard user just for the bot works fine, no need to use your admin
password. Without a login the bot falls back to counting the local
query log.

The installer adds the files to `/etc/sysupgrade.conf`, so they
survive a sysupgrade. You can also copy `files/` into a firmware
build overlay. The bot stays off until a token is set.

## Security notes

- The bot token is **not** in this repo. It lives in UCI on the
  router: `/etc/config/telegram_router_bot` (mode 600).
- The token is passed to curl through stdin, so it does not show
  up in `ps`.
- Never paste your token into chat, issues or commits. If it ever
  leaks, revoke it in @BotFather and set a new one.

## Files

```
files/usr/bin/telegram-router-bot     the bot itself
files/etc/init.d/telegram-router-bot  procd service
files/etc/config/telegram_router_bot  UCI config
install.sh                            installer
tests/test_parse.sh                   parser / button test
```
