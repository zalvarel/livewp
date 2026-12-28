import QtQuick
import Quickshell.Widgets

// One wallpaper in the grid: thumbnail, badges and name.
Item {
    id: root

    property string name
    property string key        // "F1" .. "F12", or empty
    property string thumb      // path of the thumbnail, empty while it is made
    property bool active       // the current wallpaper
    property bool selected     // picked with the arrow keys
    property bool live: true   // live wallpaper is on
    property color accent
    property string activeText
    property string liveText
    signal clicked()

    readonly property bool hovered: mouse.containsMouse

    Item {
        id: frame
        width: parent.width
        height: Math.round(width * 9 / 16)

        ClippingRectangle {
            id: clip
            anchors.fill: parent
            radius: 14
            color: Qt.rgba(1, 1, 1, 0.05)

            // Shown until the thumbnail is ready.
            Rectangle {
                anchors.fill: parent
                visible: image.status !== Image.Ready
                gradient: Gradient {
                    GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.07) }
                    GradientStop { position: 1; color: Qt.rgba(1, 1, 1, 0.02) }
                }
                SequentialAnimation on opacity {
                    running: parent.visible
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.45; duration: 700; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
                }
            }

            Image {
                id: image
                anchors.fill: parent
                source: root.thumb ? "file://" + root.thumb : ""
                sourceSize.width: 480
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                smooth: true
                scale: root.hovered && root.live ? 1.04 : 1
                opacity: status !== Image.Ready ? 0 : (root.live ? 1 : 0.55)

                Behavior on opacity { NumberAnimation { duration: 220 } }
                Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            }

            // Live wallpaper is off: dim every thumbnail.
            Rectangle {
                anchors.fill: parent
                color: "#0a1620"
                opacity: root.live ? 0 : 0.35
                Behavior on opacity { NumberAnimation { duration: 200 } }
            }

            // A soft shade at the top keeps the badges readable.
            Rectangle {
                width: parent.width
                height: 44
                gradient: Gradient {
                    GradientStop { position: 0; color: Qt.rgba(0, 0, 0, 0.28) }
                    GradientStop { position: 1; color: "transparent" }
                }
            }
        }

        // Border: cyan for the current wallpaper, light for the selection.
        Rectangle {
            anchors.fill: parent
            anchors.margins: root.active ? -1 : 0
            radius: clip.radius + (root.active ? 1 : 0)
            color: "transparent"
            border.width: root.active ? 2.5 : (root.selected ? 2 : 1)
            border.color: root.active
                ? (root.live ? root.accent : Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.45))
                : root.selected ? Qt.rgba(1, 1, 1, 0.7)
                : root.hovered ? Qt.rgba(1, 1, 1, 0.28)
                : Qt.rgba(1, 1, 1, 0.08)

            Behavior on border.color { ColorAnimation { duration: 140 } }
        }

        // Shortcut badge, top left.
        Rectangle {
            visible: root.key !== ""
            x: 10
            y: 10
            width: keyText.implicitWidth + 16
            height: 24
            radius: 8
            color: Qt.rgba(0.04, 0.08, 0.12, 0.72)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.1)

            Text {
                id: keyText
                anchors.centerIn: parent
                text: root.key
                color: root.live ? "#f2f7fa" : "#b6c3cd"
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }
        }

        // "Active" badge, top right.
        Rectangle {
            visible: root.active
            anchors.right: parent.right
            anchors.rightMargin: 10
            y: 10
            width: activeRow.implicitWidth + 18
            height: 24
            radius: 12
            color: root.live ? root.accent : Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.32)

            Row {
                id: activeRow
                anchors.centerIn: parent
                spacing: 5

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 7
                    height: 7
                    radius: 3.5
                    color: root.live ? "#ffffff" : "#c3cdd6"
                }
                Text {
                    text: root.activeText
                    color: root.live ? "#ffffff" : "#c3cdd6"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
            }
        }

        // Live wallpaper is off: "Live" in the middle.
        Row {
            anchors.centerIn: parent
            spacing: 7
            opacity: root.live ? 0 : (root.hovered || root.selected ? 1 : 0.88)
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 200 } }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 20
                height: 20
                radius: 10
                color: "transparent"
                border.width: 2
                border.color: "#ffffff"

                // Play triangle.
                Canvas {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: 1
                    width: 8
                    height: 9
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.fillStyle = "#ffffff";
                        ctx.beginPath();
                        ctx.moveTo(0, 0);
                        ctx.lineTo(width, height / 2);
                        ctx.lineTo(0, height);
                        ctx.closePath();
                        ctx.fill();
                    }
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.liveText
                color: "#ffffff"
                font.pixelSize: 17
                font.weight: Font.DemiBold
                style: Text.Raised
                styleColor: Qt.rgba(0, 0, 0, 0.25)
            }
        }
    }

    Text {
        anchors.top: frame.bottom
        anchors.topMargin: 8
        width: parent.width
        leftPadding: 4
        rightPadding: 4
        text: root.name
        elide: Text.ElideRight
        color: root.live ? "#eef4f8" : "#9aabb8"
        font.pixelSize: 15
        font.weight: root.active ? Font.DemiBold : Font.Medium
        Behavior on color { ColorAnimation { duration: 200 } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
