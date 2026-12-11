pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Controls.Basic as Basic
import QtQuick.Layouts

ApplicationWindow {
    id: mainWindow
    visible: !airPodsTrayApp.hideOnStart
    width: 440
    height: 640
    minimumWidth: 400
    minimumHeight: 480
    title: "LibrePods"
    objectName: "mainWindowObject"

    // No system title bar: the app header acts as the title bar
    flags: Qt.Window | Qt.FramelessWindowHint

    // Material 3, following the system light/dark preference
    Material.theme: Material.System
    Material.accent: iosBlue
    Material.primary: Material.Blue
    Material.roundedScale: Material.MediumScale

    readonly property bool darkMode: Material.theme === Material.Dark
    // iOS system colors
    readonly property color iosBlue: darkMode ? "#0A84FF" : "#007AFF"
    readonly property color iosFill: darkMode ? "#2C2C2E" : "#EEEEF3"
    readonly property int rowFontSize: 15
    readonly property color separatorColor: darkMode ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.10)
    readonly property color subtleTextColor: Material.hintTextColor
    readonly property color cardColor: darkMode ? "#1f1f23" : "#ffffff"
    readonly property color pageColor: darkMode ? "#121214" : "#f2f2f7"

    readonly property bool maximized: visibility === Window.Maximized || visibility === Window.FullScreen
    readonly property int cornerRadius: maximized ? 0 : 14
    readonly property int resizeMargin: 6

    color: "transparent"

    background: Rectangle {
        radius: mainWindow.cornerRadius
        color: mainWindow.pageColor
        border.width: mainWindow.maximized ? 0 : 1
        border.color: mainWindow.darkMode ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.14)
    }

    onClosing: mainWindow.visible = false

    function reopen(pageToLoad) {
        if (pageToLoad == "settings")
        {
            if (stackView.depth == 1)
            {
                stackView.push(settingsPage)
            }
        }
        else
        {
            if (stackView.depth > 1)
            {
                stackView.pop()
            }
        }

        if (!mainWindow.visible) {
            mainWindow.visible = true
        }
        raise()
        requestActivate()
    }

    // Rounded surface used to group related controls
    component Card: Pane {
        Layout.fillWidth: true
        padding: 16
        Material.elevation: 0
        Material.roundedScale: Material.MediumScale
        Material.background: mainWindow.cardColor
    }

    // Full-width toggle row inside a card
    component ToggleRow: SwitchDelegate {
        id: toggleRow
        Layout.fillWidth: true
        font.pixelSize: mainWindow.rowFontSize
        background: Rectangle {
            radius: 10
            color: toggleRow.Material.foreground
            opacity: toggleRow.down ? 0.10 : (toggleRow.hovered ? 0.05 : 0)
        }

        // iOS-style switch: green track, white knob that slides (and stretches while pressed)
        indicator: Rectangle {
            id: track
            implicitWidth: 48
            implicitHeight: 29
            x: toggleRow.mirrored ? toggleRow.leftPadding
                                  : toggleRow.width - width - toggleRow.rightPadding
            y: toggleRow.topPadding + (toggleRow.availableHeight - height) / 2
            radius: height / 2
            opacity: toggleRow.enabled ? 1 : 0.5
            color: toggleRow.checked ? "#34C759"
                                     : (mainWindow.darkMode ? "#39393D" : "#E3E3E8")

            Behavior on color { ColorAnimation { duration: 200 } }

            readonly property real knobInset: 2
            readonly property real knobSize: height - 2 * knobInset
            readonly property real knobWidth: knobSize + (toggleRow.down ? 6 : 0)

            // Soft shadow under the knob
            Rectangle {
                x: knob.x
                y: knob.y + 1.5
                width: knob.width
                height: knob.height
                radius: height / 2
                color: "black"
                opacity: 0.18
            }

            Rectangle {
                id: knob
                width: track.knobWidth
                height: track.knobSize
                y: track.knobInset
                x: toggleRow.checked ? track.width - width - track.knobInset : track.knobInset
                radius: height / 2
                color: "white"
                border.width: mainWindow.darkMode ? 0 : 0.5
                border.color: Qt.rgba(0, 0, 0, 0.06)

                Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            }
        }
    }

    // Round title-bar button (minimize / close)
    component WindowButton: AbstractButton {
        id: windowButton
        property bool isClose: false
        implicitWidth: 26
        implicitHeight: 26
        hoverEnabled: true
        focusPolicy: Qt.NoFocus

        background: Rectangle {
            radius: width / 2
            color: windowButton.isClose && windowButton.hovered ? "#FF453A" : mainWindow.Material.foreground
            opacity: windowButton.isClose && windowButton.hovered ? 1
                     : (windowButton.down ? 0.20 : (windowButton.hovered ? 0.14 : 0.08))
        }

        contentItem: Item {
            // Minimize: single bar
            Rectangle {
                visible: !windowButton.isClose
                anchors.centerIn: parent
                width: 10
                height: 1.5
                radius: 1
                color: mainWindow.Material.foreground
            }
            // Close: two crossed bars
            Repeater {
                model: windowButton.isClose ? [45, -45] : []
                Rectangle {
                    required property var modelData
                    anchors.centerIn: parent
                    width: 11
                    height: 1.5
                    radius: 1
                    rotation: modelData
                    color: windowButton.hovered ? "white" : mainWindow.Material.foreground
                }
            }
        }
    }

    component WindowControls: Row {
        spacing: 8
        WindowButton {
            onClicked: mainWindow.showMinimized()
            ToolTip.visible: hovered
            ToolTip.text: "Minimize"
            ToolTip.delay: 600
        }
        WindowButton {
            isClose: true
            onClicked: mainWindow.close()
            ToolTip.visible: hovered
            ToolTip.text: "Close to tray"
            ToolTip.delay: 600
        }
    }

    // Transparent header bar that moves the window when dragged
    component TitleBar: ToolBar {
        // ToolBar defaults to light-on-primary text; use the normal page text color
        Material.background: mainWindow.pageColor
        Material.foreground: mainWindow.Material.foreground
        Material.elevation: 0
        background: Item {
            DragHandler {
                target: null
                onActiveChanged: if (active) mainWindow.startSystemMove()
            }
            TapHandler {
                onDoubleTapped: mainWindow.maximized ? mainWindow.showNormal() : mainWindow.showMaximized()
            }
        }
    }

    // Invisible strip along an edge/corner for resizing the frameless window
    component ResizeEdge: MouseArea {
        property int edges: 0
        z: 1000
        visible: !mainWindow.maximized
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        onPressed: mainWindow.startSystemResize(edges)
    }

    // Small all-caps heading above a card
    component SectionLabel: Label {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.topMargin: 8
        font.pixelSize: 12
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 0.4
        color: mainWindow.subtleTextColor
    }

    // ---- iOS-style building blocks ----------------------------------------

    // Hairline between rows of a grouped card (inset like iOS)
    component RowSeparator: Rectangle {
        Layout.fillWidth: true
        Layout.leftMargin: 16
        Layout.preferredHeight: 1
        color: mainWindow.separatorColor
    }

    // Hover/press highlight shared by tappable rows
    component RowHighlight: Rectangle {
        property Item control
        radius: 10
        color: mainWindow.Material.foreground
        opacity: control && control.down ? 0.10 : (control && control.hovered ? 0.05 : 0)
    }

    // Row with a label, the current value and ⌃⌄ chevrons; opens a pop-up menu (iOS pull-down)
    component PickerRow: ItemDelegate {
        id: pickerRow
        property string label
        property var model: []
        property int currentIndex: 0
        signal picked(int index)

        Layout.fillWidth: true
        implicitHeight: 48
        leftPadding: 16
        rightPadding: 14
        font.pixelSize: mainWindow.rowFontSize
        background: RowHighlight { control: pickerRow }

        contentItem: RowLayout {
            spacing: 6
            Label {
                Layout.fillWidth: true
                text: pickerRow.label
                font: pickerRow.font
                elide: Text.ElideRight
            }
            Label {
                text: pickerRow.model[pickerRow.currentIndex] ?? ""
                font: pickerRow.font
                color: mainWindow.subtleTextColor
            }
            Canvas {
                id: chevrons
                Layout.preferredWidth: 9
                Layout.preferredHeight: 14
                property color strokeColor: mainWindow.subtleTextColor
                onStrokeColorChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    ctx.strokeStyle = strokeColor;
                    ctx.lineWidth = 1.6;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(1.5, 5); ctx.lineTo(4.5, 2); ctx.lineTo(7.5, 5);
                    ctx.moveTo(1.5, 9); ctx.lineTo(4.5, 12); ctx.lineTo(7.5, 9);
                    ctx.stroke();
                }
            }
        }

        onClicked: pickerMenu.popup(pickerRow, pickerRow.width - pickerMenu.width - 8, pickerRow.height - 6)

        Menu {
            id: pickerMenu
            Instantiator {
                model: pickerRow.model
                delegate: MenuItem {
                    id: pickerItem
                    required property int index
                    required property string modelData
                    text: modelData
                    leftPadding: 36
                    indicator: Label {
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: "\u2713"
                        visible: pickerItem.index === pickerRow.currentIndex
                        color: mainWindow.iosBlue
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                    }
                    contentItem: Label {
                        text: pickerItem.text
                        verticalAlignment: Text.AlignVCenter
                    }
                    onTriggered: pickerRow.picked(index)
                }
                onObjectAdded: (index, object) => pickerMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => pickerMenu.removeItem(object)
            }
        }
    }

    // One half of the iOS stepper
    component StepButton: AbstractButton {
        id: stepButton
        property string glyph
        width: 46
        height: parent ? parent.height : 32
        focusPolicy: Qt.NoFocus
        contentItem: Text {
            text: stepButton.glyph
            color: mainWindow.Material.foreground
            opacity: stepButton.enabled ? 1 : 0.3
            font.pixelSize: 20
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: 8
            color: mainWindow.Material.foreground
            opacity: stepButton.down ? 0.12 : 0
        }
    }

    // Label + value + iOS "− | +" stepper
    component StepperRow: Item {
        id: stepperRow
        property string label
        property int value: 0
        property int from: 0
        property int to: 10
        signal stepped(int newValue)

        Layout.fillWidth: true
        implicitHeight: 48

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 12
            spacing: 12

            Label {
                Layout.fillWidth: true
                text: stepperRow.label
                font.pixelSize: mainWindow.rowFontSize
                elide: Text.ElideRight
            }
            Label {
                text: stepperRow.value
                font.pixelSize: mainWindow.rowFontSize
                color: mainWindow.subtleTextColor
            }
            Rectangle {
                implicitWidth: 93
                implicitHeight: 32
                radius: 8
                color: mainWindow.iosFill

                Row {
                    anchors.fill: parent
                    StepButton {
                        glyph: "\u2212"
                        enabled: stepperRow.value > stepperRow.from
                        onClicked: stepperRow.stepped(stepperRow.value - 1)
                    }
                    Rectangle {
                        width: 1
                        height: 18
                        anchors.verticalCenter: parent.verticalCenter
                        color: mainWindow.separatorColor
                    }
                    StepButton {
                        glyph: "+"
                        enabled: stepperRow.value < stepperRow.to
                        onClicked: stepperRow.stepped(stepperRow.value + 1)
                    }
                }
            }
        }
    }

    // Borderless rounded text field
    component IosTextField: Basic.TextField {
        id: iosField
        Layout.fillWidth: true
        implicitHeight: 36
        leftPadding: 12
        rightPadding: 12
        topPadding: 0
        bottomPadding: 0
        verticalAlignment: TextInput.AlignVCenter
        selectByMouse: true
        font.pixelSize: 15
        color: mainWindow.Material.foreground
        placeholderTextColor: mainWindow.subtleTextColor
        selectionColor: mainWindow.iosBlue
        selectedTextColor: "white"
        background: Rectangle {
            radius: 10
            color: mainWindow.iosFill
            border.width: iosField.activeFocus ? 1.5 : 0
            border.color: mainWindow.iosBlue
        }
    }

    // Capsule button: filled (primary) or tinted (secondary)
    component IosButton: Basic.Button {
        id: iosButton
        property bool filled: true
        implicitHeight: 34
        leftPadding: 16
        rightPadding: 16
        font.pixelSize: 14
        font.weight: Font.DemiBold
        opacity: enabled ? (down ? 0.7 : 1) : 0.4
        contentItem: Text {
            text: iosButton.text
            font: iosButton.font
            color: iosButton.filled ? "white" : mainWindow.iosBlue
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: height / 2
            color: iosButton.filled ? mainWindow.iosBlue
                                    : Qt.rgba(mainWindow.iosBlue.r, mainWindow.iosBlue.g, mainWindow.iosBlue.b, 0.15)
        }
    }

    // Tappable row with blue text, like iOS action rows
    component ActionRow: ItemDelegate {
        id: actionRow
        Layout.fillWidth: true
        implicitHeight: 48
        leftPadding: 16
        rightPadding: 16
        background: RowHighlight { control: actionRow }
        contentItem: Label {
            text: actionRow.text
            font.pixelSize: mainWindow.rowFontSize
            color: mainWindow.iosBlue
            verticalAlignment: Text.AlignVCenter
        }
    }

    // Label + text field + button on one row
    component FieldRow: RowLayout {
        property alias label: fieldRowLabel.text
        Layout.fillWidth: true
        Layout.leftMargin: 16
        Layout.rightMargin: 12
        Layout.topMargin: 8
        Layout.bottomMargin: 8
        spacing: 8
        Label {
            id: fieldRowLabel
            Layout.preferredWidth: 86
            font.pixelSize: mainWindow.rowFontSize
        }
    }

    // Mouse area for handling back/forward navigation
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.BackButton | Qt.ForwardButton
        onClicked: (mouse) => {
            if (mouse.button === Qt.BackButton && stackView.depth > 1) {
                stackView.pop()
            } else if (mouse.button === Qt.ForwardButton) {
                console.log("Forward button pressed")
            }
        }
    }

    StackView {
        id: stackView
        anchors.fill: parent
        anchors.margins: mainWindow.maximized ? 0 : 1
        initialItem: mainPage
    }

    // Resize handles (edges and corners)
    ResizeEdge { edges: Qt.LeftEdge;   cursorShape: Qt.SizeHorCursor; anchors { left: parent.left; top: parent.top; bottom: parent.bottom } width: mainWindow.resizeMargin }
    ResizeEdge { edges: Qt.RightEdge;  cursorShape: Qt.SizeHorCursor; anchors { right: parent.right; top: parent.top; bottom: parent.bottom } width: mainWindow.resizeMargin }
    ResizeEdge { edges: Qt.TopEdge;    cursorShape: Qt.SizeVerCursor; anchors { left: parent.left; right: parent.right; top: parent.top } height: mainWindow.resizeMargin }
    ResizeEdge { edges: Qt.BottomEdge; cursorShape: Qt.SizeVerCursor; anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: mainWindow.resizeMargin }
    ResizeEdge { edges: Qt.TopEdge | Qt.LeftEdge;     cursorShape: Qt.SizeFDiagCursor; anchors { left: parent.left; top: parent.top } width: 14; height: 14 }
    ResizeEdge { edges: Qt.TopEdge | Qt.RightEdge;    cursorShape: Qt.SizeBDiagCursor; anchors { right: parent.right; top: parent.top } width: 14; height: 14 }
    ResizeEdge { edges: Qt.BottomEdge | Qt.LeftEdge;  cursorShape: Qt.SizeBDiagCursor; anchors { left: parent.left; bottom: parent.bottom } width: 14; height: 14 }
    ResizeEdge { edges: Qt.BottomEdge | Qt.RightEdge; cursorShape: Qt.SizeFDiagCursor; anchors { right: parent.right; bottom: parent.bottom } width: 14; height: 14 }

    FontLoader {
        id: iconFont
        source: "qrc:/icons/assets/fonts/SF-Symbols-6.ttf"
    }

    Component {
        id: mainPage
        Page {
            background: Rectangle { color: mainWindow.pageColor; radius: mainWindow.cornerRadius }

            header: TitleBar {
                topPadding: 12
                bottomPadding: 4

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 14
                    spacing: 6

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Label {
                            Layout.fillWidth: true
                            text: airPodsTrayApp.airpodsConnected && airPodsTrayApp.deviceInfo.deviceName !== ""
                                  ? airPodsTrayApp.deviceInfo.deviceName
                                  : "LibrePods"
                            font.pixelSize: 22
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }

                        RowLayout {
                            spacing: 6

                            Rectangle {
                                width: 8
                                height: 8
                                radius: 4
                                color: airPodsTrayApp.airpodsConnected ? "#30D158" : "#FF453A"
                            }

                            Label {
                                text: airPodsTrayApp.airpodsConnected ? "Connected" : "Not connected"
                                font.pixelSize: 13
                                color: mainWindow.subtleTextColor
                            }
                        }
                    }

                    ToolButton {
                        font.family: iconFont.name
                        font.pixelSize: 18
                        text: "菱"
                        onClicked: stackView.push(settingsPage)
                        ToolTip.visible: hovered
                        ToolTip.text: "Settings"
                        ToolTip.delay: 500
                        // Plain icon (highlight on hover only) so it isn't mistaken for a window button
                        background: Rectangle {
                            implicitWidth: 36; implicitHeight: 36
                            radius: 8
                            color: mainWindow.Material.foreground
                            opacity: parent.down ? 0.12 : (parent.hovered ? 0.07 : 0)
                        }
                    }

                    // Divider between app actions and window controls
                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 20
                        Layout.leftMargin: 6
                        Layout.rightMargin: 6
                        Layout.alignment: Qt.AlignVCenter
                        color: mainWindow.Material.foreground
                        opacity: 0.15
                    }

                    WindowControls { Layout.alignment: Qt.AlignVCenter }
                }
            }

            ScrollView {
                id: mainScroll
                anchors.fill: parent
                contentWidth: availableWidth

                ColumnLayout {
                    width: mainScroll.availableWidth
                    spacing: 12

                    Item { Layout.preferredHeight: 4 }

                    // Battery
                    Card {
                        Layout.leftMargin: 16
                        Layout.rightMargin: 16

                        RowLayout {
                            anchors.fill: parent
                            spacing: 8

                            Item { Layout.fillWidth: true }

                            PodColumn {
                                visible: airPodsTrayApp.deviceInfo.battery.leftPodAvailable
                                inEar: airPodsTrayApp.deviceInfo.leftPodInEar
                                iconSource: "qrc:/icons/assets/" + airPodsTrayApp.deviceInfo.podIcon
                                batteryLevel: airPodsTrayApp.deviceInfo.battery.leftPodLevel
                                isCharging: airPodsTrayApp.deviceInfo.battery.leftPodCharging
                                indicator: "L"
                            }

                            PodColumn {
                                visible: airPodsTrayApp.deviceInfo.battery.rightPodAvailable
                                inEar: airPodsTrayApp.deviceInfo.rightPodInEar
                                iconSource: "qrc:/icons/assets/" + airPodsTrayApp.deviceInfo.podIcon
                                batteryLevel: airPodsTrayApp.deviceInfo.battery.rightPodLevel
                                isCharging: airPodsTrayApp.deviceInfo.battery.rightPodCharging
                                indicator: "R"
                            }

                            PodColumn {
                                visible: airPodsTrayApp.deviceInfo.battery.caseAvailable
                                inEar: true
                                iconSource: "qrc:/icons/assets/" + airPodsTrayApp.deviceInfo.caseIcon
                                batteryLevel: airPodsTrayApp.deviceInfo.battery.caseLevel
                                isCharging: airPodsTrayApp.deviceInfo.battery.caseCharging
                            }

                            Label {
                                visible: !airPodsTrayApp.deviceInfo.battery.leftPodAvailable
                                         && !airPodsTrayApp.deviceInfo.battery.rightPodAvailable
                                         && !airPodsTrayApp.deviceInfo.battery.caseAvailable
                                Layout.topMargin: 24
                                Layout.bottomMargin: 24
                                text: "No battery information"
                                color: mainWindow.subtleTextColor
                            }

                            Item { Layout.fillWidth: true }
                        }
                    }

                    // Noise control
                    SectionLabel {
                        visible: airPodsTrayApp.airpodsConnected
                        Layout.leftMargin: 20
                        text: "Noise Control"
                    }

                    Card {
                        visible: airPodsTrayApp.airpodsConnected
                        Layout.leftMargin: 16
                        Layout.rightMargin: 16

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 12

                            SegmentedControl {
                                Layout.fillWidth: true
                                model: ["Off", "ANC", "Transparency", "Adaptive"]
                                currentIndex: airPodsTrayApp.deviceInfo.noiseControlMode
                                onCurrentIndexChanged: airPodsTrayApp.setNoiseControlModeInt(currentIndex)
                            }

                            ColumnLayout {
                                visible: airPodsTrayApp.deviceInfo.adaptiveModeActive
                                Layout.fillWidth: true
                                spacing: 0

                                RowLayout {
                                    Layout.fillWidth: true
                                    Label {
                                        Layout.fillWidth: true
                                        text: "Adaptive noise level"
                                    }
                                    Label {
                                        text: Math.round(adaptiveSlider.value)
                                        color: mainWindow.subtleTextColor
                                    }
                                }

                                Slider {
                                    id: adaptiveSlider
                                    Layout.fillWidth: true
                                    from: 0
                                    to: 100
                                    stepSize: 1
                                    value: airPodsTrayApp.deviceInfo.adaptiveNoiseLevel

                                    Timer {
                                        id: debounceTimer
                                        interval: 500
                                        onTriggered: if (!adaptiveSlider.pressed) airPodsTrayApp.setAdaptiveNoiseLevel(adaptiveSlider.value)
                                    }

                                    onPressedChanged: if (!pressed) airPodsTrayApp.setAdaptiveNoiseLevel(value)
                                    onValueChanged: if (pressed) debounceTimer.restart()
                                }
                            }
                        }
                    }

                    // Features
                    SectionLabel {
                        visible: airPodsTrayApp.airpodsConnected
                        Layout.leftMargin: 20
                        text: "Features"
                    }

                    Card {
                        visible: airPodsTrayApp.airpodsConnected
                        Layout.leftMargin: 16
                        Layout.rightMargin: 16
                        padding: 4

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 0

                            ToggleRow {
                                Layout.fillWidth: true
                                text: "Conversational Awareness"
                                checked: airPodsTrayApp.deviceInfo.conversationalAwareness
                                onCheckedChanged: airPodsTrayApp.setConversationalAwareness(checked)
                            }

                            RowSeparator {}

                            ToggleRow {
                                Layout.fillWidth: true
                                text: "Hearing Aid"
                                checked: airPodsTrayApp.deviceInfo.hearingAidEnabled
                                onCheckedChanged: airPodsTrayApp.setHearingAidEnabled(checked)
                            }
                        }
                    }

                    Item { Layout.preferredHeight: 12 }
                }
            }
        }
    }

    Component {
        id: settingsPage
        Page {
            id: settingsPageItem
            title: "Settings"
            background: Rectangle { color: mainWindow.pageColor; radius: mainWindow.cornerRadius }

            header: TitleBar {
                topPadding: 8

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 4
                    anchors.rightMargin: 14
                    spacing: 4

                    ToolButton {
                        font.family: iconFont.name
                        font.pixelSize: 18
                        text: "" // U+ECB1
                        onClicked: stackView.pop()
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Settings"
                        font.pixelSize: 22
                        font.weight: Font.DemiBold
                    }

                    WindowControls { Layout.alignment: Qt.AlignVCenter }
                }
            }

            ScrollView {
                id: settingsScroll
                anchors.fill: parent
                contentWidth: availableWidth

                ColumnLayout {
                    width: settingsScroll.availableWidth
                    spacing: 8

                    // Playback
                    SectionLabel { Layout.leftMargin: 20; text: "Playback" }

                    Card {
                        Layout.leftMargin: 16
                        Layout.rightMargin: 16
                        padding: 4

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 0

                            PickerRow {
                                label: "Pause when removed"
                                model: ["One Removed", "Both Removed", "Never"]
                                currentIndex: airPodsTrayApp.earDetectionBehavior
                                onPicked: (index) => airPodsTrayApp.earDetectionBehavior = index
                            }
                        }
                    }

                    // General
                    SectionLabel { Layout.leftMargin: 20; text: "General" }

                    Card {
                        Layout.leftMargin: 16
                        Layout.rightMargin: 16
                        padding: 4

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 0

                            ToggleRow {
                                Layout.fillWidth: true
                                text: "Auto-start on login"
                                checked: airPodsTrayApp.autoStartManager.autoStartEnabled
                                onCheckedChanged: airPodsTrayApp.autoStartManager.autoStartEnabled = checked
                            }

                            RowSeparator {}

                            ToggleRow {
                                Layout.fillWidth: true
                                text: "System notifications"
                                checked: airPodsTrayApp.notificationsEnabled
                                onCheckedChanged: airPodsTrayApp.notificationsEnabled = checked
                            }

                            RowSeparator {}

                            ToggleRow {
                                Layout.fillWidth: true
                                text: "Cross-device connectivity with Android"
                                checked: airPodsTrayApp.crossDeviceEnabled
                                onCheckedChanged: {
                                    airPodsTrayApp.setCrossDeviceEnabled(checked)
                                }
                            }
                        }
                    }

                    // Device (only when connected)
                    SectionLabel {
                        visible: airPodsTrayApp.airpodsConnected
                        Layout.leftMargin: 20
                        text: "Device"
                    }

                    Card {
                        visible: airPodsTrayApp.airpodsConnected
                        Layout.leftMargin: 16
                        Layout.rightMargin: 16
                        padding: 4

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 0

                            ToggleRow {
                                Layout.fillWidth: true
                                text: "One bud ANC mode"
                                checked: airPodsTrayApp.deviceInfo.oneBudANCMode
                                onCheckedChanged: airPodsTrayApp.deviceInfo.oneBudANCMode = checked

                                ToolTip.visible: hovered
                                ToolTip.text: "Enable ANC when using one AirPod\n(More noise reduction, but uses more battery)"
                                ToolTip.delay: 500
                            }

                            RowSeparator {}

                            FieldRow {
                                label: "Name"

                                IosTextField {
                                    id: newNameField
                                    placeholderText: airPodsTrayApp.deviceInfo.deviceName
                                    maximumLength: 32
                                }

                                IosButton {
                                    text: "Rename"
                                    enabled: newNameField.text.length > 0
                                    onClicked: airPodsTrayApp.renameAirPods(newNameField.text)
                                }
                            }

                            RowSeparator {}

                            FieldRow {
                                label: "Phone MAC"

                                IosTextField {
                                    id: newPhoneMacField
                                    placeholderText: (PHONE_MAC_ADDRESS !== "" ? PHONE_MAC_ADDRESS : "00:00:00:00:00:00")
                                    maximumLength: 32
                                }

                                IosButton {
                                    text: "Change"
                                    filled: false
                                    enabled: newPhoneMacField.text.length > 0
                                    onClicked: airPodsTrayApp.setPhoneMac(newPhoneMacField.text)
                                }
                            }
                        }
                    }

                    // Advanced
                    SectionLabel { Layout.leftMargin: 20; text: "Advanced" }

                    Card {
                        Layout.leftMargin: 16
                        Layout.rightMargin: 16
                        padding: 4

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 0

                            StepperRow {
                                label: "Bluetooth retry attempts"
                                from: 1
                                to: 10
                                value: airPodsTrayApp.retryAttempts
                                onStepped: (newValue) => airPodsTrayApp.retryAttempts = newValue
                            }

                            RowSeparator {}

                            ActionRow {
                                text: "Show Magic Cloud Keys QR"
                                onClicked: keysQrDialog.show()
                            }
                        }
                    }

                    Item { Layout.preferredHeight: 12 }

                    KeysQRDialog {
                        id: keysQrDialog
                        encKey: airPodsTrayApp.deviceInfo.magicAccEncKey
                        irk: airPodsTrayApp.deviceInfo.magicAccIRK
                    }
                }
            }
        }
    }
}
