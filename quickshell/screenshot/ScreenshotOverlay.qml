import QtQuick
import Quickshell
import Quickshell.Wayland
import "."

Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: overlay

            required property var modelData

            screen: modelData
            visible: Screenshot.overlayVisible
            color: "transparent"

            anchors {
                top: true
                left: true
                right: true
                bottom: true
            }

            exclusiveZone: -1
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "qs:screenshot"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

            Image {
                anchors.fill: parent
                source: {
                    if (!Screenshot.overlayVisible)
                        return "";
                    const frame = Screenshot.frameFor(overlay.modelData.name);
                    return frame ? "file://" + frame : "";
                }
                fillMode: Image.PreserveAspectCrop
                cache: false
                asynchronous: true
            }

            RegionSelector {
                id: selector

                anchors.fill: parent

                onRegionSelected: (x, y, width, height) => {
                    Screenshot.saveScreenshot(x, y, width, height, overlay.modelData.name);
                }
            }

            Connections {
                target: Screenshot

                function onActiveChanged() {
                    if (!Screenshot.active)
                        selector.clearSelection();
                }
            }

            // The overlay is keyboard-modal while it's up, so Escape/Q cancel
            // it on any monitor.
            Item {
                anchors.fill: parent
                focus: true
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape || event.key === Qt.Key_Q) {
                        Screenshot.cancel();
                        event.accepted = true;
                    }
                }
            }
        }
    }
}
