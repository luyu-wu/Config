pragma ComponentBehavior: Bound

import Quickshell
import QtQuick
import Quickshell.Wayland

Variants {
    model: Quickshell.screens

    PanelWindow {
        Variables { id: v }
        id: root
        required property var modelData
        screen: modelData

        anchors.bottom: true
        anchors.left: true
        anchors.right: true

        WlrLayershell.layer: WlrLayer.Top
        color: "transparent"

        //  Tall enough that magnified icons are never clipped.
        implicitHeight: 152
        exclusiveZone: 88

        //  Pinned apps and the running-window model are shared across every
        //  screen by DockModel.
        readonly property var launchers: DockModel.pinnedApps
        readonly property var nonDockApps: DockModel.nonDockApps

        //  Dock metrics ─
        readonly property int iconSize: 80
        readonly property int spacing: 12
        readonly property int barHeight: 80
        readonly property int barMargin: 8
        readonly property int hPadding: 22
        readonly property int separatorWidth: 1
        readonly property int separatorHeight: 44

        //  Magnification ─
        readonly property real maxScale: 1.8
        readonly property real influence: 180  // distance at which scaling reaches 0
        readonly property int enterDuration: 100

        //  The only animated value in the dock.
        //  0 = resting, 1 = pointer is on the dock.
        property real enterProgress: 0
        Behavior on enterProgress {
            NumberAnimation {
                duration: root.enterDuration
                easing.type: Easing.Linear
            }
        }

        //  Cursor x relative to the dock's centre (window centre). Stays valid
        //  while the dock expands because it is not tied to the bar's edge.
        property real mouseX: 0

        //  Visually stable separator entry. It participates in layout but is
        //  never handed to a delegate.
        readonly property var separatorEntry: ({ key: "__separator__", separator: true })

        //  Everything drawn in the row, including the separator and dynamic
        //  app buttons inserted after the app marked `separatorAfter`.
        readonly property var slots: {
            const out = [];
            const apps = nonDockApps;
            let inserted = false;

            for (const launcher of launchers) {
                out.push(launcher);
                if (launcher.separatorAfter && apps.length > 0) {
                    out.push(separatorEntry);
                    for (const app of apps)
                        out.push(app);
                    inserted = true;
                }
            }

            if (!inserted && apps.length > 0) {
                out.push(separatorEntry);
                for (const app of apps)
                    out.push(app);
            }

            return out;
        }

        function slotIndexOf(key) {
            for (let i = 0; i < slots.length; i++) {
                if (slots[i].key === key)
                    return i;
            }
            return -1;
        }

        function iconSource(icon) {
            if (!icon)
                return "";
            if (icon.startsWith("/"))
                return "file://" + icon;
            if (icon.startsWith("file:") || icon.startsWith("image:") || icon.includes("://"))
                return icon;
            return Quickshell.iconPath(icon, "application-x-executable");
        }

        function entryWidth(entry) {
            return entry && entry.separator ? separatorWidth : iconSize;
        }

        readonly property real baseRowWidth: {
            let width = (slots.length - 1) * spacing;
            for (const entry of slots)
                width += entryWidth(entry);
            return width;
        }

        function falloff(distance) {
            if (distance >= influence)
                return 0;
            return 0.5 * (1 + Math.cos(Math.PI * distance / influence));
        }

        function restingCenter(index) {
            let left = 0;
            for (let i = 0; i < index; i++)
                left += entryWidth(slots[i]) + spacing;
            return left + entryWidth(slots[index]) / 2 - baseRowWidth / 2;
        }

        //  Per-item magnification. Distances are measured from the items'
        //  *resting* slots so the result does not depend on where the items
        //  currently are, and enterProgress gates the whole effect on/off.
        function scaleAt(index) {
            if (index < 0 || index >= slots.length)
                return 1;
            if (slots[index].separator)
                return 1;

            const center = restingCenter(index);
            return 1 + (maxScale - 1) * falloff(Math.abs(mouseX - center)) * enterProgress;
        }

        //  Total width of the row at current scales. Grows only by the space
        //  the scaled entries actually need.
        readonly property real rowWidth: {
            let width = (slots.length - 1) * spacing;
            for (let i = 0; i < slots.length; i++)
                width += entryWidth(slots[i]) * scaleAt(i);
            return width;
        }

        readonly property real barWidth: rowWidth + 2 * hPadding

        //  Enough texture resolution for the icons at full magnification.
        readonly property int textureSize: Math.ceil(iconSize * maxScale * devicePixelRatio)

        //  Unscaled x of slot `index` inside the (centred) row. Icons scale
        //  around their centres, so each one is centred inside its scaled slot.
        function xAt(index) {
            if (index < 0 || index >= slots.length)
                return 0;

            let left = 0;
            for (let i = 0; i < index; i++)
                left += entryWidth(slots[i]) * scaleAt(i) + spacing;

            const width = entryWidth(slots[index]);
            return left + (width * scaleAt(index) - width) / 2;
        }

        //  Tallest item currently on screen.
        readonly property real currentMaxScale: {
            let max = 1;
            for (let i = 0; i < slots.length; i++)
                max = Math.max(max, scaleAt(i));
            return max;
        }

        //  Bottom of the icon row, measured up from the window bottom.
        readonly property real iconBottomInset: barMargin + (barHeight - iconSize) / 2

        //  The dock's current visual extent: the bar and the gap beneath it,
        //  extended upwards by however far the tallest icon reaches.
        readonly property real dockZoneHeight: Math.max(
            barMargin + barHeight,
            iconBottomInset + iconSize * currentMaxScale
        )

        //  The hover zone starts as the dock plus the gap beneath it and grows
        //  with the bar and magnified icons. Icon delegates only handle clicks,
        //  so they do not disturb the enter/leave tracking.
        MouseArea {
            id: hoverArea
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: root.barWidth
            height: root.dockZoneHeight
            hoverEnabled: true
            acceptedButtons: Qt.NoButton

            //  Map to window coordinates, then to the dock's centre, so the
            //  distance maths is independent of the growing zone.
            onEntered: {
                root.mouseX = hoverArea.mapToItem(null, hoverArea.mouseX, hoverArea.mouseY).x - root.width / 2;
                root.enterProgress = 1;
            }
            onPositionChanged: root.mouseX = hoverArea.mapToItem(null, hoverArea.mouseX, hoverArea.mouseY).x - root.width / 2
            onExited: root.enterProgress = 0
        }

        //  Bar background ─
        Rectangle {
            id: barBackground
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.barMargin
            anchors.horizontalCenter: parent.horizontalCenter
            width: root.barWidth
            height: root.barHeight
            radius: 20
            color: v.dockBackground
            border.width: 1
            border.color: v.popupBorder
        }

        //  Icons ─
        Item {
            id: dockRow
            anchors.bottom: barBackground.bottom
            anchors.bottomMargin: (root.barHeight - root.iconSize) / 2
            anchors.horizontalCenter: barBackground.horizontalCenter
            width: root.rowWidth
            height: root.iconSize

            Component {
                id: appIconDelegate

                Item {
                    id: cell
                    required property var modelData

                    readonly property var entry: modelData
                    readonly property int slotIndex: root.slotIndexOf(entry.key)
                    readonly property var windows: DockModel.windowsFor(entry)

                    width: root.entryWidth(entry)
                    height: root.iconSize
                    x: slotIndex >= 0 ? root.xAt(slotIndex) : 0
                    scale: slotIndex >= 0 ? root.scaleAt(slotIndex) : 1
                    transformOrigin: Item.Bottom
                    visible: slotIndex >= 0

                    Image {
                        anchors.fill: parent
                        source: root.iconSource(cell.entry.icon)
                        sourceSize.width: root.textureSize
                        sourceSize.height: root.textureSize
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        asynchronous: true
                    }

                    //  Running indicator. `1 / cell.scale` keeps the dot a
                    //  constant size while the icon magnifies.
                    Rectangle {
                        width: 4
                        height: 4
                        radius: 2
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 1
                        color: v.textColor
                        opacity: 0.9
                        visible: cell.windows.length > 0
                        scale: 1 / cell.scale
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: DockModel.activate(cell.entry)
                    }
                }
            }

            //  Pinned launchers. This model never changes, so their delegates
            //  and images persist across window open/close events.
            Repeater {
                model: root.launchers
                delegate: appIconDelegate
            }

            //  Non-dock apps. DockModel keeps this array stable while the
            //  non-dock app set is unchanged.
            Repeater {
                model: root.nonDockApps
                delegate: appIconDelegate
            }

            Rectangle {
                id: separator
                readonly property int slotIndex: root.slotIndexOf(root.separatorEntry.key)
                visible: slotIndex >= 0
                x: slotIndex >= 0 ? root.xAt(slotIndex) : 0
                width: root.separatorWidth
                height: root.separatorHeight
                radius: width / 2
                color: v.menuDividerColor
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        mask: Region {
            x: Math.round(hoverArea.x)
            y: Math.round(hoverArea.y)
            width: Math.round(hoverArea.width)
            height: Math.round(hoverArea.height)
        }
    }
}
