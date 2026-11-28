# HANDOFF — Rice Hyprland + Quickshell (mvn)

Document pour reprendre le projet dans une nouvelle conversation.
**Source de vérité = les fichiers réels de ce dépôt**, pas ce document ni les extraits du chat :
beaucoup de patchs donnés dans l'ancienne conversation n'ont jamais été appliqués tels quels.

## 1. Environnement

- Arch Linux, Hyprland 0.56 (config en **Lua**, modules dans `~/.config/hypr/modules/`), Quickshell 0.3.0
- Shell : **fish** (jamais zsh) · Terminal : kitty
- Écrans : `eDP-1` (portable), `HDMI-A-2` (externe)
- Matériel modeste (i5-6200U, Intel HD 520) : éviter polling, timers inutiles, blur/effets lourds.
  VFR désactivé par l'utilisateur (causait des problèmes).
- Clavier AZERTY (workspaces sur ampersand, eacute, quotedbl, apostrophe, parenleft, minus, egrave, underscore, ccedilla, agrave)
- Dossiers : wallpapers `~/Images/Wallpapers`, captures `~/Images/Screenshots`
- Paquets utilisés : quickshell, hyprland, kitty, cliphist, wl-clipboard, playerctl, cava, awww, pipewire, wireplumber,
  networkmanager, bluez, bluez-utils, brightnessctl, btop, bat, hyprshot, satty, mpvpaper, ffmpeg

## 2. Fonds d'écran

- **Images : `awww`** (anciennement swww). Daemon `awww-daemon` lancé dans `autostart.lua`.
  Commande : `awww img <fichier> --transition-type fade|center --transition-duration 0.4 --transition-fps 60`
- **Vidéos animées : `mpvpaper`**. Commande : `mpvpaper -o "no-audio loop" <moniteur> <fichier>`
  (ex. `mpvpaper -o "no-audio loop" eDP-1 ~/Videos/x.mp4`)
- Un fond animé est une couche au-dessus d'awww : il faut `pkill -x mpvpaper` pour revoir une image.
- Fondu pour un fond animé : extraire la 1re image (`ffmpeg`), faire le fondu awww, puis lancer mpvpaper.
- Par thème : `~/.config/themes/<id>/meta.json` → `{ "wallpaperPath", "wallpaperLocked" }` (+ `wallpaperKind` si la version vidéo est appliquée).
- Le verrou de fond par thème empêche de changer le fond tant qu'il est actif (overlay "verrouillé" dans le sélecteur).

## 3. Règles de collaboration (voulues par l'utilisateur)

1. **Ne jamais inventer une API.** Vérifier dans la doc Quickshell 0.3.0 (`quickshell.org/docs/v0.3.0/`) et le wiki Hyprland 0.56 avant d'utiliser une classe, propriété, signal ou syntaxe. En cas de doute : le dire, ou demander.
2. **Fichiers complets**, pas des extraits. Les patchs partiels ont causé énormément de dérive.
3. **Demander les vrais fichiers** (ou le dépôt) plutôt que deviner leur contenu.
4. Améliorer l'existant plutôt que recréer avec une autre architecture (sauf demande explicite).
5. Réponses courtes, pas de blabla : l'utilisateur est limité en messages.
6. Fish, pas zsh. Français informel.
7. Priorité : compatibilité réelle > stabilité > qualité du code > performance > esthétique.

## 4. Direction artistique

