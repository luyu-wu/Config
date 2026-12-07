pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.share.app

Item {
    id: root

    readonly property url source: WallpaperState.source

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: wallpaper

            required property var modelData

            screen: modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "qs:wallpaper"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore

            mask: Region {}
            Image {
                anchors.fill: parent
                source: root.source
                fillMode: Image.PreserveAspectCrop
                autoTransform: true
                cache: false
                sourceSize.width: wallpaper.modelData.width
                sourceSize.height: wallpaper.modelData.height
            }
            //Rectangle {
            //    id: selectionBox
            //    visible: false
            //    color: "#301071db"
            //    border.color: "#b01071db"
            //    border.width: 1
            //    radius: 5
            //}
            //MouseArea {
            //    anchors.fill: parent
            //
            //    onPressed: mouse => {
            //        startPos = Qt.point(mouse.x, mouse.y)
            //        selectionBox.x = mouse.x
            //        selectionBox.y = mouse.y
            //        selectionBox.width = 0
            //        selectionBox.height = 0
            //        selectionBox.visible = true
            //    }

            //    onPositionChanged: mouse => {
            //        if (!pressed)
            //            return
            //        selectionBox.x = Math.min(startPos.x, mouse.x)
            //        selectionBox.y = Math.min(startPos.y, mouse.y)
            //        selectionBox.width = Math.abs(mouse.x - startPos.x)
            //        selectionBox.height = Math.abs(mouse.y - startPos.y)
            //    }
            //
            //    onReleased: selectionBox.visible = false
            //}
        }
    }
}
