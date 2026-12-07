import QtQuick
import ".."

Item {
    id: root

    Variables { id: v }

    //  Input ─
    property point startPos
    property bool canceled: false
    property bool selecting: false

    property real selectionX: 0
    property real selectionY: 0
    property real selectionWidth: 0
    property real selectionHeight: 0

    readonly property real dragThreshold: 5

    signal regionSelected(real x, real y, real width, real height)

    function clearSelection() {
        root.selecting = false;
        root.canceled = false;
        root.selectionX = 0;
        root.selectionY = 0;
        root.selectionWidth = 0;
        root.selectionHeight = 0;
    }

    //  Dimming ─
    readonly property real bandTop: Math.max(0, root.selectionY)
    readonly property real bandHeight: Math.min(root.selectionHeight, Math.max(0, root.height - root.selectionY))

    Rectangle {
        x: 0
        y: 0
        width: root.width
        height: Math.max(0, root.selectionY)
        color: v.shadowColor
        z: 0
    }
    Rectangle {
        x: 0
        y: Math.max(0, root.selectionY + root.selectionHeight)
        width: root.width
        height: Math.max(0, root.height - (root.selectionY + root.selectionHeight))
        color: v.shadowColor
        z: 0
    }
    Rectangle {
        x: 0
        y: root.bandTop
        width: Math.max(0, root.selectionX)
        height: root.bandHeight
        color: v.shadowColor
        z: 1
    }
    Rectangle {
        x: Math.max(0, root.selectionX + root.selectionWidth)
        y: root.bandTop
        width: Math.max(0, root.width - (root.selectionX + root.selectionWidth))
        height: root.bandHeight
        color: v.shadowColor
        z: 1
    }

    Rectangle {
        x: root.selectionX
        y: root.selectionY
        width: root.selectionWidth
        height: root.selectionHeight
        visible: root.selecting && root.selectionWidth > 0 && root.selectionHeight > 0
        color: "transparent"
        border.color: Qt.rgba(1, 1, 1, 0.85)
        border.width: 1
        z: 2
    }

    //  Pointer input ─
    MouseArea {
        anchors.fill: parent
        z: 3
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.CrossCursor

        onPressed: mouse => {
            if (mouse.button === Qt.RightButton) {
                root.canceled = true;
                root.clearSelection();
                return;
            }
            root.canceled = false;
            root.selecting = true;
            root.startPos = Qt.point(mouse.x, mouse.y);
            root.selectionX = mouse.x;
            root.selectionY = mouse.y;
            root.selectionWidth = 0;
            root.selectionHeight = 0;
        }

        onPositionChanged: mouse => {
            if (root.selecting && !root.canceled && (mouse.buttons & Qt.LeftButton)) {
                root.selectionX = Math.min(root.startPos.x, mouse.x);
                root.selectionY = Math.min(root.startPos.y, mouse.y);
                root.selectionWidth = Math.abs(mouse.x - root.startPos.x);
                root.selectionHeight = Math.abs(mouse.y - root.startPos.y);
            }
        }

        onReleased: mouse => {
            if (mouse.button === Qt.RightButton || root.canceled) {
                root.canceled = false;
                root.clearSelection();
                return;
            }
            if (!root.selecting)
                return;
            root.selecting = false;
            if (root.selectionWidth < root.dragThreshold && root.selectionHeight < root.dragThreshold) {
                root.clearSelection();
                root.regionSelected(0, 0, root.width, root.height);
            } else {
                root.regionSelected(Math.round(root.selectionX), Math.round(root.selectionY), Math.round(root.selectionWidth), Math.round(root.selectionHeight));
            }
        }
    }

    //  Size readout
    Rectangle {
        visible: root.selecting && root.selectionWidth > 20
        z: 4
        x: root.selectionX + root.selectionWidth / 2 - width / 2
        y: root.selectionY < 40 ? root.selectionY + 10 : root.selectionY - 35
        width: labelText.implicitWidth + 16
        height: labelText.implicitHeight + 8
        radius: 6
        color: v.popupBackground
        border.color: v.popupBorder
        border.width: 1

        Text {
            id: labelText

            anchors.centerIn: parent
            text: `${Math.round(root.selectionWidth)} × ${Math.round(root.selectionHeight)}`
            color: v.textColor
            font.pixelSize: 12
        }
    }
}
