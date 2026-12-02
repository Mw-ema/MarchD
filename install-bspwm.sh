#!/usr/bin/env bash
# arch-setup — bspwm edition with janleigh dotfiles (pure Bash, no Ansible)
# Run: chmod +x install-bspwm.sh && ./install-bspwm.sh

set -euo pipefail

# =============================================================================
# CONFIGURATION — EDIT THESE
# =============================================================================
ARCH_USER="${ARCH_USER:-muema}"
ARCH_FULLNAME="${ARCH_FULLNAME:-Muema}"
ARCH_SHELL="${ARCH_SHELL:-fish}"
ARCH_TIMEZONE="${ARCH_TIMEZONE:-UTC}"
ARCH_LOCALE="${ARCH_LOCALE:-en_US.UTF-8}"
ARCH_KEYBOARD="${ARCH_KEYBOARD:-us}"
ARCH_DOTFILES_REPO="${ARCH_DOTFILES_REPO:-https://github.com/janleigh/dotfiles}"
ARCH_DOTFILES_BRANCH="${ARCH_DOTFILES_BRANCH:-main}"
ARCH_GPU_DRIVER="${ARCH_GPU_DRIVER:-amd}"  # amd, intel, nvidia

# Colors
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'
log_info()  { echo -e "${BLUE}[INFO]${NC} $*"; }
log_ok()    { echo -e "${GREEN}[OK]${NC}  $*"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }

# =============================================================================
# PRE-CHECKS
# =============================================================================
[[ $EUID -eq 0 ]] && { log_error "Don't run as root! Run as regular user with sudo."; exit 1; }
sudo -v || { log_error "Sudo required"; exit 1; }

# =============================================================================
# PACMAN CONFIG
# =============================================================================
log_info "Configuring pacman..."
sudo sed -i 's/^#Color/Color/' /etc/pacman.conf
sudo sed -i 's/^#ParallelDownloads = 5/ParallelDownloads = 5/' /etc/pacman.conf
sudo sed -i 's/^#VerbosePkgLists/VerbosePkgLists/' /etc/pacman.conf
sudo sed -i '/^\[multilib\]/,/Include/s/^#//' /etc/pacman.conf
sudo pacman -Sy

# =============================================================================
# OFFICIAL PACKAGES (bspwm stack)
# =============================================================================
log_info "Installing official packages..."

OFFICIAL_PKGS=(
  # Window Manager & X11
  bspwm sxhkd polybar rofi picom dunst
  xorg-server xorg-xinit xorg-xrandr xorg-xsetroot xorg-xprop xorg-xwininfo xorg-xdpyinfo
  xorg-xinput xorg-xset xorg-xrdb xorg-xmodmap xorg-xgamma xorg-xhost xorg-xauth
  xorg-setxkbmap xorg-xbacklight

  # Terminal & Shell
  alacritty fish starship zoxide fzf bat eza fd ripgrep lazygit btop htop

  # Editor & Development
  neovim git github-cli docker docker-compose

  # Graphics & Media
  firefox mpv imv grim slurp wf-recorder pavucontrol
  pipewire pipewire-pulse pipewire-alsa wireplumber
  libva libva-mesa-driver mesa mesa-vdpau

  # Fonts
  noto-fonts noto-fonts-emoji noto-fonts-cjk
  ttf-jetbrains-mono-nerd ttf-firacode-nerd adobe-source-code-pro-fonts
  ttf-roboto ttf-material-icons ttf-material-design-icons

  # Utilities
  stow unzip p7zip rsync openssh networkmanager network-manager-applet
  bluez bluez-utils blueman udiskie thunar thunar-volman gvfs gvfs-mtp
  file-roller gnome-keyring libsecret xdg-utils xdg-user-dirs
  brightnessctl playerctl pamixer wtype ydotool
  mpd mpc ncmpcpp

  # Printing
  cups cups-pdf system-config-printer

  # Document viewer
  zathura zathura-pdf-mupdf zathura-djvu zathura-ps zathura-cb

  # Wallpaper & screenshots
  feh maim slop xclip xdo
)

