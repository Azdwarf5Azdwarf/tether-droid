# tether-termux

Android/Termux companion to [tether](https://github.com/YOU/tether). Pairs your phone with the Mac side (ntfy + tmux) so a notification becomes one tap from the same terminal session.

```
Mac tmux job finishes -> ntfy push -> phone buzzes -> type `t` -> you're in the same tmux session
```

## What it does

- Fixes Termux friction: extra-keys row (Esc, Tab, Ctrl, arrows, `/`, `-`, `|`), menu-style Tab completion, case-insensitive completion
- Installs the tools tether expects: `openssh`, `tmux`, `git`, `curl`, `fzf`, `termux-api`
- Generates an SSH key and prints it for the Mac's `authorized_keys`
- Adds short aliases to attach to the Mac's tmux and send ntfy pings
- Optional: run `sshd` so the Mac can reach the phone too

## Requirements

- Android with [Termux](https://f-droid.org/packages/com.termux/) (F-Droid build)
- [tether](https://github.com/YOU/tether) installed on the Mac
- [Tailscale](https://tailscale.com) on both devices (stable address, works off Wi-Fi)
- Remote Login enabled on the Mac: System Settings > General > Sharing

## Install

```bash
pkg install git
git clone https://github.com/YOU/tether-termux
cd tether-termux
bash setup.sh
```

Then copy the public key the script prints into `~/.ssh/authorized_keys` on the Mac.

## Configure

Edit the top of `~/.bashrc` (added by setup):

```bash
export TETHER_TOPIC="your-topic"   # same ntfy topic tether uses on the Mac
export TETHER_MAC="mac"            # Host name from ~/.ssh/config
```

Add the Mac to `~/.ssh/config` on the phone:

```
Host mac
  HostName MAC_TAILSCALE_NAME_OR_IP
  User your-mac-username
```

## Commands

| Command | Does |
|---|---|
| `t` | Attach (or create) the `main` tmux session on the Mac |
| `tl` | List tmux sessions on the Mac |
| `ping_mac [msg]` | Send a message to your ntfy topic |
| `ll` / `gs` / `..` | `ls -lah`, `git status`, `cd ..` |

## Keys

Built into Termux: **Vol Up + T** = Tab, **Vol Down** = Ctrl, **Vol Up + E** = Esc.

The extra-keys row is set in `termux.properties` and applied with `termux-reload-settings`.

## Reverse direction: Mac to phone

```bash
# on the phone
passwd
sshd            # port 8022
termux-wake-lock
```

```
# on the Mac, ~/.ssh/config
Host phone
  HostName PHONE_TAILSCALE_NAME_OR_IP
  Port 8022
  User u0_aXXX      # output of `whoami` in Termux
```

Then `ssh phone`. To start `sshd` automatically: `echo 'sshd 2>/dev/null' >> ~/.bashrc`.

## Repo layout

```
tether-termux/
├── README.md
├── setup.sh
├── termux.properties
├── bashrc.tether
└── ssh_config.example
```

## Troubleshooting

- **Connection refused:** `sshd` isn't running in Termux, or the Mac's Remote Login is off.
- **Session drops when the screen locks:** run `termux-wake-lock` and exempt Termux from battery optimization.
- **No ntfy push:** check the topic matches on both sides: `echo $TETHER_TOPIC`.

## License

MIT
