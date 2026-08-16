# Sticky Notes: custom background color, text color, and contrast outline

Date: 2026-08-10
Component: `src/` (io.github.deadindian.stickynotes)

## Goal

Let a note use any color as its background, not only the ten preset SVG
variants; let the user set the text color explicitly; and add a contrast
outline behind the text so text stays readable over any background,
including transparent ones.

No C++ changes, no new build dependencies, no new files. Three files change:
`main.xml`, `qml/main.qml`, `qml/configAppearance.qml`.

## Configuration keys

Added to the `General` group in `src/main.xml`:

| Key | Type | Default | Meaning |
|---|---|---|---|
| `customColor` | String | `#ffffeb3b` | `#AARRGGBB` background used when `color == "custom"` |
| `flatBackground` | Bool | `false` | Custom color only: draw a plain rounded rect instead of the tinted note SVG |
| `textColor` | String | `""` | Explicit text color as `#RRGGBB`; empty string means automatic |
| `outlineStrength` | Int | `0` | Contrast outline strength, 0–100; 0 disables the effect entirely |

The existing `color` key keeps its preset string values and gains one new
value, `"custom"`. Notes configured before this change keep working with no
migration: their `color` is still a preset name and the three new keys sit at
their defaults, which reproduce today's behavior exactly.

`customColor` is stored as a string rather than a kcfg `Color` type because
the value is round-tripped through QML `color` values and compared against
preset names in the same property; a string keeps one code path.

## Background rendering

`qml/main.qml` currently renders the background as a single `KSvg.SvgItem`
with `elementId: Plasmoid.configuration.color + "-notes"`. That path is
unchanged for all preset colors.

When `color == "custom"`, one of two renderers is used:

- **Tinted (default).** The same `KSvg.SvgItem`, but with
  `elementId: "white-notes"` and a `layer.effect` of
  `MultiEffect { colorization: 1.0; colorizationColor: <customColor> }`
  from `QtQuick.Effects`. The paper texture, curled corner, and shadow of the
  theme SVG are preserved and take the chosen hue. The item's `opacity` is
  set from the alpha channel of `customColor`, so a semi-transparent pick
  shows the desktop through the note.
- **Flat.** When `flatBackground` is true, the `SvgItem` is hidden and a
  `Rectangle` with `color: customColor` and a corner `radius` of
  `Kirigami.Units.cornerRadius` is drawn instead. The color is reproduced
  exactly, including alpha, at the cost of the paper texture and shadow.

Content margins (`horizontalMargins` / `verticalMargins`, currently 7% of the
representation size) are unchanged in the tinted case. In the flat case the
same margins are used so the layout does not shift when toggling.

The existing `noBackground` behavior — a translucent preset inside a panel
renders no background at all and uses the panel's own — is unaffected;
`"custom"` is not a translucent preset, so a custom color paints in panels
too.

## Text color

`root.textIconColor` in `qml/main.qml` today returns the theme text color
when `noBackground`, `#dfdfdf` for the `black` and `translucent-light`
presets, and `#202020` otherwise. It is extended, in this precedence order:

1. If `textColor` is a non-empty string, return it. The user's explicit
   choice always wins, including over the automatic rules below.
2. If `noBackground`, return `Kirigami.Theme.textColor` (current behavior).
3. If `color == "custom"`: when the alpha of `customColor` is below 0.5, the
   desktop shows through and the effective background is unknown, so return
   `Kirigami.Theme.textColor`. Otherwise pick from the background's
   brightness using `Kirigami.ColorUtils.brightnessForColor()`:
   `Kirigami.ColorUtils.Dark` gives `#dfdfdf`, `Kirigami.ColorUtils.Light`
   gives `#202020`.
4. Otherwise fall through to the existing preset rules unchanged.

`Kirigami.ColorUtils` is already available to the applet through the existing
`org.kde.kirigami` import; no new dependency. The same property continues to
color the format toolbar icons, so icons follow the text color as they do
today.

## Contrast outline

A soft halo drawn behind the glyphs, tunable from off to strong. Implemented
on the existing `PlasmaComponents3.TextArea` as:

- `layer.enabled: Plasmoid.configuration.outlineStrength > 0` — at strength
  0, which is the default, the text is not layered at all and the feature
  costs nothing.