# GPU driver
case "$ARCH_GPU_DRIVER" in
  amd)  OFFICIAL_PKGS+=(vulkan-radeon) ;;
  intel) OFFICIAL_PKGS+=(vulkan-intel intel-media-driver libva-intel-driver) ;;
  nvidia) OFFICIAL_PKGS+=(nvidia nvidia-utils nvidia-settings libva-nvidia-driver) ;;
esac

sudo pacman -S --needed --noconfirm "${OFFICIAL_PKGS[@]}"
log_ok "Official packages installed"

# =============================================================================
# AUR HELPER (paru)
# =============================================================================
if ! command -v paru &>/dev/null; then
  log_info "Installing paru..."
  sudo pacman -S --needed --noconfirm base-devel git
  TMP_DIR=$(mktemp -d -t paru-build-XXXXXX)
  git clone https://aur.archlinux.org/paru-bin.git "$TMP_DIR"
  (cd "$TMP_DIR" && makepkg -si --noconfirm)
  rm -rf "$TMP_DIR"
  log_ok "paru installed"
else
  log_ok "paru already installed"
fi

# =============================================================================
# AUR PACKAGES (bspwm stack)
# =============================================================================
log_info "Installing AUR packages..."
AUR_PKGS=(
  visual-studio-code-bin vesktop-bin spotify-launcher obsidian 1password
  protonvpn-gtk-app nerd-fonts-jetbrains-mono nerd-fonts-fira-code
  ttf-material-icons-git catppuccin-gtk-theme-mocha catppuccin-cursors-mocha
  bibata-cursor-theme downgrade timeshift-autosnap grub-btrfs inotify-tools
  wl-clipboard-history mpdris2 python-mpd2
  polybar-spotify-git polybar-pulseaudio-git
  betterlockscreen rofi-greenclip
  volantes-cursors-git
  eww-git
  jgmenu
)
paru -S --needed --noconfirm "${AUR_PKGS[@]}"
paru -Sc --noconfirm
log_ok "AUR packages installed"

# =============================================================================
# SYSTEM CONFIG
# =============================================================================
log_info "Configuring system..."

# Locale
sudo sed -i "s/^#$ARCH_LOCALE/$ARCH_LOCALE/" /etc/locale.gen
sudo locale-gen
echo "LANG=$ARCH_LOCALE" | sudo tee /etc/locale.conf
echo "LC_COLLATE=C" | sudo tee -a /etc/locale.conf

# Timezone
sudo ln -sf "/usr/share/zoneinfo/$ARCH_TIMEZONE" /etc/localtime

# Keyboard
echo "KEYMAP=$ARCH_KEYBOARD" | sudo tee /etc/vconsole.conf
echo "FONT=ter-132n" | sudo tee -a /etc/vconsole.conf

# Hostname
read -rp "Enter hostname [arch]: " HOSTNAME
HOSTNAME="${HOSTNAME:-arch}"
echo "$HOSTNAME" | sudo tee /etc/hostname
sudo sed -i "/^127\\.0\\.1\\.1/d" /etc/hosts
echo "127.0.1.1\t$HOSTNAME.localdomain\t$HOSTNAME" | sudo tee -a /etc/hosts

# User
if ! id "$ARCH_USER" &>/dev/null; then
  log_info "Creating user $ARCH_USER..."
  sudo useradd -m -G wheel,video,audio,storage,network,lp,scanner,power,docker -s "/usr/bin/$ARCH_SHELL" -c "$ARCH_FULLNAME" "$ARCH_USER"
  log_info "Set password for $ARCH_USER:"
  sudo passwd "$ARCH_USER"
else
  log_info "User $ARCH_USER exists, updating groups..."
  sudo usermod -aG wheel,video,audio,storage,network,lp,scanner,power,docker "$ARCH_USER"
  sudo chsh -s "/usr/bin/$ARCH_SHELL" "$ARCH_USER"
fi

# Sudo
echo "%wheel ALL=(ALL:ALL) ALL" | sudo tee /etc/sudoers.d/99-wheel
sudo visudo -cf /etc/sudoers.d/99-wheel

