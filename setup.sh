#!/data/data/com.termux/files/usr/bin/bash
# tether-droid setup: run once in Termux on the Android
set -eu

MAC_IP="100.107.234.14"
MAC_PORT="7322"
MAC_USER="altair"

echo "=== tether-droid setup ==="

# 1. Install what tether needs
pkg update -y
pkg install -y openssh tmux git curl fzf termux-api

# 2. SSH key for the Mac door
KEY="$HOME/.ssh/tether"
if [ ! -f "$KEY" ]; then
  mkdir -p "$HOME/.ssh"
  ssh-keygen -t ed25519 -N "" -f "$KEY" -C "android"
  echo ""
  echo "=== COPY THIS KEY TO THE MAC ==="
  echo "Run on the Mac:"
  echo "  echo '$(cat "$KEY.pub")' >> ~/.config/tether/authorized_keys"
  echo ""
  echo "Then run this script again."
  exit 0
fi

# 3. SSH config so 't' connects
mkdir -p "$HOME/.ssh"
if ! grep -q "Host mac" "$HOME/.ssh/config" 2>/dev/null; then
  cat >> "$HOME/.ssh/config" <<EOF

Host mac
  HostName $MAC_IP
  Port $MAC_PORT
  User $MAC_USER
  IdentityFile $KEY
  StrictHostKeyChecking accept-new
EOF
  echo "SSH config: added 'mac'"
fi

# 4. The 't' alias — one letter, into the tether
mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/t" <<'SCRIPT'
#!/data/data/com.termux/files/usr/bin/bash
ssh mac
SCRIPT
chmod +x "$HOME/.local/bin/t"

# 5. tether-dot and tether-hang over SSH
cat > "$HOME/.local/bin/tether-dot" <<'SCRIPT'
#!/data/data/com.termux/files/usr/bin/bash
ssh mac -o LogLevel=ERROR "TETHER=\$HOME/tether \$HOME/tether/bin/tether-dot"
SCRIPT
chmod +x "$HOME/.local/bin/tether-dot"

cat > "$HOME/.local/bin/tether-hang" <<'SCRIPT'
#!/data/data/com.termux/files/usr/bin/bash
ssh mac -o LogLevel=ERROR "TETHER=\$HOME/tether \$HOME/tether/bin/tether-hang $*"
SCRIPT
chmod +x "$HOME/.local/bin/tether-hang"

# 6. poi-clock on the phone
cat > "$HOME/.local/bin/poi-clock" <<'SCRIPT'
#!/data/data/com.termux/files/usr/bin/bash
ssh mac -o LogLevel=ERROR "poi-clock $*"
SCRIPT
chmod +x "$HOME/.local/bin/poi-clock"

# 7. PATH
if ! grep -q '.local/bin' "$HOME/.bashrc" 2>/dev/null; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
fi

# 8. Termux extra keys
mkdir -p "$HOME/.termux"
cat > "$HOME/.termux/termux.properties" <<'KEYS'
extra-keys = [['ESC','/','-','HOME','UP','END','PGUP'],['TAB','CTRL','ALT','LEFT','DOWN','RIGHT','PGDN']]
KEYS

# 9. Test connection
echo ""
echo "=== Testing connection ==="
if ssh mac -o ConnectTimeout=5 "echo 'connected to mac'"; then
  echo ""
  echo "=== DONE ==="
  echo "Type 't' to enter the tether."
  echo "Type 'tether-dot' to check the dot."
  echo "Reload Termux for extra keys."
else
  echo ""
  echo "Connection failed. Check:"
  echo "  1. Tailscale running on both devices"
  echo "  2. SSH key added to Mac (~/.config/tether/authorized_keys)"
  echo "  3. tether-door open on Mac (tether-door status)"
fi