- `layer.effect: MultiEffect` with `shadowEnabled: true`,
  `shadowHorizontalOffset: 0`, `shadowVerticalOffset: 0`,
  `shadowBlur` and `shadowOpacity` scaled from `outlineStrength / 100`, and
  `shadowColor` set by the rule below.

This produces a soft halo hugging the glyphs rather than a hard uniform
stroke. A crisp per-glyph stroke would require a custom fragment shader
compiled into the applet (`qt6_add_shaders`), because QML's editable
`TextArea` has no text-stroke property; that cost was judged not worth it.

Halo color:

- If the effective background is transparent — a translucent preset, or a
  custom color with alpha below 0.5 — the halo is white. Over an unknown
  desktop, white is the reliable separator.
- Otherwise the halo is the opposite of the background's brightness: white
  over a dark background, black over a light one, using the same
  `Kirigami.ColorUtils.brightnessForColor()` call as the text color rule.

Note the halo is the opposite of the *background*, not of the text. With
automatic text color those coincide inverted (dark text, light halo). With an
explicit text color that clashes with its background, the halo still
separates the glyphs from the paper rather than doubling the text color.

## Configuration UI

`qml/configAppearance.qml` is a `KCM.GridViewKCM`: a `Kirigami.FormLayout`
header above a grid of color swatches.

**Grid.** One entry, `"custom"`, is appended to `view.model` after
`translucent` / `translucent-light`. Its delegate does not use
`KSvg.SvgItem` with a preset element; it previews the current `customColor`
using the same renderer the note itself will use (tinted SVG, or flat
rectangle when `flatBackground` is set), with the label text
"A custom-colored sticky note". Inside the tile sits a
`KQuickControls.ColorButton` (`org.kde.kquickcontrols`, already used by the
binary-clock, fifteenPuzzle, and potd wallpaper configs in this repository)
with `showAlphaChannel: true`. Clicking the tile selects custom; clicking the
swatch opens the standard KDE color dialog and writes `cfg_customColor`.

Picking a color from the dialog also selects the custom tile, so choosing a
color always takes effect.

`view.currentIndex` already maps `cfg_color` through `view.model.indexOf()`;
`"custom"` participates in that lookup with no special case.

**Header form.** Three rows are added below the existing font size spin box:

- "Text color:" — a `KQuickControls.ColorButton` bound to `cfg_textColor`,
  next to a "Automatic" button that clears `cfg_textColor` back to the empty
  string. The button is visibly the active state when a color is set. Alpha
  is not offered for text.
- "Contrast outline:" — a `QQC2.Slider` from 0 to 100 bound to
  `cfg_outlineStrength`, with 0 labeled as off.
- "Flat background" — a `QQC2.CheckBox` bound to `cfg_flatBackground`,
  `visible` only when `cfg_color === "custom"`, since it has no effect for
  presets.

**Right-click menu.** Unchanged. The `Instantiator` of
`PlasmaCore.Action` color entries keeps listing only presets. When a note is
set to custom, none of the preset actions is checked, which correctly shows
that no preset is active; custom is chosen from the config page.

## Testing

The repository has no QML unit test harness for applets (`appiumtests/`
covers calculator and keyboardindicator via Appium only), so this change is
verified by building and by manual checks:

1. Build with `cmake --build`; the applet must compile with no new warnings.
2. Existing note with a preset color renders identically to before — same
   background, same text color, no halo.
3. Custom opaque light color: background is tinted, text is dark.
4. Custom opaque dark color: background is tinted, text is light.
5. Custom color with alpha ~0.3: desktop shows through, text uses the theme
   color, halo is white.
6. Flat background toggle: color is reproduced exactly, layout does not
   shift.
7. Explicit text color overrides the automatic pick for every case above.
8. Outline slider at 0 leaves the text unlayered (verify no visual change);
   at 100 the halo is clearly visible and follows the color rule.
9. Custom color in a panel popup renders the background rather than falling
   back to the panel's.

## Deliberately not included

- Per-note gradient or image backgrounds.
- Exposing custom color in the right-click menu.
- A crisp shader-based text stroke.
- Migrating the preset colors to be defined as color values rather than SVG
  element names.
