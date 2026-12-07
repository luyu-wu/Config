// MenuItem.qml
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../.."

Rectangle {
    Variables { id: v }
    IconTheme { id: icons }
    id: item
    property alias labelElement: labelText
    property alias mouseArea: mouseArea
    property string iconName: "headphone"
    // Optional explicit source for icons that do not live in icons/ (for
    // example a system-theme icon resolved by the caller).
    property string iconSource: ""
    property bool selected: false
    property string label: ""
    signal triggered

    Layout.fillWidth: true
    Layout.leftMargin: 4
    Layout.rightMargin: 4
    implicitHeight: 40
    radius: 4
    color: hovered ? v.widgetHighlight : "transparent"

    property bool hovered: false

    RowLayout {
        anchors {
            fill: parent
            leftMargin: 14
            rightMargin: 14
        }
        spacing: 10
        Rectangle {
            implicitWidth: 32
            implicitHeight: 32
            color: selected ? v.accentColor : "#20A0A0A0"

            radius: 16
            Button {
                id: iconButton
                implicitWidth: 32
                implicitHeight: 32

                icon.source: item.iconSource !== "" ? item.iconSource : icons.path(item.iconName)
                icon.color: selected ? v.accentForeground : "#888"
                flat: true
            }
        }
        Text {
            id: labelText
            text: item.label
            color: v.textColor
            font.family: "SF Pro"
            font.pixelSize: 18
            Layout.fillWidth: true
            verticalAlignment: Text.AlignVCenter
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        onEntered: item.hovered = true
        onExited: item.hovered = false
        onClicked: item.triggered()
        cursorShape: Qt.PointingHandCursor
    }
}
