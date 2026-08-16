# Contributing to Dead's Sticky Notes

Thanks for taking the time to contribute.

## Code of Conduct

This project is governed by our [Code of Conduct](CODE_OF_CONDUCT.md). By
participating you are expected to uphold it. Report unacceptable behavior to
gollabharath2007@gmail.com.

## Reporting bugs

Open an issue with:

- What you did, what you expected, what happened instead
- Whether the note was on the desktop or in a panel — several behaviors differ
  between the two on purpose (auto-hide, for one, is desktop-only)
- Your Plasma, Qt and KDE Frameworks versions (`plasmashell --version`,
  `qmake6 -query QT_VERSION`, `kf6-config --version`)
- Anything plasmashell printed: `journalctl --user -u plasma-plasmashell -n 100`

## Suggesting features

Open an issue describing the behavior you want and why the widget's current
behavior is not enough. Small and boring beats large and configurable — see the
existing [design docs](docs/) for the level of "why" that gets a feature merged.

## Development setup

```bash
git clone https://github.com/DeadIndian/deads-sticky-notes.git
cd deads-sticky-notes

cmake -B build -DCMAKE_BUILD_TYPE=RelWithDebInfo -DBUILD_TESTING=ON
cmake --build build -j$(nproc)
ctest --test-dir build --output-on-failure
```

Build dependencies are listed in the [README](README.md#-installation).

### Trying a change without installing it

`plasmoidviewer` (from `plasma-sdk`) loads the built plugin straight out of the
build tree, so you never have to install over a working desktop:

```bash
DESTDIR=/tmp/dsn cmake --install build --prefix /usr
QT_PLUGIN_PATH=/tmp/dsn/usr/lib64/qt6/plugins \
    plasmoidviewer -a io.github.deadindian.stickynotes
```

QML warnings and errors go to that terminal, which is where you want them.

## Pull requests

1. Branch from `master`.
2. Make the change.
3. `ctest --test-dir build --output-on-failure` — all tests pass.
4. `cmake --build build --target clang-format` if you touched C++.
5. Write a commit message that explains *why*, not just what.
6. Open the PR.

## Style

- **C++** follows the KDE style; the `.clang-format` file is generated into the
  source tree by Extra CMake Modules at configure time, so just run the
  `clang-format` target.
- **QML** follows the
  [KDE QML coding style](https://community.kde.org/Policies/Frameworks_Coding_Style#QML):
  4 spaces, `id` first, properties before children, signal handlers last.
- **Decision logic goes in a `.js` library with a test**, not inline in a
  binding. `src/qml/colorrules.js` and `src/qml/autohide.js` exist because the
  note and its settings previews must not be able to disagree; keep new rules in
  the same shape, and add cases to `src/tests/`.
- Comments explain *why* a line is the way it is. If the reason is a Qt or
  Plasma quirk, say which one — that comment is what stops the next person from
  "simplifying" the workaround away.
- Every new configuration key needs a default that reproduces today's behavior.
  Nobody's existing note should change appearance because they updated.

## Licensing

New files you write should carry an SPDX header:

```
SPDX-FileCopyrightText: <year> <Your Name> <your@email>
SPDX-License-Identifier: GPL-3.0-or-later
```

Do not change the headers on files inherited from kdeplasma-addons — their
copyright and license belong to their original authors. See
[README § License](README.md#-license).

## Upstreaming

This is a fork of the Plasma Sticky Note widget. If your change is not specific
to this fork, it probably belongs in
[kdeplasma-addons](https://invent.kde.org/plasma/kdeplasma-addons) too, where
everyone gets it. Send it there as well — say so in the PR and it will not be
held up.

## Questions?

Open an issue.
