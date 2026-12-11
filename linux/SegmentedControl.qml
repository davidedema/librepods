pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material

Control {
    id: root

    // Properties
    property var model: ["Option 1", "Option 2"] // Default model
    property int currentIndex: 0

    // Colors from the Material theme
    readonly property bool darkMode: Material.theme === Material.Dark
    readonly property color backgroundColor: darkMode ? "#2c2c30" : "#e9e9ee"
    readonly property color selectedColor: Material.accent
    readonly property color textColor: Material.foreground
    readonly property color selectedTextColor: "white"

    // Internal properties
    padding: 4
    implicitWidth: 320
    implicitHeight: 40
    font.pixelSize: 13

    // Set focus policy to enable keyboard navigation
    focusPolicy: Qt.StrongFocus
    activeFocusOnTab: true

    // Styling
    background: Rectangle {
        radius: height / 2
        color: root.backgroundColor
        border.width: root.activeFocus ? 2 : 0
        border.color: root.selectedColor
    }

    contentItem: Item {
        // Sliding selection pill
        Rectangle {
            id: selectionPill
            readonly property real segmentWidth: parent.width / Math.max(1, root.model.length)
            x: segmentWidth * root.currentIndex
            width: segmentWidth
            height: parent.height
            radius: height / 2
            color: root.selectedColor
            visible: root.currentIndex >= 0 && root.currentIndex < root.model.length

            Behavior on x {
                NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
            }
        }

        Row {
            anchors.fill: parent

            Repeater {
                model: root.model

                delegate: AbstractButton {
                    id: segmentButton
                    required property int index
                    required property string modelData
                    text: modelData
                    width: selectionPill.segmentWidth
                    height: parent.height
                    focusPolicy: Qt.NoFocus // Let the root control handle focus
                    font: root.font
                    hoverEnabled: true

                    contentItem: Text {
                        text: segmentButton.text
                        font.pixelSize: segmentButton.font.pixelSize
                        font.weight: root.currentIndex === segmentButton.index ? Font.DemiBold : Font.Normal
                        color: root.currentIndex === segmentButton.index ? root.selectedTextColor : root.textColor
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 4
                        rightPadding: 4
                        elide: Text.ElideRight

                        Behavior on color {
                            ColorAnimation { duration: 150 }
                        }
                    }

                    background: Rectangle {
                        radius: height / 2
                        color: root.textColor
                        opacity: segmentButton.hovered && root.currentIndex !== segmentButton.index ? 0.06 : 0
                    }

                    onClicked: {
                        if (root.currentIndex !== index) {
                            root.currentIndex = index;
                        }
                    }
                }
            }
        }
    }

    // Handle key events for navigation
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Left) {
            if (root.currentIndex > 0) {
                root.currentIndex--;
                event.accepted = true;
            }
        } else if (event.key === Qt.Key_Right) {
            if (root.currentIndex < root.model.length - 1) {
                root.currentIndex++;
                event.accepted = true;
            }
        } else if (event.key === Qt.Key_Home) {
            root.currentIndex = 0;
            event.accepted = true;
        } else if (event.key === Qt.Key_End) {
            root.currentIndex = root.model.length - 1;
            event.accepted = true;
        } else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
            const index = event.key - Qt.Key_1;
            if (index < root.model.length) {
                root.currentIndex = index;
                event.accepted = true;
            }
        }
    }
}
