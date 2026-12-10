import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import ".."
import "."

// Renders the OSD on every screen. Visibility and content come from the Osd
// singleton, which is also driven by the Hyprland keybinds over IPC.
Scope {
    id: root

    // Margin around the pill. It leaves headroom for the at-limit spring, which
    // nudges and grows the pill a few pixels past its resting box. Since this is
    // only the pill's inset inside the layer surface, animating the pill never
    // moves or resizes the surface itself.
    readonly property int bumpMargin: 20

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: panelWindow
            required property var modelData

            screen: modelData
            anchors.top: true
            margins.top: Math.max(0, Osd.topMargin - root.bumpMargin)

            implicitWidth: pill.implicitWidth + root.bumpMargin * 2
            implicitHeight: pill.implicitHeight + root.bumpMargin * 2
            exclusiveZone: -1
            color: "transparent"

            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "qs:osd"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {}

            visible: Osd.visible && Osd.kind !== ""

            //  The visible pill ─
            Item {
                id: pill
                anchors.centerIn: parent

                Variables { id: v }
                IconTheme { id: icons }

                readonly property real progress: Math.max(0, Math.min(1, value))
                property real value: Osd.value
                property string iconName: Osd.iconName
                property color accent: v.textColor
                property real radius: 32

                implicitWidth: 300
                implicitHeight: 64

                //  At-limit spring ─
                property int bumpToken: Osd.bumpToken
                // +1 when pushed past the top, -1 when pushed past the bottom.
                property int bumpDirection: Osd.bumpDirection

                property real bump: 0
                // Kept small enough to stay inside bumpMargin.
                readonly property real bumpNudge: 9
                readonly property real bumpGrow: 0.06

                onBumpTokenChanged: bumpAnim.restart()

                SequentialAnimation {
                    id: bumpAnim
                    // Quick shove in the direction of the push...
                    NumberAnimation {
                        target: pill
                        property: "bump"
                        to: 1
                        duration: 160
                        easing.type: Easing.OutQuad
                    }
                    // ...then spring back, overshooting a little before it settles.
                    NumberAnimation {
                        target: pill
                        property: "bump"
                        to: 0
                        duration: 500
                        easing.type: Easing.OutElastic
                        easing.amplitude: 1.2
                        easing.period: 0.8
                    }
                }

                transform: [
                    Scale {
                        origin.x: pill.width / 2
                        xScale: 1 + pill.bumpGrow * pill.bump
                    },
                    Translate {
                        x: pill.bumpDirection * pill.bumpNudge * pill.bump
                    }
                ]

                Rectangle {
                    id: card
                    anchors.fill: parent
                    radius: pill.radius
                    color: v.popupBackground
                    border.color: v.popupBorder
                    border.width: 1

                    // Inner highlight
                    Rectangle {
                        visible: false
                        anchors.fill: parent
                        anchors.margins: 1
                        radius: card.radius - 1
                        color: "transparent"
                        border.color: v.widgetHighlight
                        border.width: 1
                    }
                }

                IconImage {
                    id: icon
                    x: 18
                    anchors.verticalCenter: parent.verticalCenter
                    implicitSize: 36
                    source: icons.path(pill.iconName)
                }

                //  Progress track ─
                Rectangle {
                    id: track
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: icon.right
                    anchors.leftMargin: 12
                    anchors.right: card.right
                    anchors.rightMargin: 20
                    height: 10
                    radius: 5
                    color: v.widgetHighlight

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 0
                        color: 'transparent'
                        Rectangle {
                            width: pill.progress * parent.width
                            height: parent.height
                            radius: 18
                            color: pill.accent
                            RectangularShadow {
                                anchors.fill: parent
                                color: 'white'
                                blur: 8
                                visible: false //pill.progress > 0.005
                            }
                        }
                    }
                }
            }
        }
    }
}
