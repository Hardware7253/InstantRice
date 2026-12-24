#!/bin/bash
set -euo pipefail

# Always run relative to the script's directory
initpath="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$initpath"

clear
read -n 1 -s -r -p "This script will overwrite configs you already have if you don't have a fresh system (press any key to continue)"
clear

# Required pacman installs
sudo pacman -S --needed git base-devel \
xorg-server libx11 xorg-xrdb ttf-jetbrains-mono awesome picom  \
rofi xbindkeys sddm kitty brightnessctl lxappearance xorg-xinput \
pulseaudio pulseaudio-jack pulseaudio-alsa pavucontrol pamixer \
pcmanfm udiskie xdg-utils ntfs-3g gvfs-mtp zip unzip xarchiver arandr \
fastfetch htop flameshot gvim mpv polkit-gnome tauon-music-box code

sudo systemctl enable sddm
xdg-mime default pcmanfm.desktop inode/directory
git config --global core.editor "vim"
clear

# Install yay if not already installed
if ! pacman -Q yay &>/dev/null; then
    mkdir -p "$HOME/.cache"

    if [[ ! -d "$HOME/.cache/yay/.git" ]]; then
        git clone https://aur.archlinux.org/yay.git "$HOME/.cache/yay"
    fi

    (
        cd "$HOME/.cache/yay"
        makepkg -si --needed
    )
fi

# Install AUR packages
yay -S --needed \
    helium-browser-bin \
    wpgtk \
    localsend-bin \
    python-pywal16 \
	code-marketplace \
	code-features

clear

# Install SDDM theme
temp_dir=$(mktemp -d)
trap 'rm -rf "$temp_dir"' EXIT

curl -L https://github.com/catppuccin/sddm/releases/download/v1.1.2/catppuccin-mocha-green-sddm.zip \
    -o "$temp_dir/theme.zip"

unzip "$temp_dir/theme.zip" -d "$temp_dir"

sudo mkdir -p /usr/share/sddm/themes
sudo rm -rf /usr/share/sddm/themes/catppuccin-mocha-green
sudo mv "$temp_dir/catppuccin-mocha-green" /usr/share/sddm/themes/

sudo mkdir -p /etc/sddm.conf.d
echo "[Theme]
Current=catppuccin-mocha-green" | sudo tee /etc/sddm.conf.d/theme.conf > /dev/null
clear

# Copy dotfiles and configs
cp -a config/.xbindkeysrc "$HOME/"
cp -a config/.vimrc "$HOME/"
cp -a config/.inputrc "$HOME/"

# Vim
rm -rf "$HOME/.vim"
cp -a config/.vim "$HOME/"

# Create config directory
mkdir -p "$HOME/.config"

# Picom
cp -a config/picom.conf "$HOME/.config/"

# Kitty
cp -a config/kitty "$HOME/.config/"

# Wal
mkdir -p "$HOME/.config/wal/templates"
cp -a config/wal/templates/* "$HOME/.config/wal/templates/"

# Rofi and Awesome
cp -a config/rofi "$HOME/.config/"
cp -a config/awesome "$HOME/.config/"

# Code
mkdir -p "$HOME/.config/Code/User"
cp config/code/* "$HOME/.config/Code/User/"

# Disable mouse accel
sudo mkdir -p /etc/X11/xorg.conf.d
sudo cp -a config/40-libinput.conf /etc/X11/xorg.conf.d/

# Make pictures directory
mkdir -p "$HOME/Pictures/Screenshots"
mkdir -p "$HOME/Pictures/Wallpapers"
cp -a Themes/Wallpapers "$HOME/Pictures/"

# Setup stuff
bind -f "$HOME/.inputrc"
wpg -l
wpg-install.sh -i -g
clear

# Prevent pcman preferences desktop entry from showing in rofi
FILE="/usr/share/applications/pcmanfm-desktop-pref.desktop"
if [[ -f "$FILE" ]] && ! grep -qix 'NoDisplay=true' "$FILE"; then
    sudo sed -i '/^\[Desktop Entry\]/a NoDisplay=true' "$FILE"
fi

echo "Install complete"
echo "Colours and BG can be set with wpgtk, a onedark colour theme is available in this repo's Themes dir"
echo "GTK theme can be set in lxappearance"
echo "The command wpg-install.sh -i -g may need to be run again after the first time wpgtk is opened to generate it's templates"
echo "Adjust monitor layout with arandr"
echo "In vim use :PlugInstall to install the onedark theme"
echo "Audio settings can be adjusted in pavucontrol"
echo
read -n 1 -s -r -p "Press any key to continue"
clear
