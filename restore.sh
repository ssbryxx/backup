#!/usr/bin/env bash
# Restaure la config du dépôt vers ~/.config (l'existant est sauvegardé en .bak-<date>)
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
CFG="$HOME/.config"
mkdir -p "$CFG"

for n in quickshell hypr kitty themes; do
  [ -d "$HERE/config/$n" ] || continue
  if [ -e "$CFG/$n" ]; then mv "$CFG/$n" "$CFG/$n.bak-$STAMP"; fi
  cp -a "$HERE/config/$n" "$CFG/$n"
  echo "restauré : $n"
done

if [ -f "$HERE/config/fish/config.fish" ]; then
  mkdir -p "$CFG/fish"
  if [ -f "$CFG/fish/config.fish" ]; then cp -a "$CFG/fish/config.fish" "$CFG/fish/config.fish.bak-$STAMP"; fi
  cp -a "$HERE/config/fish/config.fish" "$CFG/fish/config.fish"
  echo "restauré : fish/config.fish"
fi

# lien "current" vers le dernier thème utilisé
if [ -f "$CFG/themes/.current-theme" ]; then
  T="$(cat "$CFG/themes/.current-theme")"
  if [ -d "$CFG/themes/$T" ]; then ln -sfn "$CFG/themes/$T" "$CFG/themes/current"; echo "thème actif : $T"; fi
fi
echo "Terminé. Paquets : sudo pacman -S --needed - < packages-official.txt   (AUR : packages-aur.txt)"