# Add fish to shells if needed
[[ "$ARCH_SHELL" == "fish" ]] && ! grep -q "^/usr/bin/fish$" /etc/shells && echo "/usr/bin/fish" | sudo tee -a /etc/shells

log_ok "System configured"

# =============================================================================
# SERVICES
# =============================================================================
log_info "Enabling services..."
SYSTEM_SERVICES=(NetworkManager bluetooth docker cups systemd-timesyncd fstrim.timer)
USER_SERVICES=(pipewire pipewire-pulse wireplumber mpd)

for svc in "${SYSTEM_SERVICES[@]}"; do
  sudo systemctl enable --now "$svc" 2>/dev/null || log_warn "Failed to enable $svc"
done

for svc in "${USER_SERVICES[@]}"; do
  systemctl --user enable --now "$svc" 2>/dev/null || log_warn "Failed to enable user $svc"
done

log_ok "Services enabled"

# =============================================================================
# USER DIRECTORIES
# =============================================================================
mkdir -p ~/.local/bin ~/.local/share/fonts ~/.config/systemd/user ~/Projects ~/Downloads ~/Pictures/Screenshots ~/.ssh
chmod 700 ~/.ssh
xdg-user-dirs-update

# =============================================================================
# DOTFILES — janleigh/bspwm (uses cfg/ directory structure)
# =============================================================================
log_info "Deploying dotfiles from $ARCH_DOTFILES_REPO..."

DOTFILES_DIR="$HOME/.dotfiles"
if [[ -d "$DOTFILES_DIR/.git" ]]; then
  log_info "Updating existing dotfiles..."
  git -C "$DOTFILES_DIR" pull --ff-only
else
  git clone --branch "$ARCH_DOTFILES_BRANCH" "$ARCH_DOTFILES_REPO" "$DOTFILES_DIR"
fi

# janleigh dotfiles uses cfg/ directory with stow-compatible structure
# Create symlinks manually since structure is cfg/bspwm, cfg/sxhkd, etc.
mkdir -p ~/.config

# Link configs from cfg/
CONFIG_DIRS=(
  "bspwm"
  "sxhkd"
  "picom"
  "rofi"
  "dunst"
  "eww"
  "cava"
  "mpDris2"
  "starship"
  "jgmenu"
  "alacritty"
)

for dir in "${CONFIG_DIRS[@]}"; do
  if [[ -d "$DOTFILES_DIR/cfg/$dir" ]]; then
    rm -rf ~/.config/$dir
    ln -sf "$DOTFILES_DIR/cfg/$dir" ~/.config/$dir
    log_ok "Linked $dir"
  else
    log_warn "$dir not found in dotfiles/cfg/, skipping"
  fi
done

