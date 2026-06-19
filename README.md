```text
    __                                                     
   / /____  _________ ___  __  ___  __                     
  / __/ _ \/ ___/ __ `__ \/ / / / |/_/                     
 / /_/  __/ /  / / / / / / /_/ />  <                       
 \__/\___/_/  /_/ /_/ /_/\__,_/_/|_|                       
    ___          __  _                     _ __       
   /   |  ____  / /_(_)____ __________ __ (_) /___  __
  / /| | / __ \/ __/ / __ `/ ___/ __ `/ |/ / / __ \/ /
 / ___ |/ / / / /_/ / /_/ / /  / /_/ />  </ / /_/ / / 
/_/  |_/_/ /_/\__/_/\__, /_/   \__,_/_/|_/_/\____/_/  
                   /____/                            
```

> **A straightforward, one-step installer to get Antigravity CLI running natively on Android/Termux without losing your mind over login loops.**

---

### The `machine-id` Bug

If you've tried running the Linux ARM64 binary of Antigravity CLI on Termux, you probably noticed that it drops your login token every time you exit. 

This happens because the CLI uses `go-keyring` under the hood. To securely talk to the D-Bus Secret Service, `go-keyring` looks for `/etc/machine-id`. Since Android doesn't have that file, D-Bus silently fails, falls back to a temporary memory stub, and forgets who you are the second you close it.

### The Fix

This script automates the installation and wraps the binary using `proot`. It dynamically binds a fake `/etc/machine-id` just for the CLI to read. D-Bus authenticates, Gnome Keyring spins up, and your login actually persists.

---

### Installation

Drop this into your Termux terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/lolbaj/termux-antigravity-installer/main/install.sh | bash
```

Once installed, just run:
```bash
agy
```

---

### Shoutouts

This fix stands on the shoulders of these folks:
* **[@wallentx](https://github.com/wallentx)** — Building the GitHub Actions that distribute the pre-patched `.va39` binaries so we don't have to compile them on our phones.
* **[@Brajesh2022](https://github.com/Brajesh2022)** — Writing the original python patcher and the early execution wrapper gist.
* **[@hjotha](https://github.com/hjotha)** — Doing the hard reverse-engineering to find the `TCMalloc` 39-bit virtual address limit.

This repo just extends their foundation to finally solve the background D-Bus authentication.
