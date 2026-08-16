# Sticky Notes: auto-hide ("ghost") mode

Date: 2026-08-11
Component: `src/` (io.github.deadindian.stickynotes)

## Goal

Let a note fade out of sight while it is not being used, and come back when
the pointer is over it or the user is typing in it. The feature is off by
default and has to be enabled in the note's settings before its toggle button
even appears, so nothing changes for anyone who does not ask for it.

No C++ changes and no new build dependencies. Files touched: `main.xml`,
`qml/main.qml`, `qml/configAppearance.qml`, `CMakeLists.txt`, plus two new
files, `qml/autohide.js` and `tests/tst_autohide.qml`.

## Configuration keys

Added to the `General` group in `src/main.xml`:

| Key | Type | Default | Meaning |
|---|---|---|---|
| `autoHideEnabled` | Bool | `false` | Feature switch. Set from the settings page; decides whether the eye button exists at all |
| `autoHide` | Bool | `false` | Eye state. Set from the eye button in the note's toolbar; decides whether the note is currently ghosting |

Both are per-widget and persisted, so a ghosted note is still ghosted after a
Plasma restart. `autoHide` is deliberately not shown on the settings page:
it is the button's state, and it mirrors how the existing `pinOpen` key is
written only by the pin button in the toolbar.

Turning `autoHideEnabled` off in the settings page also writes `autoHide`
back to `false`. Otherwise a stale eye state would survive the feature being
disabled, and re-enabling it later would make the note vanish immediately
with no visible cause.

## Hide rule

A new `qml/autohide.js` holds the whole rule as one pure function, following
the pattern already set by `qml/colorrules.js`:

```js
function isHidden(featureEnabled, inPanel, eyeOn, hovered, focused, configuring) {
    return featureEnabled && !inPanel && eyeOn && !hovered && !focused && !configuring;
}
```

Each term earns its place:

- `featureEnabled` / `eyeOn` — the two switches described above.
- `inPanel` — in a panel the note is an icon whose popup only shows on click,
  so there is nothing for auto-hide to do. The feature is desktop-only.
- `hovered` — the pointer is over the note.
- `focused` — the note has keyboard focus, i.e. it is being typed in, or one
  of its toolbar buttons is being used.
- `configuring` — `Plasmoid.userConfiguring` is true while the note's own
  settings dialog is open. Without this the note would disappear while the
  user is picking its colors.

Keeping the rule in a `.js` library rather than inline in the binding is what
makes it testable; see [Testing](#testing).

## Note rendering

In `qml/main.qml`:

- `root` gains `readonly property bool autoHideAvailable:
  Plasmoid.configuration.autoHideEnabled && !root.inPanel`, the condition
  under which the eye button is shown.
- The `fullRepresentation` root (`backgroundItem`) gains a `HoverHandler` and
  an opacity binding driven by `AutoHide.isHidden(...)`, with
  `Behavior on opacity { NumberAnimation { duration: Kirigami.Units.longDuration } }`
  for the fade. Fading the representation root takes the background, the
  text, and the toolbar together, so the note goes fully invisible rather
  than leaving parts behind.
- `focused` is read from `focusScope.activeFocus`, which already covers the
  text area and every toolbar button.

An item at `opacity: 0` still receives pointer events in Qt Quick — only
`visible: false` or `enabled: false` stop that — so the invisible note can
still be hovered, which is what brings it back. It also still catches clicks
in its area, exactly as it does today; it does not become click-through.

## Toolbar

The `fontButtons` row today fades in only when the note has focus. It gains
hover as a second trigger, gated on the feature:

```qml
opacity: (focusScope.activeFocus || compactInPanel
          || (root.autoHideAvailable && noteHoverHandler.hovered)) ? 1 : 0
```

With the feature off this is byte-for-byte today's behavior. With it on,
hovering a ghosted note reveals the text and the toolbar together, so the eye
is reachable without first clicking into the note.

The eye itself is a `PlasmaComponents3.ToolButton` next to `settingsButton`:

- `visible: root.autoHideAvailable`
- `checkable: true`, `checked: Plasmoid.configuration.autoHide`,
  `onToggled: Plasmoid.configuration.autoHide = checked`
- `icon.name: checked ? "view-hidden" : "view-visible"`, colored with the
  note's `textIconColor` like its neighbours
- tooltip "Hide when not in use"

Its width is added to `fontButtons.requiredWidth` when visible, so the
existing "is there room for the format buttons" calculation stays correct.

## Configuration UI

One `QQC2.CheckBox` in the `Kirigami.FormLayout` header of
`qml/configAppearance.qml`, below the existing rows:

- text: "Allow hiding the note when not in use"
- `visible: !kcm.inPanel`, matching the desktop-only scope, the same way the
  "Flat background" box is hidden when it cannot apply
- bound to `cfg_autoHideEnabled` by alias
- `onToggled: if (!checked) kcm.cfg_autoHide = false`, which needs a plain
  `property bool cfg_autoHide` on the page so the config system saves it

The eye state has no control of its own on this page.

## Testing

`tests/tst_autohide.qml`, registered in `CMakeLists.txt` as a second
`qmltestrunner` test alongside the existing `notescolorrulestest`, covers
`isHidden`:

1. Hidden when the feature is on, the eye is on, and the note is idle.
2. Visible when hovered.
3. Visible when focused.
4. Visible while the settings dialog is open.
5. Visible when the eye is off.
6. Visible when the feature is off, whatever the eye says.
7. Visible in a panel, whatever the eye says.

The QML side — the fade, the hover reveal, the button — is verified by
building and by manual checks:

1. Default note behaves exactly as before; no eye button anywhere.
2. Enabling the checkbox makes the eye appear in the toolbar; the note does
   not hide on its own.
3. Clicking the eye fades the note out once the pointer leaves it.
4. Moving the pointer back over the note's area fades it in, toolbar
   included; leaving fades it out again.
5. Typing in a revealed note keeps it visible while focused.
6. Opening the settings of a ghosted note keeps it visible for the duration.
7. Unchecking the checkbox makes the eye disappear and the note stay visible;
   re-checking it leaves the note visible until the eye is clicked again.
8. The state survives a Plasma restart.
9. In a panel, neither the checkbox nor the eye is present.

## Deliberately not included

- A grace period before hiding. The fade animation already absorbs a quick
  pointer sweep.
- Hiding on a timer, or after N seconds of inactivity while the pointer rests
  on the note.
- A partial ghost — fading to a low opacity instead of to zero — or hiding
  the paper while keeping the text.
- Click-through while ghosted.
- Auto-hide inside panels.
- A keyboard shortcut or context-menu entry for the eye.
