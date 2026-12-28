import QtQuick

// The big on/off switch in the header.
Item {
    id: root

    property bool on: false
    property color accent: "#2dd4ec"
    signal toggled()

    implicitWidth: 76
    implicitHeight: 40

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Qt.rgba(1, 1, 1, 0.08)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)
    }

    // The colored track fades in on top of the grey one.
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        opacity: root.on ? 1 : 0
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.darker(root.accent, 1.08) }
            GradientStop { position: 1; color: Qt.lighter(root.accent, 1.12) }
        }
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.2)

        Behavior on opacity { NumberAnimation { duration: 180 } }
    }

    Rectangle {
        id: knob
        width: parent.height - 8
        height: width
        radius: width / 2
        y: 4
        x: root.on ? root.width - width - 4 : 4
        color: root.on ? "#ffffff" : "#c3cdd6"

        Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 180 } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
