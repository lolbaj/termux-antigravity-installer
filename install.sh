#!/data/data/com.termux/files/usr/bin/bash

set -Eeuo pipefail

# --- Logging Functions ---
log_info() {
    printf "\e[1;34m[INFO]\e[0m %s\n" "$*"
}

log_success() {
    printf "\e[1;32m[SUCCESS]\e[0m %s\n" "$*"
}

log_error() {
    printf "\e[1;31m[ERROR]\e[0m %s\n" "$*" >&2
}

# --- Error Handling ---
trap 'log_error "An error occurred on line $LINENO. Installation aborted."; exit 1' ERR

# --- Cleanup ---
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

# --- Dependency Check ---
check_dependencies() {
    local -a missing_deps=()
    local -a required=("curl" "tar" "uuidgen")

    for cmd in "${required[@]}"; do
        if ! command -v "$cmd" &>/dev/null; then
            missing_deps+=("$cmd")
        fi
    done

    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        log_info "Missing base dependencies, installing them..."
        pkg install -y curl tar uuid-utils || {
            log_error "Failed to install base dependencies"
            exit 1
        }
    fi
}

log_info "Starting Antigravity CLI installation for Termux..."

log_info "Installing required Termux repositories (glibc-repo, x11-repo)..."
pkg install -y glibc-repo x11-repo

check_dependencies

log_info "Installing core dependencies (glibc-runner, proot, dbus, gnome-keyring)..."
pkg install -y glibc-runner proot dbus gnome-keyring

log_info "Configuring D-Bus machine-id for authentication..."
if [[ ! -f "$PREFIX/etc/machine-id" ]]; then
    uuidgen | tr -d '-' > "$PREFIX/etc/machine-id"
    log_info "Generated new machine-id."
else
    log_info "machine-id already exists."
fi

log_info "Downloading Antigravity Standalone from wallentx/antigravity-cli-termux..."
curl -sL https://github.com/wallentx/antigravity-cli-termux/releases/latest/download/antigravity-termux-standalone.tar.gz | tar -xz -C "$TMP_DIR"

log_info "Installing Antigravity binary to $PREFIX/bin/agy.va39..."
install -m 0755 "$TMP_DIR/agy.va39" "$PREFIX/bin/agy.va39"

log_info "Generating persistent-login wrapper at $PREFIX/bin/agy..."
cat << 'EOF' > "$PREFIX/bin/agy"
#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

G="/data/data/com.termux/files/usr/glibc/lib"
DBUS_ENV_FILE="$HOME/.cache/agy-dbus-env"

# Start D-Bus if it's not already running
if ! pgrep -x "dbus-daemon" > /dev/null; then
    dbus-launch --sh-syntax > "$DBUS_ENV_FILE"
fi

# Export D-Bus environment
if [[ -f "$DBUS_ENV_FILE" ]]; then
    # shellcheck disable=SC1090
    source "$DBUS_ENV_FILE"
    export DBUS_SESSION_BUS_ADDRESS
    export DBUS_SESSION_BUS_PID
fi

# Start Gnome Keyring Daemon and unlock it silently
if ! pgrep -x "gnome-keyring-d" > /dev/null; then
    eval "$(echo -n "termux" | gnome-keyring-daemon --unlock)"
fi

export GODEBUG=netdns=go
export SSL_CERT_FILE="/data/data/com.termux/files/usr/etc/tls/cert.pem"
unset LD_PRELOAD
unset LD_LIBRARY_PATH

# Launch the Linux binary using proot to emulate /etc/machine-id
exec /data/data/com.termux/files/usr/bin/proot \
  -b /data/data/com.termux/files/usr/etc/resolv.conf:/etc/resolv.conf \
  -b /data/data/com.termux/files/usr/etc/machine-id:/etc/machine-id \
  -b /data/data/com.termux/files/usr/etc/machine-id:/var/lib/dbus/machine-id \
  "$G/ld-linux-aarch64.so.1" --library-path "/data/data/com.termux/files/usr/lib:$G" \
  "/data/data/com.termux/files/usr/bin/agy.va39" "$@"
EOF

chmod +x "$PREFIX/bin/agy"

log_success "Installation completed successfully!"
log_success "You can now run 'agy' from anywhere."
