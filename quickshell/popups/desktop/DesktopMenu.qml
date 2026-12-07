import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

import qs.share.menu
import "../.."

//  macOS-style desktop context menu. Uses an overlay layer surface instead of
//  a PopupWindow so it renders above normal windows rather than in the same
//  (background) layer as the wallpaper.
PanelWindow {
    Variables { id: v }
    id: root

    //  Screen this menu belongs to, used for placement and edge clamping.
    required property var screenData

    property real clickX: 0
    property real clickY: 0

    readonly property int cardWidth: 300
    readonly property real cardHeight: menuColumn.implicitHeight + 8
    readonly property int edgeMargin: 8

    readonly property real screenWidth: screenData ? screenData.width : width
    readonly property real screenHeight: screenData ? screenData.height : height

    readonly property real menuX: Math.max(edgeMargin, Math.min(clickX, screenWidth - cardWidth - edgeMargin))
    readonly property real menuY: Math.max(edgeMargin, Math.min(clickY, screenHeight - cardHeight - edgeMargin))

    visible: false
    color: "transparent"
    screen: screenData

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "qs:desktop-menu"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    function openAt(x, y) {
        root.clickX = x;
        root.clickY = y;
        root.visible = true;
    }

    function close() {
        root.visible = false;
    }

    function exec(cmd) {
        shellProc.command = ["bash", "-c", cmd];
        shellProc.running = true;
        root.close();
    }

    onVisibleChanged: {
        if (visible)
            Qt.callLater(() => dismissArea.forceActiveFocus());
    }

    //  Full-screen backdrop: any click outside the card dismisses the menu.
    FocusScope {
        id: dismissArea
        anchors.fill: parent
        focus: true

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                root.close();
                event.accepted = true;
            }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onClicked: root.close()
        }
    }

    Item {
        id: card
        x: root.menuX
        y: root.menuY
        width: root.cardWidth
        height: root.cardHeight

        //  Shadow mask
        Item {
            id: mask
            anchors.fill: parent
            visible: false
            layer.enabled: true
            Rectangle {
                anchors.fill: parent
                anchors.margins: 8
                anchors.topMargin: 0
                radius: 8
                color: "#fff"
            }
        }
        RectangularShadow {
            id: outerShadow
            anchors.fill: parent
            radius: dropdown.radius
            blur: 10
            color: v.shadowColor
            spread: -8
            visible: false
        }
        MultiEffect {
            anchors.fill: outerShadow
            source: outerShadow
            maskSource: mask
            maskEnabled: true
            maskInverted: true
        }

        Rectangle {
            id: dropdown
            anchors.fill: parent
            anchors.margins: 8
            anchors.topMargin: 0

            radius: 8
            color: v.popupBackground
            border.color: v.popupBorder
            border.width: 1

            //  Swallow clicks that land between menu items.
            MouseArea {
                anchors.fill: parent
            }
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: 7
            anchors.topMargin: -1
            radius: dropdown.radius
            color: "transparent"
            border.color: v.outerBorderColor
            border.width: 1
        }

        //  Menu contents
        ColumnLayout {
            id: menuColumn
            anchors {
                top: dropdown.top
                left: dropdown.left
                right: dropdown.right
                topMargin: 4
                leftMargin: 0
                rightMargin: 0
            }
            spacing: 0

            MenuItem {
                label: "New Folder"
                shortcut: "⇧⌘N"
                onTriggered: root.exec("d=$(xdg-user-dir DESKTOP); if [ \"$d\" = \"$HOME\" ] || [ \"$d\" = \"$HOME/\" ]; then notify-send 'New Folder' 'No desktop folder is configured'; else mkdir -p \"$d/Untitled Folder\"; fi")
            }
            MenuItem {
                label: "Change Wallpaper…"
                onTriggered: root.exec("dolphin \"$HOME/Pictures/Wallpapers\"")
            }
            MenuItem {
                label: "Edit Widgets…"
                onTriggered: root.exec("notify-send 'Edit Widgets' 'Widgets are not available on this desktop'")
            }

            MenuSep {}

            MenuItem {
                label: "Preferences"
                shortcut: "⌘J"
                onTriggered: root.exec("systemsettings")
            }
            MenuItem {
                label: "Show Preview Options"
                onTriggered: root.exec("notify-send 'Preview Options' 'Preview options are not available on this desktop'")
            }

            //  bottom padding
            Item {
                Layout.preferredHeight: 8
            }
        }
    }

    Process {
        id: shellProc
        running: false
    }
}
