import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import ".."
import qs.popups.volume

Item {
    Variables { id: v }
    IconTheme { id: icons }
    id: root

    Layout.fillHeight: true
    Layout.leftMargin: 8
    implicitWidth: icon.implicitWidth + 24

    PwObjectTracker {
        objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
    }

    readonly property real volume: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio.volume : 0.0
    readonly property bool muted: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio.muted : false

    Rectangle {
        id: volumeWidget
        anchors.fill: parent
        anchors.leftMargin: 0
        anchors.rightMargin: 3
        radius: 6
        color: volumePopup.visible ? v.widgetHighlight : "transparent"
    }

    readonly property string iconName: {
        if (muted || volume === 0.0)
            return "audio-volume-muted";
        if (volume < 0.34)
            return "audio-volume-low";
        if (volume < 0.67)
            return "audio-volume-medium";
        return "audio-volume-high";
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            volumePopup.visible = !volumePopup.visible;
        }
    }
    IconImage {
        id: icon
        anchors.centerIn: parent
        implicitSize: 32
        source: icons.path(root.iconName, v.barIconVariant)
        visible: true
    }
    VolumePopup {
        id: volumePopup
        visible: false
    }
}
