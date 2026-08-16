/*
 * SPDX-FileCopyrightText: 2026 Dead Indian <gollabharath2007@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

/*
 * Rule for the note's auto-hide ("ghost") mode: the note fades out while it
 * is not being used, and comes back on hover or focus.
 *
 * Kept out of the binding in main.qml so it can be tested on its own; see
 * tests/tst_autohide.qml.
 */

.pragma library

/*
 * The note hides only when every switch says so and nothing is using it.
 *
 * In a panel the note is an icon whose popup already shows only on click, so
 * there is nothing to hide. `configuring` is true while the note's own
 * settings dialog is open, where disappearing would leave the user picking
 * colors for something they cannot see.
 */
function isHidden(featureEnabled, inPanel, eyeOn, hovered, focused, configuring) {
    return featureEnabled && !inPanel && eyeOn && !hovered && !focused && !configuring;
}
