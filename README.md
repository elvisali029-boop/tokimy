<div align="center">

<img src="tokimy.svg" width="120" alt="Tokimy icon: a clock with a mountain passing in front of it">

# Tokimy

**Desktop clocks and widgets for Hyprland, with a depth effect:**
the subject of your wallpaper passes in front of the time.

[Français](README.fr.md) · [Quick start](#quick-start) · [Widgets](#widgets) · [Themes](#themes-and-gallery) · [Contributing](#contributing)

![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-blue)
![Hyprland](https://img.shields.io/badge/Hyprland-supported-58e1ff)
![Quickshell 0.3+](https://img.shields.io/badge/Quickshell-0.3%2B-8a7cff)
![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen)

![Tokimy widgets in the Caelestia HUD style on an animated night city wallpaper: weather, to-do, lyrics, music, clock, calendar, system and GitHub](captures/hud-city.webp)

**▶ With sound:** Atheon's Caelestia desktop, playing *Remember When* by Wallows, with live lyrics, the bongocat and the mascot. Tokimy rebuilds it in one click ([how](#widgets-you-already-have)).

https://github.com/user-attachments/assets/a1d90cfd-1adc-41dc-a143-2d338a4672a3

</div>

Tokimy is a small, friendly widget layer for your desktop. Pick a clock, drop a few widgets, and let your wallpaper's subject stand in front of them, like on a phone lock screen. Everything is set up with the mouse, colors follow your shell's theme or your wallpaper, and the interface is in English (French is one click away in *Settings*).

## Features

- **21 clocks**: classic, stacked, analog, ring, in words, Japanese (vertical kanji), flip cards, flickering neon, seven-segment LCD, LED board, binary, terminal, Bauhaus dial, outline, serif editorial, day progress, Roman numerals, rings, side by side, and two inspired by the iOS 26 lock screen: *Liquid glass* (thick glass digits that bend and blur the wallpaper at their edges, with light reflections) and *Tall* (stretched digits for the depth effect)
- **7 widgets**: weather, system, music, audio visualizer, calendar, GitHub contributions, upcoming anime
- **Glass cards** in the spirit of macOS widgets: hourly weather, now playing with lyrics, month calendar, countdown and label. The wallpaper is truly blurred behind each card, in four materials: *clear*, *frosted*, *dark* or *tinted* with the wallpaper's colors. They also come in compact versions: weather, music and a countdown pill. Four gallery themes use them: **Liquide** (with the liquid glass clock), **Verre**, **Givre** and **Verre sombre**
- **Your own widgets**: text, image or animated GIF, the output of a command, a conky config, or any QML file
- **Depth effect**: a local AI cutout puts your wallpaper's subject in front of the widgets you choose
- **Mouse editor**: position, size, font, color, opacity, shadow, depth, with undo
- **Drafts**: nothing touches your desktop until you click *Apply*; keep as many layouts as you like
- **Colors from your shell's theme** (Caelestia, pywal, wallust) by default, or from your wallpaper, adjusted to stay readable over whatever is behind each widget
- **Wallpapers**: search the whole [Wallhaven](https://wallhaven.cc) catalog from the *Wallpapers* tab (anime, scenery, 4K and up, trending or random), download with a progress bar, then set any wallpaper from your folder in one click
- **Live wallpapers**: under *Wallpapers › Live*, browse **anime** loops from [Pixabay](https://pixabay.com) (city at night, lofi, rain, sakura, trains, cyberpunk, pixel art…, with a free Pixabay key you paste once) or **nature and space** videos under free licenses from [Wikimedia Commons](https://commons.wikimedia.org) (space, auroras, sea, storms, snow…), by theme or by search, in Full HD or 4K, and download them with a progress bar into `Videos/Wallpapers`. One click sets a video as your wallpaper (with [mpvpaper](https://github.com/GhostNaN/mpvpaper)): it loops without sound under the widgets, pauses when a fullscreen window covers it, and comes back at the next session
- **Theme gallery** previewed on *your* wallpaper, and one-file `.tokimy` themes to share
- **Plays well with what you have**: edit or hide the Quickshell widgets already on your desktop
- **App menu entry and in-app updates**: no terminal needed after installing

<p align="center">
  <img src="captures/horloge.jpg" width="49%" alt="A clock behind a mountain, with weather and system widgets">
  <img src="captures/hud-profondeur.jpg" width="49%" alt="The Caelestia HUD layout on an astronaut wallpaper, the astronaut in front of the clock">
</p>
<p align="center"><sub>Depth effect: the mountain and the astronaut pass in front of the time.</sub></p>

## Quick start

You need **Hyprland**, **[Quickshell](https://quickshell.org) 0.3+**, **Python 3** with **Pillow**, and the **Rubik** and **Material Symbols Rounded** fonts. The calendar widget also uses `python-icalendar` and `python-dateutil`. Live wallpapers use `mpvpaper` and `ffmpeg`. The visualizer uses `cava`.

```sh
git clone https://github.com/elvisali029-boop/tokimy.git
cd tokimy
./tokimy status      # shows what is missing
./tokimy installer   # adds Tokimy to your app menu and the `tokimy` command
./tokimy edit        # opens the editor
```

From now on, open **Tokimy** from your app launcher. Right-click it to show or hide the widgets.

- **Depth effect**: pick a cutout model in *Settings › Depth effect* and download it there, with a progress bar (a stopped download resumes where it left off). *All-round* (171 MB) suits most wallpapers, *Anime* is made for anime characters, *BiRefNet* gives finer edges, and lighter ones exist for small computers. Or run `./tokimy setup-depth [model]`. Everything runs on your computer.
- **Updates**: Tokimy checks GitHub every 6 hours, sends a notification, and installs in one click from *Settings › Tokimy*. It never overwrites files you edited by hand.
- **Autostart**: turn on *Start with the session* in *Settings* (or run `tokimy autostart on`). It adds Tokimy to the standard `~/.config/autostart` folder, which uwsm, GNOME and KDE sessions run; if you start Hyprland without uwsm, add `exec-once = tokimy start` to your Hyprland config instead. Bind `tokimy basculer` (toggle) to a key if you like.
- **Uninstall from the menu**: `./tokimy desinstaller`. Your settings and themes are kept.

> Command names are French words: `basculer` = toggle, `masquer` = hide, `retirer` = remove, `remettre` = restore, `origine` = reset.

## Widgets

![Time in words, an analog clock and a calendar made with a command](captures/style.jpg)

| Widget | What it shows | Where the data comes from |
|---|---|---|
| **Weather** | Now and the next 3 days | [Open-Meteo](https://open-meteo.com), [MET Norway](https://api.met.no) as a fallback. No API key |
| **System** | CPU, memory, disk, temperature | Your computer |
| **Music** | What's playing, with progress and, if you turn them on, lyrics that follow the song | Any MPRIS player. Lyrics from [LRCLIB](https://lrclib.net), no account; the title, artist, album and length are sent there. Or your own `Artist - Title.lrc` in `~/.local/share/tokimy/paroles` |
| **Visualizer** | The music rises from the bottom of the screen, in the colors of your wallpaper, in ten styles: see-through *Mountains*, *Aurora*, *Silk* threads, *Fireflies*, *Sunrise*, *Ridges*, and four simpler ones in very thin strokes: *Thread*, *Lines*, *Beads* and *Echo*. It sinks back when nothing plays | [cava](https://github.com/karlstav/cava), listening to the sound output, never the microphone. It only runs while a player is playing |
| **Calendar** | This week's events by day, with "in 25 min" for the next one | iCal links (Google Calendar's *secret address in iCal format*, Nextcloud, Proton, Outlook, `webcal://`), `.ics` files, or [khal](https://github.com/pimutils/khal) |
| **GitHub** | Your last 26 weeks of contributions in the widget's color, with total, streak and best streak | Your public profile page. No token |
| **Upcoming anime** | Next episodes with time left, in your time zone | [AniList](https://anilist.co) |

![The Lines visualizer at the bottom of the screen, then the nine other styles as thumbnails](captures/visualiseur.jpg)

*The visualizer: **Lines** at full size, then Mountains, Aurora, Fireflies, Sunrise, Ridges, Thread, Silk, Beads and Echo.*

The **glass cards** (*Glass cards* section in *Widgets*) use the same sources: Open-Meteo weather with the next five hours, the MPRIS player, and LRCLIB lyrics if you turn them on. The **countdown** takes a name and a date: without a year ("12/25"), it starts again every year. Pick each card's material in the editor; on an animated wallpaper, the glass isn't blurred but gets a stronger veil.

The calendar handles recurring events, skipped and moved occurrences, and time zones, and keeps the last state when you're offline.

### Your own widgets

In the editor, *Widgets* tab:

- **Text**: anything you like, on several lines.
- **Image, GIF**: a file on your computer (animated GIF and WebP work), or a transparent animated emote from [7TV](https://7tv.app): search it in the *Widgets* tab (leave the field empty for trending), one click downloads it to `~/.local/share/tokimy/gifs` and puts it on the desktop. Animated WebP needs `qt6-imageformats`.
- **Command**: shows what a command prints, refreshed every second to every hour (`uptime -p`, `cat ~/notes.txt`, `sensors`…). It is stopped after 30 seconds.
- **Conky**: your conky configs, redrawn by Tokimy (see below).
- **QML file**: for everything else. Put it in `~/.config/tokimy/widgets/` and it shows up in the editor.

```sh
mkdir -p ~/.config/tokimy/widgets
cp exemples/Compte-a-rebours.qml ~/.config/tokimy/widgets/
```

A QML widget is a regular visual item with its own size. If it declares `u` (scale), `teinte` (color) or `police` (font), Tokimy fills them in from the editor. With `property bool interactif: true` it receives clicks.

> A command, a conky config or a QML file runs with your permissions: only add what you understand.

### Conky

With [conky](https://github.com/brndnmtthws/conky) installed, add the **Conky** widget and pick a config from `~/.config/conky/`, `~/.conky/` or `~/.conkyrc`. Conky provides the data and Tokimy draws it, so it moves, scales, casts a shadow and gets the depth effect like any other widget. Your file is never changed.

Supported: text and variables, colors, fonts, bars, graphs, `alignr`, `alignc`, `goto`, `hr`, and the pre-1.10 syntax. Not supported yet: Lua/Cairo drawings, `image`, `offset`, `voffset`. Each line picks a readable color for what is behind it. Colors written in your file keep their hue and are only lightened or darkened when they would get lost in the wallpaper; pick *White*, *Black* or a custom color to keep them exactly as written.

### Widgets you already have

The *Existing* tab lists the Quickshell widgets already on your desktop (`~/.config/quickshell/`). For each one you can **edit** it (move, resize or hide blocks with the mouse), **remove** it (nothing is deleted, *restore* brings it back) or **reset** it. A full backup is kept in `~/.local/share/tokimy/sauvegardes/` before any change.

**Caelestia's desktop HUD** (depth clock, weather, to-do, lyrics, now playing, calendar, system, GitHub) is detected too. In *Existing*, *Hide while Tokimy is open* hides it through Caelestia's resource saving mode: its config is never changed, its cutout stops as well (no more two cutouts at once), and everything comes back when Tokimy closes.

**Rebuild it in Tokimy, in one click.** *Existing* → *Rebuild this desktop in Tokimy* recreates the HUD with Tokimy widgets of the same style (section *Caelestia HUD style* in *Widgets*): same spots to the pixel, same colors, same shadows, and the same data: `~/.config/desktop-todo.txt`, `~/.config/desktop-agenda.txt`, wttr.in, your `gh` login for GitHub, the lyrics, the mascots and the bongocat. Nothing in Caelestia is changed and the HUD is hidden meanwhile. It lands as a draft: move anything you like, then *Apply*. The same layout is in the gallery as **Caelestia HUD**.

![The editor on an animated wallpaper, with the Caelestia HUD style widgets and the 7TV search in the panel](captures/editeur-hud.jpg)

Widgets can now be **anchored** by a corner or an edge instead of their center, so they grow away from it like the HUD does: a to-do list gets longer downwards, the player grows upwards when lyrics show up.

Using another shell that draws desktop widgets? Let Tokimy hide them while it runs, so you don't get two layers on top of each other:

```sh
tokimy masquer config-name other-config   # names used with qs -c
tokimy masquer --aucun                    # stop hiding anything
```

## Editor

![The editor open on the right, with the clock selected](captures/editeur.jpg)

| Gesture | Effect |
|---|---|
| Drag | move (snaps to the center) |
| Scroll | resize |
| Arrows, Shift + arrows | nudge by 1 or 10 pixels |
| Delete | remove |
| Ctrl + P | preview without the editor |
| Ctrl + S | keep as a draft |
| Ctrl + Z | undo |
| Esc | close the editor |
| Ctrl + Q | quit Tokimy |

Everything you do in the editor is a **draft**. *Apply* puts it on your desktop. If you close without applying, Tokimy asks what to do. The *Drafts* tab keeps as many desktops as you want, with thumbnails, ready to edit, rename, copy or apply.

### Colors and wallpaper

By default, widgets use your **shell's color theme**: Caelestia's scheme, or pywal/wallust (`~/.cache/wal/colors.json`), and they follow it when it changes. Tokimy also picks up to five colors from your wallpaper. *Match the wallpaper* applies a style to the whole desktop (*Caelestia theme*, *Subtle*, *One color* or *Multicolor*), or pick a swatch for a single widget. When the wallpaper changes, the colors follow, each one lightened or darkened to stay readable.

The wallpaper is detected with Caelestia, awww/swww and hyprpaper. Otherwise, set it in *Settings*.

**Animated wallpapers** (GIF or WebP played by Caelestia or awww, or a video set from *Wallpapers › Live*) work too: widgets stay on top while it moves, and the editor plays it as well. The depth effect needs a still image, so it is off on an animated wallpaper.

## Themes and gallery

![The theme gallery](captures/galerie.jpg)

The *Themes* tab opens the **gallery**, where every theme is previewed on your own wallpaper. *Try* puts it in your draft; Ctrl + Z takes it back.

**Share yours**: *My themes* › save › **Share**. GitHub opens with the theme filled in, ready to propose to the gallery. See [galerie/](galerie/README.md). You can also swap files with `tokimy export my-theme.tokimy` and `tokimy import my-theme.tokimy`.

A theme only holds settings, never code. Your city, wallpaper, images, commands, conky configs, custom widgets, calendar links and GitHub name are never exported.

## Privacy

| | What leaves your computer |
|---|---|
| Weather | Nothing until you pick a city, then its name and coordinates (Open-Meteo, MET Norway) |
| Calendar | Your calendar link goes only to that calendar's server. It stays in `config.json`, is never shown in full and never goes into a theme |
| GitHub | Your username, to github.com |
| HUD-style weather | Your city's coordinates to wttr.in, or nothing but your IP address if no city is set (wttr.in then guesses where you are) |
| HUD-style GitHub | A fixed query through your `gh` login, or your public username if `gh` is not set up. Recent activity only lists public projects unless you turn on *Private projects* |
| 7TV GIFs | Your searches, to 7tv.io |
| Wallpapers | Your searches and filters, to wallhaven.cc, without an account. Only all-ages (SFW) wallpapers are shown. Downloads go to your wallpaper folder (Caelestia's, or `Pictures/Wallpapers`) |
| Live wallpapers | Anime: your searches and your Pixabay key, to pixabay.com only. The key stays in `~/.config/tokimy/pixabay.key`, readable only by you, and is never shown again. Nature: your searches, to commons.wikimedia.org, without an account. Each video's author and license are kept next to it (`Videos/Wallpapers/.credits.json`) |
| Upcoming anime | Your searches and followed titles, to AniList |
| Lyrics | Nothing until you turn them on, then the title, artist, album and length of what is playing, to LRCLIB. Nothing if you have your own `.lrc` file |
| Gallery and updates | Downloaded from GitHub. Sharing a theme sends its content, texts included |
| Depth effect, colors | Nothing: they are computed on your computer |

## Troubleshooting

- **Something is missing?** Run `./tokimy status`.
- **Two clocks on top of each other?** Your shell draws its own widgets: hide them with `tokimy masquer` (see above).
- **Want it lighter?** The depth effect is the heaviest part: only turn it on for the widgets that need it.
- **A widget stays empty?** Open *Settings* and check its source (city, calendar link, GitHub name).

Tested so far on CachyOS with Hyprland and Caelestia. Reports from other setups are very welcome.

## Ideas and roadmap

Help is welcome on any of these, so open an issue to talk about it first:

- more sticker sources besides 7TV
- deeper integration with the widgets you already have
- lighter resource use
- more clock styles (flip, binary…)
- more languages

## Contributing

Tokimy is a community project, and contributions of any size are welcome: a bug report, a theme, a translation, a widget.

- **Report a bug**: include your distro, your Hyprland and Quickshell versions, and the output of `./tokimy status`.
- **Share a theme**: use *Share* in the editor (see [galerie/](galerie/README.md)).
- **Code**: work on a branch and open a pull request to `main`.

Project layout:

- `shell/`: the Quickshell interface. `Tokimy.qml` holds the state, `Hote.qml` places a widget, with one file per clock or widget. `Installation.qml` handles updates and the depth model.
- `retouche/`: the module added to existing widgets to edit them.
- `scripts/`: wallpaper, cutout, weather, calendar, GitHub, anime, system, themes, gallery, updates.
- `galerie/`: the online themes. `index.json` is rebuilt by GitHub Actions on every addition.

**New built-in widget**: a QML file with `u`, `teinte` and `police`, one line in `catalogue` (`Tokimy.qml`), and its type in `TYPES` (`scripts/theme.py`). Every visible string goes through `Tokimy.tr("français", "English")`.

Please keep Tokimy respectful of people's machines: nothing changes the desktop without *Apply*, nothing is deleted without a backup, and nothing leaves the computer without being written in the Privacy table.

## Credits

Created by [Iro007](https://elvisali029-boop.github.io/), with [all contributors](https://github.com/elvisali029-boop/tokimy/graphs/contributors).

Built on [Quickshell](https://quickshell.org) and [Hyprland](https://hyprland.org). Cutout model: IS-Net, via [rembg](https://github.com/danielgatis/rembg). Weather: [Open-Meteo](https://open-meteo.com) and [MET Norway](https://api.met.no). Anime: [AniList](https://anilist.co). Screenshot photo: [Matterhorn at sunset](https://commons.wikimedia.org/wiki/File:Matterhorn_sunset_2016_%28Unsplash%29.jpg), CC0. Caelestia HUD screenshots: Atheon's wallpapers (an animated night city, and an astronaut [from wallhaven](https://wallhaven.cc/w/g8dm6e)); rights belong to their artists. Visualizer image: *Honkai: Star Rail* wallpaper, rights belong to its creators. The to-do, calendar, song and lyrics in them are made up for the demo.

## License

[GPL-3.0](LICENSE)
