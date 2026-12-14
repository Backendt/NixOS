import QtQuick
import Quickshell.Wayland
import Quickshell.Hyprland

// One workspace in the overview: a scaled-down monitor with a live preview of each window
Rectangle {
    id: tile

    required property int workspaceId
    required property bool capturing
    required property bool selected
    signal picked()

    readonly property var workspace: Hyprland.workspaces.values.find(w => w.id === workspaceId) ?? null
    readonly property var monitor: workspace?.monitor ?? Hyprland.focusedMonitor
    readonly property bool isFocused: Hyprland.focusedWorkspace?.id === workspaceId
    // Window positions are in logical pixels, monitor width is in physical pixels
    // shortcut: ignores rotated monitors, use lastIpcObject.transform if one is ever rotated
    readonly property real ratio: monitor ? width / (monitor.width / monitor.scale) : 0

    radius: 12
    clip: true
    color: theme.base01
    // Selected workspace stands out, the others shrink and fade back
    scale: selected ? 1 : 0.75
    opacity: selected || mouseArea.containsMouse ? 1 : 0.6
    z: selected ? 1 : 0

    Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: 250 } }

    Repeater {
        model: tile.workspace?.toplevels.values ?? []

        Item {
            required property var modelData
            readonly property var ipc: modelData.lastIpcObject

            x: ((ipc?.at?.[0] ?? 0) - (tile.monitor?.x ?? 0)) * tile.ratio
            y: ((ipc?.at?.[1] ?? 0) - (tile.monitor?.y ?? 0)) * tile.ratio
            width: (ipc?.size?.[0] ?? 0) * tile.ratio
            height: (ipc?.size?.[1] ?? 0) * tile.ratio
            z: ipc?.floating ? 1 : 0

            ScreencopyView {
                anchors.fill: parent
                captureSource: tile.capturing ? parent.modelData.wayland : null
                live: tile.capturing
                layer.enabled: true
            }
        }
    }

    // Separate overlay: the tile's own border is painted under its children, so window previews hid it
    Rectangle {
        anchors.fill: parent
        z: 2
        radius: tile.radius
        color: "transparent"
        border.width: tile.selected ? 4 : mouseArea.containsMouse ? 3 : 2
        border.color: tile.selected ? theme.base0D : mouseArea.containsMouse ? theme.base05 : theme.base02
    }

    Text {
        anchors {
            left: parent.left
            bottom: parent.bottom
            margins: 10
        }
        z: 2
        text: tile.workspaceId
        color: tile.isFocused ? theme.base0D : tile.workspace ? theme.base05 : theme.base04
        font.bold: tile.workspace !== null
        font.family: root.fontFamily
        font.pointSize: root.fontSize * 2
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        z: 3
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.picked()
    }
}
