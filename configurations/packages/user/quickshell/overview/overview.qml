import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

PanelWindow {
    id: overviewWindow

    property bool open: false

    readonly property int columns: 10
    readonly property int spacing: 24
    // Zoom: how many workspaces fit across the screen, the rest slides in as the selection moves
    readonly property real visibleColumns: 2.5
    // Row n holds workspaces 10n+1..10n+10; show every row up to the highest workspace in use
    readonly property int rows: Math.max(1, Math.ceil(Math.max(
        Hyprland.focusedWorkspace?.id ?? 1,
        ...Hyprland.workspaces.values.map(w => w.id)
    ) / columns))
    readonly property real tileWidth: (width - spacing) / visibleColumns - spacing
    // Screen aspect, not the window: the window is shorter than the screen while the bar is up
    readonly property real tileHeight: tileWidth * (screen?.height ?? height) / (screen?.width ?? width)
    property int selectedId: 1

    function tileX(id) { return spacing + (id - 1) % columns * (tileWidth + spacing); }
    // Bottom row first, each next row stacks above
    function tileY(id) { return spacing + (rows - 1 - Math.floor((id - 1) / columns)) * (tileHeight + spacing); }

    function focusWorkspace(id) {
        Hyprland.dispatch(`hl.dsp.focus({ workspace = ${id} })`);
        open = false;
    }

    onOpenChanged: if (open) {
        // Window geometry in lastIpcObject is only fetched on demand
        Hyprland.refreshToplevels();
        selectedId = Math.max(1, Hyprland.focusedWorkspace?.id ?? 1);
    }

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? null
    visible: open
    exclusiveZone: 0
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-overview"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Toggled by Hyprland (Super+Tab): qs ipc call overview toggle
    IpcHandler {
        target: "overview"
        function toggle(): void { overviewWindow.open = !overviewWindow.open; }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(theme.base00.r, theme.base00.g, theme.base00.b, 0.85)

        focus: true
        Keys.onPressed: event => {
            let id = overviewWindow.selectedId;
            let column = (id - 1) % overviewWindow.columns;
            let row = Math.floor((id - 1) / overviewWindow.columns);
            switch (event.key) {
            case Qt.Key_Escape: overviewWindow.open = false; break;
            case Qt.Key_Return:
            case Qt.Key_Enter: overviewWindow.focusWorkspace(id); break;
            case Qt.Key_Left: if (column > 0) overviewWindow.selectedId = id - 1; break;
            case Qt.Key_Right: if (column < overviewWindow.columns - 1) overviewWindow.selectedId = id + 1; break;
            case Qt.Key_Up: if (row < overviewWindow.rows - 1) overviewWindow.selectedId = id + overviewWindow.columns; break;
            case Qt.Key_Down: if (row > 0) overviewWindow.selectedId = id - overviewWindow.columns; break;
            default: return;
            }
            event.accepted = true;
        }

        MouseArea {
            anchors.fill: parent
            onClicked: overviewWindow.open = false
        }

        // The whole board slides so the selected workspace always sits in the middle of the screen
        Item {
            x: overviewWindow.width / 2 - overviewWindow.tileX(overviewWindow.selectedId) - overviewWindow.tileWidth / 2
            y: overviewWindow.height / 2 - overviewWindow.tileY(overviewWindow.selectedId) - overviewWindow.tileHeight / 2

            Behavior on x { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

            Repeater {
                model: overviewWindow.rows * overviewWindow.columns

                OverviewWorkspace {
                    required property int index
                    workspaceId: index + 1
                    x: overviewWindow.tileX(workspaceId)
                    y: overviewWindow.tileY(workspaceId)
                    width: overviewWindow.tileWidth
                    height: overviewWindow.tileHeight
                    capturing: overviewWindow.open
                    selected: workspaceId === overviewWindow.selectedId
                    onPicked: overviewWindow.focusWorkspace(workspaceId)
                }
            }
        }
    }
}
