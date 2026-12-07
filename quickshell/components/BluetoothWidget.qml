import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import Quickshell.Widgets
import ".."
import qs.popups.bluetooth

Item {
    Variables { id: v }
    IconTheme { id: icons }
    id: root

    Layout.fillHeight: true
    implicitWidth: 20 + 32  // icon size + 12px left + 20px right pad
    Rectangle {
        id: bluetoothWidget
        anchors.fill: parent
        anchors.leftMargin: 0
        anchors.rightMargin: 3
        radius: 6
        color: bluetoothPopup.visible ? v.widgetHighlight : "transparent"
    }

    readonly property string iconName: {
        if (!Bluetooth.defaultAdapter || !Bluetooth.defaultAdapter.enabled)
            return "bluetooth-disabled";
        return "network-bluetooth-symbolic";
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            bluetoothPopup.visible = !bluetoothPopup.visible;
        }
    }

    IconImage {
        anchors.centerIn: parent
        implicitSize: 28
        source: icons.path(root.iconName, v.barIconVariant)
    }
    BluetoothPopup {
        id: bluetoothPopup
        visible: false
    }
}
