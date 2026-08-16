/*
 * SPDX-FileCopyrightText: 2026 Dead Indian <gollabharath2007@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtTest

import "../qml/colorrules.js" as ColorRules

TestCase {
    name: "NoteColorRules"

    readonly property color themeColor: "#123456"

    function test_opaqueCustomBackgroundIsKnown() {
        verify(!ColorRules.isUnknownBackground(false, true, 1.0));
        verify(!ColorRules.isUnknownBackground(false, true, 0.5));
    }

    function test_transparentCustomBackgroundIsUnknown() {
        verify(ColorRules.isUnknownBackground(false, true, 0.49));
        verify(ColorRules.isUnknownBackground(false, true, 0.0));
    }

    function test_noBackgroundIsAlwaysUnknown() {
        verify(ColorRules.isUnknownBackground(true, false, 1.0));
    }

    function test_alphaOnlyMattersForCustomColors() {
        // A preset is opaque regardless of what the custom color happens to be.
        verify(!ColorRules.isUnknownBackground(false, false, 0.0));
    }

    function test_explicitTextColorWins() {
        // ...even over an unknown background, where we would otherwise defer
        // to the theme.
        compare(ColorRules.textColor("#ff0000", true, true, themeColor), "#ff0000");
        compare(ColorRules.textColor("#ff0000", false, false, themeColor), "#ff0000");
    }

    function test_automaticTextColorFollowsBackground() {
        compare(ColorRules.textColor("", false, true, themeColor), ColorRules.LightText);
        compare(ColorRules.textColor("", false, false, themeColor), ColorRules.DarkText);
    }

    function test_unknownBackgroundUsesThemeColor() {
        compare(ColorRules.textColor("", true, false, themeColor), themeColor);
        compare(ColorRules.textColor("", true, true, themeColor), themeColor);
    }

    function test_outlineIsOppositeOfBackground() {
        compare(ColorRules.outlineColor(false, true), "white");
        compare(ColorRules.outlineColor(false, false), "black");
    }

    function test_outlineIsWhiteOverUnknownBackground() {
        // Over an unknown desktop, white regardless of the note's own color.
        compare(ColorRules.outlineColor(true, false), "white");
        compare(ColorRules.outlineColor(true, true), "white");
    }

    function test_outlineIsVisibleAtLowestEnabledStrength() {
        // Strength just above off must still blur, otherwise the halo hides
        // behind the very glyphs it separates.
        verify(ColorRules.outlineBlur(0.01) > 0.2);
        verify(ColorRules.outlineOpacity(0.01) > 0.3);
    }

    function test_outlineStaysWithinEffectRange() {
        // MultiEffect clamps these to 0..1; going out of range would silently
        // saturate instead of scaling.
        for (const strength of [0, 0.25, 0.5, 0.75, 1]) {
            const blur = ColorRules.outlineBlur(strength);
            const opacity = ColorRules.outlineOpacity(strength);
            verify(blur >= 0 && blur <= 1, `blur ${blur} out of range at ${strength}`);
            verify(opacity >= 0 && opacity <= 1, `opacity ${opacity} out of range at ${strength}`);
        }
    }

    function test_outlineGrowsWithStrength() {
        verify(ColorRules.outlineBlur(1) > ColorRules.outlineBlur(0));
        verify(ColorRules.outlineOpacity(1) > ColorRules.outlineOpacity(0));
    }
}
