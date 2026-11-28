#!/bin/bash
# ~/.config/themes/setup.sh
THEMES=(gruvbox catppuccin nord tokyonight rosepine onedark solarized kanagawa everforest)

for t in "${THEMES[@]}"; do
  mkdir -p ~/.config/themes/$t/{kitty,hypr,gtk3,gtk4}
done

# Symlink vers gruvbox par défaut
ln -sfn ~/.config/themes/gruvbox ~/.config/themes/current

# Kitty : inclure le theme
grep -q "include theme.conf" ~/.config/kitty/kitty.conf 2>/dev/null ||
  echo "include ~/.config/themes/current/kitty/theme.conf" >>~/.config/kitty/kitty.conf

echo "Setup thèmes OK"