- Pill façon **Dynamic Island** (morph de taille, animations ease-out avec overshoot) + style **Android / end-4** pour le Control Center.
- Références : vidéo saneAspect « The Prettiest Quickshell Setup You've Ever Seen », dépôt `enhaoswen/Tide-island`
  (⚠ Tide Island utilise un backend **C++/Qt compilé** : on s'en inspire pour le design, on ne peut pas le porter en QML pur), end-4.
- Identité propre, pas de copie. Pas d'outline sur la pill, ombre marquée, hover lisible, popups 3 s max.
- Le dock a été **supprimé** (décision de l'utilisateur).

## 5. Architecture (`~/.config/quickshell/`)

```
shell.qml                 ShellRoot : Variants par écran → fenêtre "reserve" (zone exclusive),
                          fenêtre overlay "pill" (namespace "pill"), alt-tab, lockscreen ; GlobalShortcuts ;
                          toggleSurface(mon, surface) ; pill masquée en fullscreen
Singletons/               qmldir, Theme (9 thèmes), Motion, Flags (JsonAdapter), Notifs, Battery, Cava, Cliphist,
                          Walls, Gaming, ThemeManager, WifiStatus, BluetoothStatus, FontManager, Brightness,
                          CrtShader, GlassMode   (certains ajoutés tardivement : vérifier qu'ils existent dans le dépôt)
bar/                      Pill.qml (orchestrateur : pillMode, targetSize, morph), PillSurface.qml (base des surfaces),
                          Workspaces.qml, Osd.qml
bar/surfaces/             ControlCenter, controlcenter/{CCHeader,CCSlider,CCSliderBox,CCToggle,CCSwitch,CCNotifRow,CCBattery},
                          WallpaperPicker, ThemeSwitcher, Launcher, ClipboardSurface, CalendarSurface,
                          WifiManager, BluetoothManager, AudioManager, TimerStopwatch, FontPicker, PowerMenu
alttab/AltTab.qml         lockscreen/Lockscreen.qml
```

`~/.config/hypr/` : `hyprland.lua` (require des modules + chargement de `themes/current/hypr/colors.lua`),
modules `monitors, binds, animations, decoration, autostart, env, layouts, rules, apps, qs` (+ `lid` proposé).

### Thèmes (système global par symlink)

```
~/.config/themes/<id>/{kitty,hypr,gtk-3.0,gtk-4.0,cava,btop,fish,nvim}/ + meta.json
~/.config/themes/current -> <id actif>
```
`ThemeManager.apply(t)` : mkdir → écriture des fichiers générés → symlink `current` → copie vers les vrais emplacements →
reload (kitty `SIGUSR1`, `hyprctl reload`, cava `USR2`, gsettings…). Thèmes : gruvbox, catppuccin, nord, tokyonight,
rosepine, onedark, solarized, kanagawa, everforest. Kitty inclut `~/.config/themes/current/kitty/theme.conf`.

### Binds Hyprland → Quickshell

```lua
local function qs(a) return hl.dsp.exec_cmd("hyprctl eval 'hl.dispatch(hl.dsp.global(\"quickshell:" .. a .. "\"))'") end
```
Super+D launcher · N control center · W wallpaper · L lock · G gaming · Shift+G clipboard · X thème · T timer ·
O overview · Q power · Super+Shift+flèches `hyprctl dispatch swapwindow <l|r|u|d>`.
⚠ `hyprctl eval` répond « ok » **même si aucun GlobalShortcut de ce nom n'existe** : le nom doit correspondre exactement.

## 6. APIs vérifiées (doc 0.3.0 / wiki)

- **PAM** : `PamContext { config; configDirectory; user }`, signaux `pamMessage()`, `completed(result)`, `error(error)`,
  méthodes `start()`, `respond(str)`, `abort()`, `PamResult.Success`. ❌ PAS `authenticate()`, `onAuthenticationComplete`, `onConversationMessage`.
- `GlobalShortcut` vient de `Quickshell.Hyprland` (import obligatoire).
- `Process`, `StdioCollector`, `FileView` : `Quickshell.Io`. `Quickshell.execDetached([...])`, `Quickshell.env("HOME")`.
- **MPRIS** : `position`, `length`, `positionSupported`, `canSeek` existent ; `position` n'est **pas réactif** →
  émettre `positionChanged()` depuis un Timer pendant l'affichage.
- **Hyprland Lua** : `hl.bind`, `hl.dsp.*`, `hl.exec_cmd`, `hl.on("hyprland.start", fn)`, `hl.monitor({output, mode, position, scale, disabled})`,
  `hl.get_monitors()`, `hl.on("monitor.added"|"monitor.removed", fn)`, `hl.bind("switch:on:Lid Switch", fn, {locked=true})`,
  `hl.workspace_rule({workspace, monitor, default})`, `hl.layer_rule({match={namespace=...}, blur=true, ignore_alpha=...})`,
  changement à chaud : `hyprctl eval 'hl.config({ decoration = { screen_shader = "..." } })'`.
- Événement IPC `configreloaded` (via `Hyprland.onRawEvent`) : un `hyprctl reload` **réapplique toute la config** (ex. shader CRT).
- Le module `Quickshell.Networking` existe en 0.3.0 (non utilisé : on passe par `nmcli`).

## 7. Non vérifié / à tester

`Battery.hasTime` / `Battery.timeStr` (estimation de charge) · `bluetoothctl --timeout N scan on` · désactivation de `eDP-1`
avec règle explicite sur 0.56 (crashs de clients signalés par d'autres) · `ClippingRectangle` (`Quickshell.Widgets`) ·
propriétés Pipewire `isSink/isSource/isStream`, `defaultSink` · module `Quickshell.Bluetooth` · fondu mpvpaper via ffmpeg ·
liquid glass (layer rule + translucidité) · nom `eDP-1` et chemin du shader CRT (fichier `~/.config/themes/crt-path`).

## 8. Erreurs déjà rencontrées (ne pas les refaire)

1. API PAM inventée (voir §6). 2. `GlobalShortcut is not a type` : import `Quickshell.Hyprland` manquant.
3. `Process is not a type` : `import Quickshell.Io` manquant (plusieurs fichiers).
4. QML : propriété assignée deux fois dans le même objet = erreur de chargement ; `anchors` interdits dans `Row/Column` ;
   deux instances d'une même surface ; `Qt.later` n'existe pas ; plusieurs `Region` sur une ligne.
5. Dans `Pill.qml`, assigner `surface = ...` **casse le binding** avec `shell.qml` → passer par `requestSurface`.
6. **Les singletons sont paresseux** : sans référence, `ThemeManager` (timer de démarrage), `FontManager`, `CrtShader`… ne s'exécutent jamais.
7. `Flags.activeTheme` sans alias à la racine du singleton → le thème retombait sur gruvbox au démarrage.
8. `hyprctl reload` (thème, fin du mode gaming, sauvegarde d'un fichier) remet le shader CRT.
9. Liste de surfaces tronquée dans `Pill.qml` → launcher / presse-papiers / timer = boîte vide : **Pill doit instancier toutes les surfaces**.
10. Un `wsBase` défini dans le mauvais objet → `NaN` → aucun workspace actif dans l'OSD.
11. Donner des patchs au lieu de fichiers complets → dérive entre ce que Claude croit et ce que l'utilisateur a.

## 9. État au moment du transfert (selon les retours de l'utilisateur)

- Fonctionne (retours positifs) : pill / hover, control center, wifi/bluetooth menus, notifs popups, lockscreen PAM, binds corrigés.
- **Non appliqué** : nouvelle palette `Theme.qml` (couleurs plus vives), version « fonds animés par thème » de `ThemeManager`
  (l'utilisateur a gardé l'ancienne). **Non testé** : HDMI / capot, liquid glass, minuteur corrigé, CRT auto-détecté.
- Le shader CRT : se réactive à chaque reload ; contre-mesure = `CrtShader.qml` (réimpose l'état après `configreloaded`).

## 10. À faire

- Calendrier : to-do, notes, reminders par notification (sur l'horloge, comme avant)
- Workspace Overview (surface + Super+O) · fenêtre de paramètres (taille de police, vitesse des transitions, langue, azerty/qwerty…)
- Fond d'écran assignable à un thème non actif · thème : palette plus vive (noirs plus noirs, blancs plus blancs)
- Écrans : HDMI-A-2 principal capot fermé (workspaces 1-5) / extension capot ouvert (6-10)
- Verrouillage à l'inactivité via `hypridle` · alt-tab fiable (ne doit jamais bloquer la session)
- Vérifier les modules natifs `Quickshell.Networking` / `Quickshell.Bluetooth` pour remplacer `nmcli` / `bluetoothctl`

## 11. Pour démarrer la nouvelle conversation

1. Donner à Claude ce dépôt (arborescence + fichiers clés) **avant toute génération**.
2. Lui demander de lire d'abord `shell.qml`, `bar/Pill.qml`, `Singletons/qmldir`, `hypr/hyprland.lua` et `binds.lua`.
3. Travailler une fonctionnalité à la fois, fichiers complets, avec vérification de la doc pour toute API nouvelle.
