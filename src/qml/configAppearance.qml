/*
 * SPDX-FileCopyrightText: 2015 Kai Uwe Broulik <kde@privat.broulik.de>
 * SPDX-FileCopyrightText: 2026 Dead Indian <gollabharath2007@gmail.com>
 *
 * SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
 */

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Effects
import QtQuick.Layouts

import org.kde.kcmutils as KCM
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.kquickcontrols as KQuickControls

import "colorrules.js" as ColorRules

KCM.GridViewKCM {
    id: kcm
    property string cfg_color
    property string cfg_customColor
    property string cfg_textColor
    property alias cfg_fontSize: fontSizeSpinBox.value
    property alias cfg_flatBackground: flatBackgroundCheckBox.checked
    property alias cfg_outlineStrength: outlineSlider.value
    property alias cfg_autoHideEnabled: autoHideCheckBox.checked
    // State of the note's own auto-hide button. It has no control here, but
    // disabling the feature has to be able to clear it.
    property bool cfg_autoHide

    readonly property bool inPanel: [PlasmaCore.Types.TopEdge, PlasmaCore.Types.RightEdge,PlasmaCore.Types.BottomEdge, PlasmaCore.Types.LeftEdge].includes(Plasmoid.location)

    extraFooterTopPadding: true

    header: Kirigami.FormLayout {
        QQC2.SpinBox {
            id: fontSizeSpinBox

            from: 4
            to: 128
            textFromValue: function (value) {
                return i18n("%1pt", value)
            }
            valueFromText: function (text) {
                return parseInt(text)
            }

            Kirigami.FormData.label: i18n("Text font size:")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Text color:")
            spacing: Kirigami.Units.smallSpacing

            KQuickControls.ColorButton {
                id: textColorButton
                // Falls back to the color the note would pick on its own, so
                // the dialog opens on the color currently in use.
                color: kcm.cfg_textColor || (kcm.currentColorIsDark ? ColorRules.LightText : ColorRules.DarkText)
                showAlphaChannel: false
                onAccepted: color => kcm.cfg_textColor = color
            }

            QQC2.Button {
                text: i18nc("@action:button pick the text color automatically", "Automatic")
                enabled: kcm.cfg_textColor !== ""
                onClicked: {
                    kcm.cfg_textColor = "";
                    // The button's binding was broken by the dialog writing to
                    // it, so put it back on the automatic color by hand.
                    textColorButton.color = Qt.binding(() => kcm.currentColorIsDark ? ColorRules.LightText : ColorRules.DarkText);
                }
            }
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Contrast outline:")
            spacing: Kirigami.Units.smallSpacing

            QQC2.Slider {
                id: outlineSlider
                from: 0
                to: 100
                stepSize: 1
                Layout.fillWidth: true
            }

            QQC2.Label {
                text: outlineSlider.value === 0 ? i18nc("@label contrast outline is disabled", "Off")
                                                : i18nc("@label percentage", "%1%", outlineSlider.value)
                Layout.minimumWidth: outlineValueMetrics.width
                QQC2.Label {
                    id: outlineValueMetrics
                    visible: false
                    text: i18nc("@label percentage", "%1%", 100)
                }
            }
        }

        QQC2.CheckBox {
            id: autoHideCheckBox
            text: i18nc("@option:check", "Allow hiding the note when not in use")
            // In a panel the note is an icon whose popup already shows only on demand.
            visible: !kcm.inPanel
            // Turning the feature off also disarms it, so switching it back on
            // later never makes the note vanish with no visible cause.
            onToggled: if (!checked) {
                kcm.cfg_autoHide = false;
            }
        }

        QQC2.CheckBox {
            id: flatBackgroundCheckBox
            text: i18nc("@option:check", "Flat background")
            // Only affects the custom color; presets are always the note graphic.
            visible: kcm.cfg_color === "custom"
        }
    }

    readonly property color customColorValue: cfg_customColor
    // Mirrors the note's own rule: an explicit color wins, a mostly
    // transparent background is unknowable, otherwise go by brightness.
    readonly property bool currentColorIsDark: {
        if (cfg_color === "custom") {
            return Kirigami.ColorUtils.brightnessForColor(customColorValue) === Kirigami.ColorUtils.Dark;
        }
        return cfg_color === "black" || cfg_color === "translucent-light";
    }

    view.implicitCellWidth: Kirigami.Units.gridUnit * 8
    view.implicitCellHeight: view.implicitCellWidth

    view.model: {
        let model = ["white", "black", "red", "orange", "yellow", "green", "blue", "pink", "translucent"];
        if (!kcm.inPanel) {
            model.push("translucent-light");
        }
        model.push("custom");
        return model;
    }
    view.currentIndex: {
        let color = cfg_color;
        if (kcm.inPanel && color === "translucent-light") {
            color = "translucent";
        }
        return view.model.indexOf(color);
    }
    view.onCurrentIndexChanged: cfg_color = view.model[view.currentIndex]

    view.delegate: QQC2.ItemDelegate {
        id: delegate
        width: GridView.view.cellWidth
        height: GridView.view.cellHeight
        highlighted: GridView.isCurrentItem

        readonly property bool isCustom: modelData === "custom"
        readonly property bool isFlatCustom: isCustom && kcm.cfg_flatBackground

        text: {
            switch (modelData) {
            case "white": return i18n("A white sticky note")
            case "black": return i18n("A black sticky note")
            case "red": return i18n("A red sticky note")
            case "orange": return i18n("An orange sticky note")
            case "yellow": return i18n("A yellow sticky note")
            case "green": return i18n("A green sticky note")
            case "blue": return i18n("A blue sticky note")
            case "pink": return i18n("A pink sticky note")
            case "translucent": return i18n("A transparent sticky note")
            case "translucent-light": return i18n("A transparent sticky note with light text")
            case "custom": return i18n("A custom-colored sticky note")
            }
        }

        contentItem: Item { // wrapper to prevent automatic resizing
            Item {
                id: thumbnail

                anchors.centerIn: parent
                width: delegate.availableHeight
                height: delegate.availableHeight

                // The preview uses the same renderer as the note itself, so
                // the tile shows what the note will actually look like.
                KSvg.SvgItem {
                    anchors.fill: parent
                    visible: !delegate.isFlatCustom
                    opacity: delegate.isCustom ? kcm.customColorValue.a : 1

                    imagePath: "widgets/notes"
                    elementId: delegate.isCustom ? "white-notes" : modelData + "-notes"

                    layer.enabled: delegate.isCustom
                    layer.effect: MultiEffect {
                        colorization: 1.0
                        colorizationColor: kcm.customColorValue
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    visible: delegate.isFlatCustom
                    opacity: kcm.customColorValue.a
                    color: Qt.rgba(kcm.customColorValue.r, kcm.customColorValue.g, kcm.customColorValue.b, 1)
                    radius: Kirigami.Units.cornerRadius
                }

                // Kept as a sibling of the background rather than a child, so
                // that the tint applies to the note graphic alone.
                Column {
                    anchors.centerIn: parent
                    // this isn't a frameSVG, the default SVG margins take up around 7% of the frame size, so we use that
                    width: Math.round(parent.width - thumbnail.width * 0.07) - 2 * Kirigami.Units.smallSpacing
                    spacing: Kirigami.Units.smallSpacing

                    QQC2.Label {
                        id: thumbnailLabel
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter

                        text: delegate.text
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        wrapMode: Text.WordWrap

                        //this is deliberately _NOT_ the theme color as we are over a known bright background
                        //an unknown colour over a known colour is a bad move as you end up with white on yellow
                        color: {
                            const unknown = (kcm.inPanel && modelData === "translucent")
                                || ColorRules.isUnknownBackground(false, delegate.isCustom, kcm.customColorValue.a);
                            const dark = delegate.isCustom
                                ? Kirigami.ColorUtils.brightnessForColor(kcm.customColorValue) === Kirigami.ColorUtils.Dark
                                : (modelData === "black" || modelData === "translucent-light");
                            // The preview shows the automatic color, not the
                            // user's explicit one, so that each tile stays
                            // legible against its own background.
                            return ColorRules.textColor("", unknown, dark, Kirigami.Theme.textColor);
                        }
                    }

                    KQuickControls.ColorButton {
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: delegate.isCustom
                        color: kcm.customColorValue
                        showAlphaChannel: true
                        dialogTitle: i18nc("@title:window", "Choose Note Color")
                        onAccepted: color => {
                            kcm.cfg_customColor = color;
                            // Picking a color always takes effect, even if the
                            // custom tile was not the selected one.
                            kcm.cfg_color = "custom";
                        }
                    }
                }
            }
        }
        onClicked: {
            kcm.cfg_color = modelData
        }
    }
}
