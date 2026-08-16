/*
 * SPDX-FileCopyrightText: 2026 Dead Indian <gollabharath2007@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

/*
 * Decision rules for the note's text and contrast-outline colors, shared by
 * the note itself (main.qml) and by the previews in the configuration page
 * (configAppearance.qml) so the two cannot drift apart.
 *
 * These take already-resolved primitives rather than colors, so that the
 * brightness classification stays with Kirigami.ColorUtils in the QML and
 * these rules stay pure and testable. See tests/tst_colorrules.qml.
 */

.pragma library

const LightText = "#dfdfdf";
const DarkText = "#202020";

/*
 * A note whose background is mostly transparent shows the desktop through it,
 * so its effective background is unknown and no color can be picked from it.
 */
function isUnknownBackground(noBackground, isCustom, alpha) {
    return noBackground || (isCustom && alpha < 0.5);
}

/*
 * Text color for a note. An explicit user choice always wins. Over an unknown
 * background fall back to the theme color, which the caller supplies. This is
 * deliberately _NOT_ the theme color otherwise, as we are over a known bright
 * background; an unknown colour over a known colour ends up white on yellow.
 */
function textColor(explicitColor, unknownBackground, darkBackground, themeColor) {
    if (explicitColor) {
        return explicitColor;
    }
    if (unknownBackground) {
        return themeColor;
    }
    return darkBackground ? LightText : DarkText;
}

/*
 * Halo drawn behind the glyphs. It is the opposite of the _background_, not of
 * the text, so it still separates them when an explicit text color clashes
 * with the note color. Over an unknown desktop white is the reliable choice.
 */
function outlineColor(unknownBackground, darkBackground) {
    return (unknownBackground || darkBackground) ? "white" : "black";
}

/*
 * Some blur is always needed, otherwise the halo hides exactly behind the
 * glyphs it is meant to separate.
 */
function outlineBlur(strength) {
    return 0.25 + 0.55 * strength;
}

function outlineOpacity(strength) {
    return 0.35 + 0.65 * strength;
}
