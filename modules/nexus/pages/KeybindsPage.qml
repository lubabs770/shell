pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common

PageBase {
    id: root

    property string search: ""

    // Id of the bind whose key combo is being edited ("" if none). A string, not
    // the bind object, since bind objects lose identity crossing the var boundary.
    property string editingId: ""

    function matches(bind: var): bool {
        if (!search)
            return true;
        const q = search.toLowerCase();
        return bind.action.toLowerCase().includes(q) || bind.keys.toLowerCase().includes(q);
    }

    function filtered(binds: var): var {
        return binds.filter(b => root.matches(b));
    }

    title: qsTr("Keyboard shortcuts")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SearchBar {
            id: searchField

            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.small

            placeholderText: qsTr("Search shortcuts")
            placeholderTextColor: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.body.large

            bg.color: Colours.tPalette.m3surfaceContainerLowest
            bg.border.color: Colours.palette.m3outlineVariant
            searchIcon.fontStyle: Tokens.font.icon.medium
            searchIcon.anchors.leftMargin: Tokens.padding.largeIncreased
            clearIcon.font: Tokens.font.icon.medium
            clearIcon.padding: Tokens.padding.extraSmall

            Behavior on bg.border.color {
                CAnim {}
            }

            onTextChanged: root.search = text
        }

        Repeater {
            model: Keybinds.groups

            ColumnLayout {
                id: section

                required property var modelData
                required property int index

                readonly property var shown: root.filtered(modelData.binds)

                Layout.fillWidth: true
                spacing: Tokens.spacing.extraSmall / 2
                visible: shown.length > 0

                SectionHeader {
                    first: section.index === 0
                    text: section.modelData.category
                }

                Repeater {
                    model: section.shown

                    ConnectedRect {
                        id: row

                        required property var modelData
                        required property int index

                        Layout.fillWidth: true
                        first: index === 0
                        last: index === section.shown.length - 1
                        implicitHeight: rowLayout.implicitHeight + rowLayout.anchors.margins * 2

                        HoverHandler {
                            id: rowHover
                        }

                        RowLayout {
                            id: rowLayout

                            readonly property bool editing: root.editingId !== "" && root.editingId === row.modelData.id
                            readonly property bool editable: !!row.modelData.edit

                            function submit(): void {
                                const v = editField.text.trim();
                                if (v)
                                    Keybinds.setBind(row.modelData.edit, v);
                                root.editingId = "";
                            }

                            anchors.fill: parent
                            anchors.margins: Tokens.padding.medium
                            anchors.leftMargin: Tokens.padding.largeIncreased
                            anchors.rightMargin: Tokens.padding.largeIncreased
                            spacing: Tokens.spacing.medium

                            StyledText {
                                Layout.fillWidth: !rowLayout.editing
                                text: row.modelData.action
                                font: Tokens.font.body.small
                                elide: Text.ElideRight
                            }

                            Row {
                                visible: !rowLayout.editing
                                Layout.alignment: Qt.AlignVCenter
                                spacing: Tokens.spacing.small / 2

                                Repeater {
                                    model: row.modelData.keys.split(" + ")

                                    StyledRect {
                                        id: chip

                                        required property string modelData

                                        implicitWidth: Math.max(implicitHeight, chipLabel.implicitWidth + Tokens.padding.small * 2)
                                        implicitHeight: chipLabel.implicitHeight + Tokens.padding.extraSmall * 2

                                        radius: Tokens.rounding.small
                                        color: Colours.palette.m3surfaceContainerHighest
                                        border.color: Colours.palette.m3outlineVariant

                                        StyledText {
                                            id: chipLabel

                                            anchors.centerIn: parent
                                            text: chip.modelData
                                            color: Colours.palette.m3onSurface
                                            font: Tokens.font.label.medium
                                        }
                                    }
                                }
                            }

                            StyledTextField {
                                id: editField

                                visible: rowLayout.editing
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter

                                font: Tokens.font.body.small
                                placeholderText: qsTr("e.g. SUPER + T")

                                // Prefill with the current combo in real Hyprland
                                // syntax and focus when this row enters editing.
                                onVisibleChanged: {
                                    if (visible) {
                                        text = row.modelData.rawKeys ?? "";
                                        selectAll();
                                        forceActiveFocus();
                                    }
                                }
                                onAccepted: rowLayout.submit()
                                Keys.onEscapePressed: root.editingId = ""
                            }

                            IconButton {
                                // Not editing: pencil (revealed on hover). Editing:
                                // check to save. Space is always reserved so the
                                // keycaps don't shift.
                                visible: rowLayout.editable
                                opacity: rowLayout.editing || rowHover.hovered ? 1 : 0
                                enabled: rowLayout.editing || rowHover.hovered
                                Layout.alignment: Qt.AlignVCenter
                                icon: rowLayout.editing ? "check" : "edit"
                                font: Tokens.font.icon.small
                                type: IconButton.Text
                                isRound: true
                                onClicked: {
                                    if (rowLayout.editing)
                                        rowLayout.submit();
                                    else
                                        root.editingId = row.modelData.id;
                                }

                                Behavior on opacity {
                                    Anim {}
                                }
                            }

                            IconButton {
                                visible: rowLayout.editing
                                Layout.alignment: Qt.AlignVCenter
                                icon: "close"
                                font: Tokens.font.icon.small
                                type: IconButton.Text
                                isRound: true
                                onClicked: root.editingId = ""
                            }
                        }
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.padding.extraLarge * 2
            spacing: Tokens.padding.extraSmall
            visible: Keybinds.ready ? root.search.length > 0 && !Keybinds.groups.some(g => root.filtered(g.binds).length > 0) : true

            MaterialIcon {
                Layout.alignment: Qt.AlignHCenter
                text: Keybinds.ready ? "search_off" : "keyboard"
                color: Colours.palette.m3outlineVariant
                fontStyle: Tokens.font.icon.extraLarge
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: Keybinds.ready ? qsTr("No matching shortcuts") : qsTr("Loading shortcuts…")
                color: Colours.palette.m3outlineVariant
                font: Tokens.font.title.small
            }

            StyledText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                visible: !Keybinds.ready
                text: qsTr("Reading your Hyprland keybinds")
                color: Colours.palette.m3outlineVariant
                font: Tokens.font.body.small
            }
        }
    }
}
