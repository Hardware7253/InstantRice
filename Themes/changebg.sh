#!/bin/bash

## Read new wallpaper path
cd ~/Themes/Wallpapers
read -e -p "Enter wallpaper file name: " bgname
sed -i "s|.*theme\.wallpaper.*|theme.wallpaper = \"~/Themes/Wallpapers/$bgname\"|" ~/.config/awesome/themes/mine/theme.lua

## Generate new pywal colours
wal -n -i ~/Themes/Wallpapers/$bgname
xrdb -merge -I$HOME ~/.Xresources

