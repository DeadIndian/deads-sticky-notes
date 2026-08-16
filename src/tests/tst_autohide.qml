/*
 * SPDX-FileCopyrightText: 2026 Dead Indian <gollabharath2007@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtTest

import "../qml/autohide.js" as AutoHide

TestCase {
    name: "NoteAutoHide"

    // isHidden(featureEnabled, inPanel, eyeOn, hovered, focused, configuring)

    function test_hidesWhenArmedAndIdle() {
        verify(AutoHide.isHidden(true, false, true, false, false, false));
    }

    function test_hoverBringsItBack() {
        verify(!AutoHide.isHidden(true, false, true, true, false, false));
    }

    function test_focusKeepsItVisible() {
        // Typing in the note, or using one of its toolbar buttons.
        verify(!AutoHide.isHidden(true, false, true, false, true, false));
    }

    function test_visibleWhileBeingConfigured() {
        // Its own settings dialog is open; hiding would leave the user
        // picking colors for something they cannot see.
        verify(!AutoHide.isHidden(true, false, true, false, false, true));
    }

    function test_eyeOffKeepsItVisible() {
        verify(!AutoHide.isHidden(true, false, false, false, false, false));
    }

    function test_featureOffOverridesTheEye() {
        // A stale eye state must not hide anything while the feature is off.
        verify(!AutoHide.isHidden(false, false, true, false, false, false));
    }

    function test_neverHidesInAPanel() {
        verify(!AutoHide.isHidden(true, true, true, false, false, false));
    }
}
