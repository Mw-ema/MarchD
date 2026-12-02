# arch-setup — Post-Install Arch Linux Configuration

Automated setup for a fresh Arch Linux install with **bspwm** (janleigh rice), **Material You SDDM theme**, and dotfiles from [janleigh/dotfiles](https://github.com/janleigh/dotfiles).

## Quick Start

### Option 1: Pure Bash Script (Recommended — No Ansible Required)

```bash
# Fresh install on VM or bare metal:
git clone https://github.com/Mw-ema/MarchD
cd MarchD/arch-setup
chmod +x install-bspwm.sh
./install-bspwm.sh
```

### Option 2: Ansible Version (Legacy — awesomewm)

```bash
# Requires ansible-core
git clone https://github.com/Mw-ema/MarchD
cd MarchD/arch-setup
chmod +x bootstrap.sh
./bootstrap.sh
```

---

## What It Does (bspwm Edition)

| Component | Description |
|-----------|-------------|
| **Base System** | Packages, user, sudo, fish shell, locale, timezone, services |
| **AUR** | Installs `paru` + AUR packages |
| **bspwm** | Binary space partitioning WM + janleigh rice |
| **sxhkd** | Hotkey daemon with janleigh keybindings |
| **eww** | Rust-based bar (bar, control center, notification center, exit screen) |
| **polybar** | Alternative status bar (installed as backup) |
| **picom** | Compositor with blur/shadows |
| **rofi** | App launcher |
| **dunst** | Notifications |
| **jgmenu** | Right-click application menu |
| **cava** | Terminal audio visualizer |
| **mpDris2** | MPD MPRIS integration |
| **SDDM** | Material You inspired custom theme |
| **Dotfiles** | Clones janleigh/dotfiles, links configs |

---

## Requirements

- Fresh Arch Linux install (`base linux linux-firmware base-devel networkmanager`)
- User with `sudo` access
- Internet connection

---

## Configuration

Edit variables at the top of `install-bspwm.sh`:

```bash
ARCH_USER="muema"                    # Your username
ARCH_FULLNAME="Muema"                # Full name
ARCH_SHELL="fish"                    # fish, zsh, or bash
ARCH_TIMEZONE="UTC"                  # e.g., America/New_York
ARCH_LOCALE="en_US.UTF-8"            # System locale
ARCH_KEYBOARD="us"                   # Keyboard layout
ARCH_DOTFILES_REPO="https://github.com/janleigh/dotfiles"
ARCH_DOTFILES_BRANCH="main"
ARCH_GPU_DRIVER="amd"                # amd, intel, or nvidia
```

---

## Dotfiles Structure (janleigh)

```
dotfiles/
├── bin/                    # ~/.local/bin scripts
├── cfg/
│   ├── alacritty/          # Terminal
│   ├── bspwm/              # WM config + assets
│   │   ├── bspwmrc
│   │   ├── scripts/
│   │   └── assets/         # Wallpapers
│   ├── cava/               # Audio visualizer
│   ├── dunst/              # Notifications
│   ├── eww/                # Bar widgets (bar, control center, exit screen)
│   │   ├── src/yuck/       # Widget definitions
│   │   └── src/scss/       # Styling
│   ├── jgmenu/             # Right-click menu
│   ├── mpDris2/            # MPD MPRIS
│   ├── picom/              # Compositor
│   ├── rofi/               # App launcher
│   ├── starship/           # Prompt
│   └── sxhkd/              # Hotkeys
├── etc/                    # System configs
└── .gitmodules
```

---

## Features from janleigh Rice

- **eww bar** — Top bar with workspaces, clock, system modules
- **Control Center** — Quick settings (WiFi, Bluetooth, volume, brightness)
- **Notification Center** — Notification history
- **Exit Screen** — Logout, reboot, shutdown, lock
- **Custom keybindings** — Tabbed terminals, app menu, window management
- **Dynamic theming** — Consistent colors across all components
- **bspwm rules** — Auto-desktop assignment for apps

---

## Keybindings (super = Windows Key)

| Key | Action |
|-----|--------|
| `super + Return` | Terminal (alacritty in tabbed) |
| `super + d` | App menu |
| `super + space` | rofi drun |
| `super + q` | Close window |
| `super + shift + q` | Kill window |
| `super + 1-5` | Switch desktop |
| `super + h/j/k/l` | Focus window |
| `super + shift + h/j/k/l` | Resize window |
| `super + c` | Toggle floating |
| `super + f` | Toggle fullscreen |
| `super + shift + b` | Toggle bar |
| `super + shift + d/c` | Control center |
| `super + shift + n` | Notification center |
| `super + shift + i` | Info center |
| `super + Escape` | Exit screen |
| `Print` | Screenshot (selection) |
| `super + Print` | Screenshot (full) |

---

## GPU Drivers

Edit `ARCH_GPU_DRIVER` in the script:

```bash
ARCH_GPU_DRIVER="amd"    # amd, intel, or nvidia
```

---

## Troubleshooting

### SDDM doesn't start
```bash
systemctl status sddm
journalctl -u sddm -f
```

### bspwm doesn't start
```bash
# Check logs
journalctl -u sddm -f
# Test config
bspc config
```

### eww not building
```bash
# Install rust and rebuild
paru -S rustup
rustup default stable
cd ~/.dotfiles/cfg/eww && cargo build --release
```

### Dotfiles not linking
```bash
cd ~/.dotfiles
git pull
# Re-link manually
ln -sf ~/.dotfiles/cfg/bspwm ~/.config/bspwm
ln -sf ~/.dotfiles/cfg/sxhkd ~/.config/sxhkd
# ... etc
fc-cache -fv
```

### Permission denied
```bash
chmod +x install-bspwm.sh
./install-bspwm.sh
```

### MPD not starting
```bash
systemctl --user enable --now mpd
mpc update
```

---

## Re-running / Updating

The script is **idempotent-ish** — safe to re-run to update packages/dotfiles:

```bash
cd ~/MarchD/arch-setup
git pull
./install-bspwm.sh
```

For dotfiles only:
```bash
cd ~/.dotfiles && git pull
# Re-link configs
for d in bspwm sxhkd picom rofi dunst eww cava mpDris2 starship jgmenu alacritty; do
  rm -rf ~/.config/$d && ln -sf ~/.dotfiles/cfg/$d ~/.config/$d
done
fc-cache -fv
```

---

## Legacy: Ansible + awesomewm

The original Ansible-based setup with saimoomedits awesomewm rice is still available:

```bash
cd MarchD/arch-setup
./bootstrap.sh
```

Uses:
- `ansible/playbook.yml` — Main playbook
- `ansible/group_vars/all.yml` — Configuration
- `ansible/roles/*` — Modular roles

---

## License

MIT — Use freely for your own Arch setup.