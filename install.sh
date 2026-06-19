#!/data/data/com.termux/files/usr/bin/bash
set -e

echo "=> Installing required Termux repositories..."
pkg install -y glibc-repo x11-repo

echo "=> Installing required dependencies..."
pkg install -y glibc-runner proot dbus gnome-keyring uuid-utils curl tar

echo "=> Generating D-Bus machine-id if missing..."
if [ ! -f "$PREFIX/etc/machine-id" ]; then
    echo "$(uuidgen | tr -d '-')" > "$PREFIX/etc/machine-id"
fi

echo "=> Downloading Antigravity Standalone (wallentx/antigravity-cli-termux)..."
TMP_DIR=$(mktemp -d)
curl -sL https://github.com/wallentx/antigravity-cli-termux/releases/latest/download/antigravity-termux-standalone.tar.gz | tar -xz -C "$TMP_DIR"

echo "=> Installing Antigravity binary..."
install -m 0755 "$TMP_DIR/agy.va39" "$PREFIX/bin/agy.va39"

echo "=> Creating proot/DBus wrapper for persistent login..."
cat << 'EOF' > "$PREFIX/bin/agy"
#!/data/data/com.termux/files/usr/bin/bash

G=/data/data/com.termux/files/usr/glibc/lib

# Ensure dbus and keyring are running
DBUS_ENV_FILE="$HOME/.cache/agy-dbus-env"
if ! pgrep -x "dbus-daemon" > /dev/null; then
    dbus-launch --sh-syntax > "$DBUS_ENV_FILE"
fi
if [ -f "$DBUS_ENV_FILE" ]; then
    source "$DBUS_ENV_FILE"
    export DBUS_SESSION_BUS_ADDRESS
    export DBUS_SESSION_BUS_PID
fi
if ! pgrep -x "gnome-keyring-d" > /dev/null; then
    eval $(echo -n "termux" | gnome-keyring-daemon --unlock)
fi

export GODEBUG=netdns=go
export SSL_CERT_FILE=/data/data/com.termux/files/usr/etc/tls/cert.pem
unset LD_PRELOAD
unset LD_LIBRARY_PATH

# Run proot to map machine-id so godbus auth succeeds
exec /data/data/com.termux/files/usr/bin/proot \
  -b /data/data/com.termux/files/usr/etc/resolv.conf:/etc/resolv.conf \
  -b /data/data/com.termux/files/usr/etc/machine-id:/etc/machine-id \
  -b /data/data/com.termux/files/usr/etc/machine-id:/var/lib/dbus/machine-id \
  $G/ld-linux-aarch64.so.1 --library-path /data/data/com.termux/files/usr/lib:$G \
  /data/data/com.termux/files/usr/bin/agy.va39 "$@"
EOF

chmod +x "$PREFIX/bin/agy"
rm -rf "$TMP_DIR"

echo "=> Installation completed successfully!"
echo "=> Persistent login is supported. To start the CLI, just type:"
echo "agy"
