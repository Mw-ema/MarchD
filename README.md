# arch-setup — Post-Install Arch Linux Configuration

Automated, idempotent setup for a fresh Arch Linux install with **awesomewm** (saimoomedits rice), **Material You SDDM theme**, and dotfiles from [saimoomedits/dotfiles](https://github.com/saimoomedits/dotfiles).

## Quick Start

### Option 1: One-liner (recommended)
```bash
curl -fsSL https://raw.githubusercontent.com/Mw-ema/MarchD/main/arch-setup/bootstrap.sh | bash
```

### Option 2: Clone and run
```bash
git clone https://github.com/Mw-ema/MarchD
cd MarchD/arch-setup
./bootstrap.sh
```

## What It Does

| Component | Description |
|-----------|-------------|
| **Base System** | Packages, user, sudo, fish shell, locale, timezone, services |
| **AUR** | Installs `paru` + your AUR packages |
| **awesomewm** | Window manager + saimoomedits rice (theme, bar, control center, lockscreen) |
| **SDDM** | Material You inspired custom theme |
| **Dotfiles** | Clones saimoomedits/dotfiles, deploys via GNU Stow |

## Requirements

- Fresh Arch Linux install (base + linux + linux-firmware + base-devel + networkmanager)
- User with `sudo` access
- Internet connection

## Configuration

Edit `ansible/group_vars/all.yml` before running:

```yaml
arch_user: "muema"                    # Your username
arch_shell: "fish"                    # fish, zsh, or bash
arch_dotfiles_repo: "https://github.com/saimoomedits/dotfiles"
arch_dotfiles_branch: "main"
arch_display_manager: "sddm"          # sddm, ly, gdm, or auto-login
arch_sddm_theme: "material-you"       # Custom Material You theme
arch_packages_official: [...]         # Your pacman packages
arch_packages_aur: [...]              # Your AUR packages
arch_dotfiles_stow_dirs:              # Dirs in dotfiles to stow
  - awesome
  - alacritty
  - fish
  - gtk-3.0
  - mpDris2
  - zathura
  - scripts
  - fonts
```

## Dotfiles Structure (saimoomedits)

The dotfiles repo has this structure:

```
dotfiles/
├── .config/
│   ├── awesome/          # Complete awesomewm rice
│   │   ├── rc.lua
│   │   ├── theme/        # Dynamic theme with dark/light schemes
│   │   ├── layout/       # Bar, control center, lockscreen
│   │   ├── helpers/      # Utility functions
│   │   ├── images/       # Wallpapers, icons, layouts
│   │   └── ...
│   ├── alacritty/        # Terminal config
│   ├── fish/             # Fish shell config
│   ├── gtk-3.0/          # GTK theme
│   ├── mpDris2/          # MPD MPRIS integration
│   └── zathura/          # Document viewer
├── extras/
│   ├── scripts/          # ~/.local/bin scripts
│   └── fonts/            # ~/.local/share/fonts
└── .gitmodules           # Submodules (if any)
```

## Features from saimoomedits Rice

- **Dynamic theming** — Dark/light color schemes (grey, blue, pink, green)
- **Vertical bar** — Left-side bar with taglist, battery, clock, control center toggle
- **Control Center** — Music, sliders (brightness/volume), services, session control
- **Lockscreen** — Beautiful lockscreen with password prompt, clock, profile
- **Tag/Task previews** — Using bling library
- **Material Icons** — Round and Outlined icon fonts
- **Custom wallpapers** — Per-theme wallpapers

## Running Specific Tags

```bash
# Run only base system setup
ansible-playbook playbook.yml --ask-become-pass --tags base

# Run only AUR packages
ansible-playbook playbook.yml --ask-become-pass --tags aur

# Run only awesomewm config
ansible-playbook playbook.yml --ask-become-pass --tags awesomewm

# Run only dotfiles deployment
ansible-playbook playbook.yml --ask-become-pass --tags dotfiles

# Run only SDDM theme
ansible-playbook playbook.yml --ask-become-pass --tags display-manager

# Dry run (check what would change)
ansible-playbook playbook.yml --ask-become-pass --check --diff
```

## Re-running / Updating

The playbook is **idempotent** — safe to re-run anytime:

```bash
# Pull latest dotfiles and re-apply
cd ~/.local/share/arch-setup
git pull
cd ansible
ansible-playbook playbook.yml --ask-become-pass
```

## GPU Drivers

Edit `arch_gpu_driver` in `group_vars/all.yml`:

```yaml
arch_gpu_driver: "amd"   # amd, intel, or nvidia
```

Packages for each are included in `arch_packages_official`.

## Troubleshooting

### SDDM doesn't start
```bash
systemctl status sddm
journalctl -u sddm -f
```

### awesomewm config errors
```bash
awesome -k  # Test config syntax
```

### Dotfiles not linking
```bash
cd ~/.local/share/arch-setup
stow -v -d .dotfiles -t ~ awesome alacritty fish gtk-3.0 mpDris2 zathura
stow -v -d .dotfiles/extras -t ~/.local/bin scripts
stow -v -d .dotfiles/extras -t ~/.local/share/fonts fonts
fc-cache -fv
```

### Permission denied on bootstrap
```bash
chmod +x bootstrap.sh
./bootstrap.sh
```

### MPD not starting (music widget)
```bash
systemctl --user enable --now mpd
mpc update
```

## Customization

### Add/Remove Packages
Edit `arch_packages_official` and `arch_packages_aur` in `group_vars/all.yml`.

### Change Display Manager
```yaml
arch_display_manager: "ly"        # Lightweight TUI DM
# or
arch_display_manager: "auto-login"  # No DM, boot straight to awesomewm
```

### Change SDDM Theme
```yaml
arch_sddm_theme: "breeze"         # Default breeze
arch_sddm_theme: "catppuccin"     # Requires sddm-theme-catppuccin-git from AUR
arch_sddm_theme: "material-you"   # Custom Material You theme (default)
```

### Change Color Scheme (awesomewm)
Edit `~/.config/awesome/theme/ui_vars.lua` after deployment:
```lua
color_scheme = "dark"  -- or "light"
-- Accent colors: "grey", "blue" (dark), "pink", "green" (light)
```

## License

MIT — Use freely for your own Arch setup.