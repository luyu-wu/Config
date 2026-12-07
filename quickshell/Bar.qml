import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Wayland
import qs.share.app
import "components"

Variants {
    model: Quickshell.screens

    PanelWindow {
        Variables { id: v }
        required property var modelData
        screen: modelData
        anchors.top: true
        anchors.left: true
        anchors.right: true
        implicitHeight: 64  // 48px bar + 16px shadow
        exclusiveZone: 56
        WlrLayershell.layer: WlrLayer.Top
        color: "transparent"

        //  Shadow gradient below the bar ─
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            implicitHeight: 16
            visible: !v.modernBackdrop
            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: Qt.rgba(0, 0, 0, 0.15)
                }
                GradientStop {
                    position: 1.0
                    color: Qt.rgba(0, 0, 0, 0.0)
                }
            }
        }

        //  Bar background
        Rectangle {
            id: barBackground
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            implicitHeight: 48
            color: v.modernBackdrop ? "transparent" : v.barBackground

            RowLayout {
                anchors {
                    fill: parent
                    bottomMargin: 1
                }
                spacing: 0

                //  Left
                Logo {}
                WindowTitle {}
                AppMenu {}

                //  Spacer
                Item {
                    Layout.fillWidth: true
                }

                //  Right ─
                TrayWidget {}
                StocksWidget {}
                MprisWidget {}
                VolumeWidget {}
                BluetoothWidget {}
                BatteryWidget {}
                NetworkWidget {}

                Clock {}
            }

            // Bottom border
            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                implicitHeight: 1
                visible: !v.modernBackdrop
                color: v.barBorder
            }

            // Gradient Bar
            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                visible: v.modernBackdrop
                z: -1
                implicitHeight: 60
                gradient: Gradient {
                    GradientStop {
                        position: 0.
                        //color: "#b1e4e7ef"
                        color: "#b1000000"
                    }
                    GradientStop {
                        position: 0.8
                        //color: "#10e4e7ef"
                        color: "#10404040"
                    }


                    GradientStop {
                        position: 1.0
                        color: "#00202020"
                    }
                }
            }

        }
    }
}
