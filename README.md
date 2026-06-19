<div align="center">
  <h1>🚀 Termux Antigravity CLI Installer</h1>
  <p><strong>A one-command installation script for Antigravity CLI on Android/Termux, complete with persistent login support!</strong></p>
</div>

<hr>

## ⚠️ The Problem with Native Termux

The official Linux ARM64 binary for the Antigravity CLI relies heavily on the `go-keyring` library, which requires a D-Bus Secret Service to securely store the OAuth token. However, `go-keyring` routinely fails to authenticate to D-Bus on Termux natively. Why? Because it attempts to read `/etc/machine-id` (a Linux file that simply doesn't exist on Android). 

As a result, it silently falls back to stub storage, **forcing users to sign in every single time they start `agy`**.

## ✨ The Solution

This script automatically installs the CLI and creates a powerful wrapper around it. The wrapper automatically manages the lifecycle of `dbus-daemon` and `gnome-keyring-daemon`, and utilizes **`proot`** to bind a synthetic `/etc/machine-id` file so that D-Bus authentication successfully completes. 

Now, `gnome-keyring` works perfectly, and your sessions stay persistent!

---

## 📦 One-Step Installation

Simply run the following command inside Termux:

```bash
curl -fsSL https://raw.githubusercontent.com/lolbaj/termux-antigravity-installer/main/install.sh | bash
```

> **Note:** The script will automatically download the patched `agy.va39` binary, install necessary repositories (`glibc-repo`, `x11-repo`), and set up the background environment. 

### ▶️ Usage
Once installed, simply start the CLI from anywhere:
```bash
agy
```

---

## 🏆 Credits & Acknowledgements

A massive thank you to the open source community who paved the way for this script:

* **[@wallentx](https://github.com/wallentx)** — For creating `antigravity-cli-termux` and providing the automated GitHub Actions that distribute the pre-patched `.va39` binaries.
* **[@Brajesh2022](https://github.com/Brajesh2022)** — For the manual python patch script and the original execution wrapper gist.
* **[@hjotha](https://github.com/hjotha)** — For discovering the original binary patching strategy to bypass the `TCMalloc` 39-bit virtual address space limit.

*This tool extends their foundation by utilizing `proot` to emulate `/etc/machine-id` specifically for background authentication.*
