# tether-droid

Android/Termux companion to [tether](https://github.com/Azdwarf5Azdwarf/tether). One tap from ntfy → same tmux session on the Mac.

```
Mac finishes → ntfy push → phone buzzes → type 't' → you're in the tether
```

## What you get

| Command | Does |
|---|---|
| `t` | Into the tether (Mac tmux) |
| `tether-dot` | Show the dot: ● ID or ○ |
| `tether-hang` | Hang a thought on a Folgezettel ID |
| `poi-clock` | The sky right now |

## Requirements

- Android with [Termux](https://f-droid.org/packages/com.termux/) (F-Droid build)
- [Tailscale](https://tailscale.com) on both devices
- tether-door open on the Mac (`tether-door start`)

## Install

```bash
pkg install git
git clone https://github.com/Azdwarf5Azdwarf/tether-droid
cd tether-droid
bash setup.sh
```

First run prints an SSH key — copy it to the Mac:
```bash
echo 'ssh-ed25519 AAAA...' >> ~/.config/tether/authorized_keys
```

Then run `bash setup.sh` again. It tests the connection and you're done.

## How it works

Everything runs on the Mac. The phone is a window in, over Tailscale SSH, through tether-door (port 7322). No code runs locally except the SSH client. `tether-dot`, `tether-hang`, `poi-clock` all SSH to the Mac and run there.

## Troubleshooting

- **Connection refused:** `tether-door start` on the Mac, check Tailscale on both
- **Session drops on screen lock:** `termux-wake-lock` + exempt Termux from battery optimization
- **Key rejected:** make sure the key is in `~/.config/tether/authorized_keys`, not `~/.ssh/authorized_keys`

## License

MIT
