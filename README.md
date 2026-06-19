# Antigravity CLI for Termux (Persistent Login Fix)

This repository contains a simple, one-command installer for the Antigravity CLI on Android/Termux that **supports persistent login**.

The official Linux ARM64 binary relies on the `go-keyring` library, which requires a D-Bus secret service to securely store the OAuth token. However, `go-keyring` fails to authenticate to D-Bus on Termux natively because it attempts to read `/etc/machine-id` (a Linux file that doesn't exist on Android). Because of this, it silently falls back to stub storage, requiring users to log in every single time they start `agy`.

This script installs the CLI and creates a `proot` wrapper that binds a synthetic `/etc/machine-id` file so that D-Bus authentication successfully completes, and `gnome-keyring` is used properly!

## Installation

Simply run the following command in Termux:

```bash
curl -fsSL https://raw.githubusercontent.com/lolbaj/termux-antigravity-installer/main/install.sh | bash
```

## Credits

A huge thank you to the open source community who paved the way for this script:
* **[@wallentx](https://github.com/wallentx)** - For creating `antigravity-cli-termux` and providing the automated GitHub Actions that distribute the pre-patched `.va39` binaries.
* **[@Brajesh2022](https://github.com/Brajesh2022)** - For the manual python patch script and wrapper gist.
* **[@hjotha](https://github.com/hjotha)** - For the original binary patching strategy and discovering the `TCMalloc` 39-bit virtual address space limit.

*This fix extends their wrapper by dynamically spawning `dbus-daemon` and `gnome-keyring-daemon`, and utilizing `proot` to emulate `/etc/machine-id`.*
