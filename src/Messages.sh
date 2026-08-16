#! /usr/bin/env bash
# SPDX-FileCopyrightText: KDE Plasma Sticky Notes contributors
# SPDX-FileCopyrightText: 2026 Dead Indian <gollabharath2007@gmail.com>
# SPDX-License-Identifier: GPL-2.0-or-later
$XGETTEXT `find . -name \*.qml -o -name \*.cpp` -o $podir/plasma_applet_io.github.deadindian.stickynotes.pot
