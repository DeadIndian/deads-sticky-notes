<!--
SPDX-FileCopyrightText: 2026 Dead Indian <gollabharath2007@gmail.com>
SPDX-License-Identifier: GPL-3.0-or-later
-->

# Publishing

## What CI does

`.github/workflows/ci.yml` builds and runs the QML tests on every push and pull
request. On a push to `main` it also reads `PROJECT_VERSION` from
`CMakeLists.txt`; if no `v<version>` release exists yet, it tags the commit and
publishes a GitHub release with a source tarball attached.

So a release is cut by bumping the version, not by every push:

```
# bump both, they must match or CI fails
sed -i 's/1.0.0/1.1.0/' CMakeLists.txt src/metadata.json
git commit -am 'Release 1.1.0' && git push
```

## Why there is no `.plasmoid` and no automatic KDE Store upload

Two independent blockers.

**1. This applet cannot ship as a `.plasmoid`.** `src/` contains seven C++ files
(`notemanager.cpp`, `documenthandler.cpp`, `noteiconengine.cpp`, …) that register
`NoteManager`, `DocumentHandler`, `Note` and `NotesHelper` as QML types via
`QML_ELEMENT`. `src/qml/main.qml` instantiates all of them. They compile into
`io.github.deadindian.stickynotes.so`, which is installed to
`$QT_PLUGIN_PATH/plasma/applets/`.

A `.plasmoid` is a KPackage archive that "Get New Widgets" unpacks into
`~/.local/share/plasma/plasmoids/<id>/`. It carries QML and metadata only —
nothing compiles it and nothing installs a plugin. A `.plasmoid` built from this
tree would install successfully and then fail to load, because `NoteManager {}`
would not resolve. Packaging one would be worse than not offering it.

**2. The KDE Store has no write API.** Its OCS endpoint
(`https://api.kde-look.org/ocs/v1/`) answers read requests such as
`content/data` and `content/categories`, but every write verb —
`content/add`, `content/edit`, `content/uploaddownload` — returns
`{"status":"failed","statuscode":"999","message":"unknown request"}`. Uploads go
through the web form at <https://store.kde.org/product/add>, behind an
interactive OAuth login. There is nothing to automate against, and putting a
store password in CI to drive the form would be both brittle and against the
point.

Every download link on all 300 newest entries in the Plasma 6 applet categories
is hosted on `files06.pling.com`, so the store re-hosts what you upload; you
cannot register a listing that points at a GitHub release URL either.

## How to add it to the KDE Store anyway

A store listing still works as advertising — users just build from source
instead of clicking install. Do it once, by hand:

1. Sign in at <https://store.kde.org> (an opendesktop.org account; the same
   login covers pling.com and opendesktop.org).
2. Go to <https://store.kde.org/product/add>.
3. Category: **Plasma 6 Applets** (id `706`). Not "Plasma 5 Applets".
4. Title `Dead's Sticky Notes`, summary from `src/metadata.json`'s
   `Description`, license **GPL-3.0-or-later**.
5. Description: say up front that it is a compiled applet and cannot be
   installed through "Get New Widgets", then give the build instructions from
   the README and link the repository.
6. Screenshots: at least one. `assets/screenshots/` is currently an empty
   placeholder — take them first.
7. Downloads: attach the `deads-sticky-notes-<version>.tar.gz` from the matching
   GitHub release. Keep the version field equal to `PROJECT_VERSION`.

Then on each release, edit the existing product, bump its version field, and
attach the new tarball. Roughly two minutes, and it is the only supported path.

## Better distribution channels for a compiled applet

- An AUR `PKGBUILD` (`deads-sticky-notes-git` and/or a versioned one) — this is
  how most C++ Plasma applets reach Arch users.
- openSUSE OBS or a Fedora COPR, both of which can build from a git tag and
  serve real packages.
- The GitHub release tarball plus the README's build steps, which CI already
  produces.

If one-click store installation ever matters more than the current feature set,
the prerequisite is porting all C++ to QML/JS. Note that this is not a
mechanical port: `DocumentHandler` drives a `QTextDocument`'s rich-text
formatting and `NoteManager`/`FileSystemNoteLoader` read and write note files
under `~/.local/share/plasma_notes`, and QML alone has no file I/O.