# Link bin scripts
if [[ -d "$DOTFILES_DIR/bin" ]]; then
  mkdir -p ~/.local/bin
  for script in "$DOTFILES_DIR/bin"/*; do
    [[ -f "$script" ]] && ln -sf "$script" ~/.local/bin/
  done
  log_ok "Linked bin scripts"
fi

# Link assets (wallpapers, etc.)
if [[ -d "$DOTFILES_DIR/cfg/bspwm/assets" ]]; then
  mkdir -p ~/.config/bspwm
  ln -sf "$DOTFILES_DIR/cfg/bspwm/assets" ~/.config/bspwm/assets
  log_ok "Linked bspwm assets"
fi

# Install eww widgets (requires cargo build)
if [[ -d "$DOTFILES_DIR/cfg/eww" ]]; then
  log_info "Building eww widgets..."
  cd "$DOTFILES_DIR/cfg/eww"
  if command -v cargo &>/dev/null; then
    cargo build --release 2>/dev/null || log_warn "eww build failed, using binary from AUR"
  else
    log_warn "cargo not installed, using eww from AUR"
  fi
  cd - >/dev/null
fi

fc-cache -fv
chmod +x ~/.local/bin/* 2>/dev/null || true
log_ok "Dotfiles deployed from janleigh"

# =============================================================================
# BSPWM DESKTOP ENTRY
# =============================================================================
sudo tee /usr/share/xsessions/bspwm.desktop > /dev/null << 'DESKTOPEOF'
[Desktop Entry]
Name=bspwm
Comment=Binary space partitioning window manager
Exec=bspwm
Type=Application
DesktopNames=bspwm
DESKTOPEOF

# =============================================================================
# SDDM (Material You theme)
# =============================================================================
log_info "Setting up SDDM with Material You theme..."
sudo pacman -S --needed --noconfirm sddm qt6-declarative qt6-svg

sudo mkdir -p /usr/share/sddm/themes/material-you

sudo tee /usr/share/sddm/themes/material-you/Main.qml > /dev/null << 'QMLEOF'
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: root
    width: Screen.width; height: Screen.height

    property color surfaceColor: "#101012"
    property color surfaceContainerColor: "#1e1e21"
    property color primaryColor: "#8ab4f8"
    property color primaryContainerColor: "#4a5861"
    property color onPrimaryColor: "#101012"
    property color onSurfaceColor: "#ccd0d9"
    property color onSurfaceVariantColor: "#ccd0d9"
    property color outlineColor: "#4a5861"
    property color errorColor: "#F2B8B5"
    property string fontFamily: "Roboto"
    property string iconFontFamily: "Material Icons Round"

    Rectangle { id: bg; anchors.fill: parent; color: surfaceColor
        Image { anchors.fill: parent; source: "images/wallpaper.svg"; fillMode: Image.PreserveAspectCrop; opacity: 0.15 }
        Rectangle { anchors.fill: parent; gradient: Gradient {
            GradientStop { position: 0.0; color: "#0f0f11" }
            GradientStop { position: 1.0; color: "#0a0a0b" }
        } }
    }

    Column { id: loginContainer; anchors.centerIn: parent; spacing: 32; width: Math.min(root.width * 0.9, 420)
        Column { id: clockSection; spacing: 8; anchors.horizontalCenter: parent.horizontalCenter
            Text { id: timeText; text: Qt.formatTime(new Date(), "HH:mm"); font.family: root.fontFamily; font.pixelSize: 96; font.weight: Font.Light; color: root.onSurfaceColor; horizontalAlignment: Text.AlignHCenter }
            Text { id: dateText; text: Qt.formatDate(new Date(), "EEEE, MMMM d"); font.family: root.fontFamily; font.pixelSize: 20; font.weight: Font.Normal; color: root.onSurfaceVariantColor; horizontalAlignment: Text.AlignHCenter }
        }

        Column { id: userSection; spacing: 16; width: parent.width
            Item { id: userCard; width: parent.width; height: 88
                Rectangle { id: userCardBg; anchors.fill: parent; radius: 24; color: root.surfaceContainerColor; border.color: root.outlineColor; border.width: 1
                    property bool hovered: false
                    color: hovered ? root.primaryContainerColor : root.surfaceContainerColor
                    border.color: hovered ? root.primaryColor : root.outlineColor
                    Behavior on color { ColorAnimation { duration: 200 } }
                    Behavior on border.color { ColorAnimation { duration: 200 } }
                }
                Row { anchors.centerIn: parent; spacing: 16
                    Rectangle { id: avatar; width: 56; height: 56; radius: 28; border.color: root.primaryColor; border.width: 2; color: root.surfaceColor
                        Image { id: avatarImage; anchors.fill: parent; source: "images/avatar.svg"; fillMode: Image.PreserveAspectCrop; clip: true }
                        Text { anchors.centerIn: parent; text: userModel.length > 0 ? userModel[0].name[0].toUpperCase() : "U"; font.family: root.fontFamily; font.pixelSize: 24; font.weight: Font.Medium; color: root.primaryColor; visible: !avatarImage.source || avatarImage.status === Image.Error }
                    }
                    Column { anchors.verticalCenter: parent.verticalCenter; spacing: 2
                        Text { id: userName; text: userModel.length > 0 ? userModel[0].name : "User"; font.family: root.fontFamily; font.pixelSize: 18; font.weight: Font.Medium; color: root.onSurfaceColor }
                        Text { id: userDesc; text: userModel.length > 0 ? userModel[0].comment : "Login"; font.family: root.fontFamily; font.pixelSize: 13; color: root.onSurfaceVariantColor }
                    }
                }
                MouseArea { anchors.fill: parent; onEntered: userCardBg.hovered = true; onExited: userCardBg.hovered = false; onClicked: { if (userModel.length === 1) { loginForm.visible = true; userCard.visible = false; passwordField.focus = true } } }
            }

            Column { id: loginForm; visible: false; spacing: 20; width: parent.width
                Row { Button { id: backButton; text: ""; font.family: root.iconFontFamily; font.pixelSize: 24; contentItem: Text { text: parent.text; font.family: root.iconFontFamily; font.pixelSize: 24; color: root.onSurfaceVariantColor; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }; background: Rectangle { radius: 20; color: "transparent"; implicitWidth: 48; implicitHeight: 48 }; hoveredBackground: Rectangle { radius: 20; color: root.surfaceContainerColor }; onClicked: { loginForm.visible = false; userCard.visible = true; passwordField.text = "" } } Item { Layout.fillWidth: true } }
                Text { id: promptText; text: "Enter password for " + (userModel.length > 0 ? userModel[0].name : "user"); font.family: root.fontFamily; font.pixelSize: 15; color: root.onSurfaceVariantColor; wrapMode: Text.WordWrap }
                TextField { id: passwordField; width: parent.width; placeholderText: "Password"; echoMode: TextField.Password; font.family: root.fontFamily; font.pixelSize: 16; color: root.onSurfaceColor; background: Rectangle { radius: 16; color: root.surfaceColor; border.color: passwordField.focus ? root.primaryColor : root.outlineColor; border.width: passwordField.focus ? 2 : 1; implicitHeight: 56 }; cursorDelegate: Rectangle { color: root.primaryColor; width: 2; height: 24 }; onAccepted: login() }
                Text { id: errorText; text: loginError; font.family: root.fontFamily; font.pixelSize: 13; color: root.errorColor; visible: loginError !== ""; wrapMode: Text.WordWrap }
                Button { id: loginButton; width: parent.width; text: "Sign In"; font.family: root.fontFamily; font.pixelSize: 16; font.weight: Font.Medium; contentItem: Text { text: parent.text; font.family: root.fontFamily; font.pixelSize: 16; font.weight: Font.Medium; color: root.onPrimaryColor; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }; background: Rectangle { radius: 28; color: passwordField.text.length > 0 ? root.primaryColor : root.primaryContainerColor; implicitHeight: 56 }; enabled: passwordField.text.length > 0; onClicked: login() }
            }
        }

        Row { id: bottomBar; spacing: 16; anchors.horizontalCenter: parent.horizontalCenter
            Button { id: sessionButton; text: ""; font.family: root.iconFontFamily; font.pixelSize: 24; ToolTip.visible: true; ToolTip.text: "Session"; contentItem: Text { text: parent.text; font.family: root.iconFontFamily; font.pixelSize: 24; color: root.onSurfaceVariantColor }; background: Rectangle { radius: 24; color: "transparent"; implicitWidth: 48; implicitHeight: 48 }; hoveredBackground: Rectangle { radius: 24; color: root.surfaceContainerColor }; onClicked: sessionModel.selectNext() }
            Button { id: a11yButton; text: ""; font.family: root.iconFontFamily; font.pixelSize: 24; ToolTip.visible: true; ToolTip.text: "Accessibility"; contentItem: Text { text: parent.text; font.family: root.iconFontFamily; font.pixelSize: 24; color: root.onSurfaceVariantColor }; background: Rectangle { radius: 24; color: "transparent"; implicitWidth: 48; implicitHeight: 48 }; hoveredBackground: Rectangle { radius: 24; color: root.surfaceContainerColor } }
            Button { id: powerButton; text: ""; font.family: root.iconFontFamily; font.pixelSize: 24; ToolTip.visible: true; ToolTip.text: "Power"; contentItem: Text { text: parent.text; font.family: root.iconFontFamily; font.pixelSize: 24; color: root.errorColor }; background: Rectangle { radius: 24; color: "transparent"; implicitWidth: 48; implicitHeight: 48 }; hoveredBackground: Rectangle { radius: 24; color: root.errorColor + "20" }; onClicked: Qt.quit() }
        }
    }

    Timer { running: true; repeat: true; interval: 1000; onTriggered: timeText.text = Qt.formatTime(new Date(), "HH:mm") }
    function login() { if (userModel.length > 0) loginForm.Login(passwordField.text) }
}
QMLEOF

sudo tee /usr/share/sddm/themes/material-you/theme.conf > /dev/null << 'CONFEOF'
[Theme]
Description=Material You SDDM Theme
Author=Muema
Version=1.0
MainQml=Main.qml
ConfigFile=theme.conf
AvatarsDir=/var/lib/sddm/faces
Font=Roboto
FontSize=14
CursorTheme=volantes-cursors
CursorSize=24
Numlock=on
Background=images/wallpaper.svg
Type=Image
SessionCommand=/usr/share/sddm/scripts/Xsession
KeyboardLayout=us
InputMethod=fcitx5
CONFEOF

sudo tee /usr/share/sddm/themes/material-you/images/wallpaper.svg > /dev/null << 'SVGEOF'
<?xml version="1.0" encoding="UTF-8"?>
<svg width="1920" height="1080" viewBox="0 0 1920 1080" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <radialGradient id="g1" cx="20%" cy="30%" r="60%"><stop offset="0%" stop-color="#8ab4f8" stop-opacity="0.15"/><stop offset="100%" stop-color="#8ab4f8" stop-opacity="0"/></radialGradient>
    <radialGradient id="g2" cx="80%" cy="70%" r="50%"><stop offset="0%" stop-color="#6acc85" stop-opacity="0.12"/><stop offset="100%" stop-color="#6acc85" stop-opacity="0"/></radialGradient>
    <radialGradient id="g3" cx="50%" cy="50%" r="80%"><stop offset="0%" stop-color="#F2B8B5" stop-opacity="0.08"/><stop offset="100%" stop-color="#F2B8B5" stop-opacity="0"/></radialGradient>
    <linearGradient id="vig" x1="0%" y1="0%" x2="0%" y2="100%"><stop offset="0%" stop-color="#101012" stop-opacity="0.3"/><stop offset="50%" stop-color="#101012" stop-opacity="0"/><stop offset="100%" stop-color="#101012" stop-opacity="0.4"/></linearGradient>
  </defs>
  <rect width="1920" height="1080" fill="#101012"/>
  <ellipse cx="384" cy="324" rx="800" ry="600" fill="url(#g1)"/>
  <ellipse cx="1536" cy="756" rx="700" ry="500" fill="url(#g2)"/>
  <ellipse cx="960" cy="540" rx="1000" ry="800" fill="url(#g3)"/>
  <g opacity="0.03">
    <rect x="120" y="180" width="200" height="200" rx="40" fill="#8ab4f8"/>
    <rect x="1600" y="700" width="160" height="160" rx="32" fill="#6acc85" transform="rotate(15 1680 780)"/>
    <rect x="400" y="800" width="140" height="140" rx="28" fill="#F2B8B5" transform="rotate(-10 470 870)"/>
    <circle cx="1400" cy="200" r="100" fill="#8ab4f8"/>
    <ellipse cx="200" cy="900" rx="120" ry="80" fill="#6acc85"/>
  </g>
  <filter id="noise"><feTurbulence type="fractalNoise" baseFrequency="0.9" numOctaves="4"/><feColorMatrix type="saturate" values="0"/><feComponentTransfer><feFuncA type="table" tableValues="0 0.02"/></feComponentTransfer></filter>
  <rect width="1920" height="1080" fill="#ffffff" filter="url(#noise)" opacity="0.015"/>
  <rect width="1920" height="1080" fill="url(#vig)"/>
  <linearGradient id="accent" x1="0%" y1="0%" x2="100%" y2="0%"><stop offset="0%" stop-color="#8ab4f8"/><stop offset="50%" stop-color="#6acc85"/><stop offset="100%" stop-color="#F2B8B5"/></linearGradient>
  <rect x="0" y="1076" width="1920" height="4" fill="url(#accent)" opacity="0.3"/>
</svg>
SVGEOF

sudo tee /usr/share/sddm/themes/material-you/images/avatar.svg > /dev/null << 'AVATEOF'
<?xml version="1.0" encoding="UTF-8"?>
<svg width="112" height="112" viewBox="0 0 112 112" xmlns="http://www.w3.org/2000/svg">
  <defs><linearGradient id="abg" x1="0%" y1="0%" x2="100%" y2="100%"><stop offset="0%" stop-color="#8ab4f8"/><stop offset="100%" stop-color="#6acc85"/></linearGradient></defs>
  <circle cx="56" cy="56" r="56" fill="url(#abg)"/>
  <text x="56" y="72" font-family="Roboto, sans-serif" font-size="48" font-weight="500" fill="white" text-anchor="middle" dominant-baseline="middle">M</text>
</svg>
AVATEOF

sudo tee /usr/share/sddm/scripts/Xsetup > /dev/null << 'XSETUPEOF'
#!/bin/sh
export XCURSOR_THEME=volantes-cursors
export XCURSOR_SIZE=24
xrandr --dpi 96 2>/dev/null || true
xset -dpms 2>/dev/null || true
xset s off 2>/dev/null || true
xsetroot -solid "#101012" 2>/dev/null || true
XSETUPEOF
sudo chmod +x /usr/share/sddm/scripts/Xsetup

sudo mkdir -p /etc/sddm.conf.d
sudo tee /etc/sddm.conf.d/10-general.conf > /dev/null << 'SDDMCONF'
[General]
InputMethod=fcitx5
Numlock=on
SessionDir=/usr/share/wayland-sessions:/usr/share/xsessions
GreeterEnvironment=QT_WAYLAND_DISABLE_WINDOWDECORATION=1,QT_QPA_PLATFORM=wayland

[Theme]
Current=material-you

[Users]
DefaultPath=/usr/local/bin:/usr/bin:/bin
HideUsers=
HideShells=/sbin/nologin,/bin/false
MinimumUid=1000

[Wayland]
EnableHiDPI=true

[X11]
ServerCommand=/usr/bin/X
MinimumVT=1
SDDMCONF

sudo systemctl enable sddm
log_ok "SDDM configured with Material You theme"

# =============================================================================
# FINAL
# =============================================================================
log_ok "Installation complete!"
echo
echo "Next steps:"
echo "  1. Reboot: sudo reboot"
echo "  2. SDDM will start with Material You theme"
echo "  3. Select 'bspwm' session at login"
echo "  4. Log in and enjoy bspwm with eww bar!"
echo
echo "Keybindings (super = Windows key):"
echo "  super + Return      → Terminal (alacritty in tabbed)"
echo "  super + d           → App launcher (custom appmnu)"
echo "  super + space       → rofi drun"
echo "  super + q           → Close window"
echo "  super + shift + q   → Kill window"
echo "  super + 1-5         → Switch desktop"
echo "  super + h/j/k/l     → Move window"
echo "  super + shift + h/j/k/l → Resize window"
echo "  super + c           → Toggle floating"
echo "  super + f           → Toggle fullscreen"
echo "  super + shift + b   → Toggle bar"
echo "  super + shift + d/c → Control center"
echo "  super + shift + n   → Notification center"
echo "  super + shift + i   → Info center"
echo "  super + Escape      → Exit screen"
echo "  Print               → Screenshot (selection)"
echo "  super + Print       → Screenshot (full)"
echo
echo "Config files from janleigh dotfiles:"
echo "  ~/.config/bspwm/, ~/.config/sxhkd/, ~/.config/eww/"
echo "  ~/.config/picom/, ~/.config/rofi/, ~/.config/dunst/"
echo "  ~/.config/jgmenu/, ~/.config/cava/, ~/.config/mpDris2/"