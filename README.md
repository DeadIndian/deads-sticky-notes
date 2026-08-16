<div align="center">

# Dead's Sticky Notes

### A Plasma 6 sticky note that can wear any color and get out of your way

A fork of the official KDE Plasma **Sticky Note** widget, with two things it does
not have: a note that **fades out of sight while you are not using it**, and
**full control over its colors** — any background with transparency, any text
color, and a contrast outline that keeps the text readable over anything.

[![License](https://img.shields.io/github/license/DeadIndian/deads-sticky-notes?style=flat-square)](LICENSE)
[![Release](https://img.shields.io/github/v/release/DeadIndian/deads-sticky-notes?style=flat-square)](https://github.com/DeadIndian/deads-sticky-notes/releases)
[![Stars](https://img.shields.io/github/stars/DeadIndian/deads-sticky-notes?style=flat-square)](https://github.com/DeadIndian/deads-sticky-notes/stargazers)
[![Plasma](https://img.shields.io/badge/Plasma-6-1d99f3?style=flat-square&logo=kde&logoColor=white)](https://kde.org/plasma-desktop/)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg?style=flat-square)](CONTRIBUTING.md)

[Installation](#-installation) ·
[Design docs](docs/) ·
[Report Bug](https://github.com/DeadIndian/deads-sticky-notes/issues) ·
[Request Feature](https://github.com/DeadIndian/deads-sticky-notes/issues)

<!-- USER: add a widget on your desktop, set a custom color, and capture it to assets/screenshots/hero.png -->
<img src="assets/screenshots/hero.png" alt="Dead's Sticky Notes on a Plasma desktop" width="80%" />

</div>

---

## 📖 Table of Contents

- [About](#-about)
- [Features](#-features)
- [Screenshots](#-screenshots)
- [Installation](#-installation)
- [Usage](#-usage)
- [Configuration](#-configuration)
- [Relationship to Upstream](#-relationship-to-upstream)
- [Contributing](#-contributing)
- [License](#-license)
- [Credits](#-credits)

---

## 🎯 About

The Plasma sticky note is good, but it is stuck with nine preset colors and it is
always fully visible. This fork adds the two things that were missing for using
notes as a permanent part of a desktop:

**Any color.** Pick a background color with an alpha channel. It is drawn as a
tint over the note graphic, so the paper texture and shadow survive; or, if you
want the color exactly as picked, as a flat rectangle. The text color can be set
explicitly or left automatic — automatic follows the background's brightness, and
falls back to the theme color when the note is transparent enough that the
desktop shows through and no color can be picked from it. A contrast outline
draws a halo behind the glyphs so text stays readable over a busy wallpaper.

**Auto-hide ("ghost") mode.** A note can fade out of sight while it is not being
used and come back the moment the pointer is over it or you type in it. It is off
by default, has to be enabled per note in the settings, and only then does an eye
button appear in the note's toolbar to arm it. Both the switch and the button
state persist, so a ghosted note is still ghosted after a Plasma restart.

Everything else — rich text, formatting shortcuts, drag and drop, panel and
desktop modes, note files on disk — is the upstream widget, unchanged.

## ✨ Features

**New in this fork**

- 🎨 **Custom background color** with alpha, drawn either as a tint over the note
  SVG (keeps the paper texture and drop shadow) or as a flat rectangle (exact
  color, rounded corners).
- 🖍️ **Explicit text color**, with a one-click return to automatic.
- 🌓 **Automatic text color** that follows the background's brightness, and
  defers to the theme color when the background is mostly transparent.
- 🪄 **Contrast outline** — a 0–100% halo behind the glyphs, off by default and
  costing nothing when off.
- 👁️ **Auto-hide / ghost mode** — opt-in per note, armed from the toolbar,
  fades on idle, returns on hover, focus or while the settings dialog is open.
  Desktop-only, because in a panel the note is already just an icon.
- 🧪 The color and hide rules live in plain `.js` libraries with **QML unit
  tests**, so the note and its settings previews cannot drift apart.

**Inherited from the official widget**

- Rich text with **Bold / Italic / Underline / Strikethrough** (`Ctrl+B/I/U/S`)
- Paste with or without formatting, remove formatting from a selection
- Drop text, URLs or text files onto a note
- Nine preset note colors from the widget's context menu
- Works on the desktop or in a panel, with a "keep open" pin in the panel popup
- Notes are plain files in `~/.local/share/plasma_notes/`, saved continuously

## 📸 Screenshots

<!-- USER: capture each view and drop the files at the paths below. -->

| Custom color + contrast outline | Appearance settings |
| :---: | :---: |
| <img src="assets/screenshots/custom-color.png" width="100%" /> | <img src="assets/screenshots/settings.png" width="100%" /> |

| Ghost mode armed | Ghost mode faded out |
| :---: | :---: |
| <img src="assets/screenshots/ghost-armed.png" width="100%" /> | <img src="assets/screenshots/ghost-hidden.png" width="100%" /> |

## 🚀 Installation

> **Prerequisites:** Plasma 6.6.90+, Qt 6.10+, KDE Frameworks 6.26+, CMake 3.16+
> and a C++20 compiler. Developed and tested on Fedora 44 with Plasma 6.7.3,
> Qt 6.11.1 and KF 6.28.0.

Build dependencies on Fedora:

```bash
sudo dnf install cmake gcc-c++ extra-cmake-modules \
    qt6-qtbase-devel qt6-qtdeclarative-devel \
    kf6-kcoreaddons-devel kf6-ki18n-devel kf6-kio-devel kf6-ksvg-devel \
    libplasma-devel
```

On other distributions, install the development packages for Extra CMake
Modules, Qt 6 Base and Declarative, KF 6 CoreAddons / KI18n / KIO / KSvg, and
libplasma. At runtime the settings page also needs the QML modules from
`kf6-kdeclarative` (`org.kde.kquickcontrols`) and `kf6-ksvg`, which a normal
Plasma install already provides.

Build and install:

```bash
git clone https://github.com/DeadIndian/deads-sticky-notes.git
cd deads-sticky-notes

cmake -B build -DCMAKE_BUILD_TYPE=RelWithDebInfo
cmake --build build -j$(nproc)
sudo cmake --install build --prefix /usr

# pick up the new widget
systemctl --user restart plasma-plasmashell
```

> This widget has a C++ part, so it is a Qt plugin rather than a pure-QML
> `.plasmoid` package — it cannot be installed through "Get New Widgets", and it
> has to land in a directory Qt scans for plugins. `--prefix /usr` does that.
> For a home-directory install, use `--prefix ~/.local` and export
> `QT_PLUGIN_PATH=~/.local/lib64/qt6/plugins` (`lib` instead of `lib64` on
> Debian and friends) before Plasma starts.

Uninstall:

```bash
sudo xargs rm -v < build/install_manifest.txt
systemctl --user restart plasma-plasmashell
```

## 💻 Usage

Right-click the desktop → **Add or Manage Widgets…** → search for **Dead's
Sticky Notes** and drag it out. It installs alongside the official Sticky Note
widget; both can be used at the same time.

- Click into a note to type. The toolbar appears on focus, and — once auto-hide
  is enabled — on hover too.
- `Ctrl+B` / `Ctrl+I` / `Ctrl+U` / `Ctrl+S` for bold, italic, underline,
  strikethrough. `Esc` closes the panel popup.
- Right-click inside a note for editing actions, right-click its edge for the
  preset colors.
- 👁️ in the toolbar arms ghost mode (visible only after you enable it in the
  settings). While armed, the note fades out when you move the pointer away and
  comes back when you move it over the note's area again.
- 🗑️ discards the note. It asks first, unless the note is empty or its content
  is identical to the clipboard.

## ⚙️ Configuration

Right-click a note → **Configure Sticky Note…** → *Appearance*. The page carries
the upstream color grid plus the options this fork adds:

| Setting | Meaning |
| --- | --- |
| **Custom color** | Last entry of the color grid. Opens a color dialog with an alpha channel. |
| **Flat background** | Custom color only: draw a plain rectangle with the exact color instead of tinting the note graphic. |
| **Text color** | Explicit glyph color. **Automatic** returns it to being picked from the background. |
| **Contrast outline** | 0–100% halo behind the text. `Off` at 0, where the effect is disabled entirely. |
| **Allow hiding the note when not in use** | Enables ghost mode and puts the 👁️ button in the toolbar. Turning it off also disarms the button. |

The underlying per-widget keys, for anyone poking at
`~/.config/plasma-org.kde.plasma.desktop-appletsrc` directly:

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `customColor` | String | `#ffffeb3b` | Background color as `#AARRGGBB`, used when `color` is `custom` |
| `flatBackground` | Bool | `false` | Flat rectangle instead of the tinted note SVG |
| `textColor` | String | *(empty)* | Explicit text color; empty means automatic |
| `outlineStrength` | Int | `0` | Contrast outline strength, 0–100 |
| `autoHideEnabled` | Bool | `false` | Ghost mode available for this note |
| `autoHide` | Bool | `false` | Ghost mode currently armed (written by the 👁️ button) |

Existing notes are unaffected by the fork: every new key defaults to the
behavior the official widget already had. Notes themselves live in
`~/.local/share/plasma_notes/`, the same place upstream keeps them.

## 🔗 Relationship to Upstream

This is a fork of the **Sticky Note** widget in
[kdeplasma-addons](https://invent.kde.org/plasma/kdeplasma-addons) (`applets/notes`),
extracted so it can be built and installed on its own. It carries a different
plugin id (`io.github.deadindian.stickynotes`), so installing it does not touch
or replace the widget that ships with Plasma.

The C++ is upstream's, byte for byte. The fork's own work is in `src/main.xml`,
`src/qml/main.qml`, `src/qml/configAppearance.qml`, `src/qml/colorrules.js`,
`src/qml/autohide.js` and `src/tests/`. The design of both features is written up
in [`docs/`](docs/):

- [Custom colors, text color and contrast outline](docs/design-custom-colors.md)
- [Auto-hide ("ghost") mode](docs/design-auto-hide.md)
- [How releases are cut, and why the KDE Store cannot host this widget](docs/publishing.md)

Both features were written against upstream and are intended to be proposed
there as well; this repository exists so they are usable on a stock Plasma
install in the meantime.

## 🤝 Contributing

Contributions are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) and the
[Code of Conduct](CODE_OF_CONDUCT.md) first.

1. Fork the repo
2. Create your branch (`git checkout -b feature/amazing`)
3. Commit your changes
4. Push the branch and open a Pull Request

## 📄 License

**GNU General Public License v3** — see [LICENSE](LICENSE).

The fork's own files are `GPL-3.0-or-later`. Files inherited from
kdeplasma-addons keep their original SPDX headers and copyright — LGPL-2.1+,
GPL-2.0+, the KDE `GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL`
triple, and BSD-3-Clause for `documenthandler.cpp` from the Qt project. Every one
of those permits distribution of the combined work under GPLv3, which is what
this repository is. Full texts of each are in [`LICENSES/`](LICENSES/).

## 👥 Credits

- **Dead Indian** — this fork · [@DeadIndian](https://github.com/DeadIndian) · gollabharath2007@gmail.com
- **Davide Bettio, Lukas Kropatschek** — original Plasma notes widget
- **David Edmundson** — note storage and management
- **Kai Uwe Broulik** — the Plasma 5/6 widget and its settings page
- **The Qt Company** — `documenthandler.cpp`, from the Qt text editor example
- Everyone who has touched `applets/notes` in
  [kdeplasma-addons](https://invent.kde.org/plasma/kdeplasma-addons) over the years

---

<div align="center">
<sub>Built with ❤️ by Dead Indian · not affiliated with or endorsed by KDE e.V.</sub>
</div>
