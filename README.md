# termux-antigravity-installer

A simple, one-step installer for the Antigravity CLI on Termux.

This script solves the annoying "persistent login" bug on Termux. The official Linux ARM64 binary uses `go-keyring`, which expects a D-Bus Secret Service and `/etc/machine-id` to exist. Since Android doesn't have `/etc/machine-id`, D-Bus authentication fails silently, the token is dropped, and you end up having to sign in every single time you open the CLI.

This installer sets up the dependencies, pulls the patched binary, and drops a custom `proot` wrapper that binds a synthetic `/etc/machine-id` for D-Bus to read. 

## Install

Run this in your Termux:

```bash
curl -fsSL https://raw.githubusercontent.com/lolbaj/termux-antigravity-installer/main/install.sh | bash
```

Once it's done, just run `agy` to start. Your login will actually stick this time.

## Credits

This borrows heavily from the Termux community's previous work:
* **[@wallentx](https://github.com/wallentx)** - Automating the binary patching via GitHub Actions.
* **[@Brajesh2022](https://github.com/Brajesh2022)** - The original manual python patch script and basic execution wrapper gist.
* **[@hjotha](https://github.com/hjotha)** - Discovering the original `TCMalloc` 39-bit virtual address space limit and how to patch it.

This wrapper just builds on top of their work by using `proot` to emulate `/etc/machine-id` so the background DBus authentication succeeds.
