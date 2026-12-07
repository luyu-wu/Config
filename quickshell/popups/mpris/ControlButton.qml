import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import "../.."

Item {
    id: root

    // "previous" | "play" | "pause" | "next"
    property string icon: "play"
    property real size: 32
    property bool active: false
    property color color: v.textColor
    property color activeColor: v.accentColor

    signal activated

    Variables { id: v }

    Layout.preferredWidth: size
    Layout.preferredHeight: size

    implicitWidth: size
    implicitHeight: size

    readonly property string iconPath: {
        switch (root.icon) {
        case "previous":
            return "M 5 5 L 8 5 L 8 19 L 5 19 Z M 19 5 L 9 12 L 19 19 Z";
        case "pause":
            return "M 6 5 L 10 5 L 10 19 L 6 19 Z M 14 5 L 18 5 L 18 19 L 14 19 Z";
        case "next":
            return "M 19 5 L 16 5 L 16 19 L 19 19 Z M 5 5 L 15 12 L 5 19 Z";
        default: // play
            return "M 7 5 L 20 12 L 7 19 Z";
        }
    }

    // Hover highlight
    Rectangle {
        anchors.centerIn: parent
        width: root.size * 0.9
        height: root.size * 0.9
        radius: width / 2
        color: mouseArea.containsMouse ? v.widgetHighlight : "transparent"
    }

    // Drawn locally so the fill color follows Variables reactively and is not
    // affected by emoji/font color behavior.
    Shape {
        anchors.centerIn: parent
        width: 24
        height: 24
        scale: (root.size * 0.55) / 24
        transformOrigin: Item.Center
        antialiasing: true

        ShapePath {
            fillColor: root.active ? root.activeColor : root.color
            strokeWidth: 0
            PathSvg { path: root.iconPath }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (root.enabled)
            root.activated()
    }
}
