import QtQuick
import Quickshell
import Quickshell.Hyprland

Repeater {

    property int workspaceAmount: 10
    model: workspaceAmount
    
    Rectangle {
        width: 24
        height: 24
        radius: 6

        property int workspaceIndex: index + 1
        property int workspaceId: (Math.floor((Hyprland.focusedWorkspace?.id - 1) / workspaceAmount) * 10) + workspaceIndex
        property var workspace: Hyprland.workspaces.values.find(w => w.id === workspaceId) 
        property bool isFocused: Hyprland.focusedWorkspace?.id === workspace?.id
        property bool isOccupied: workspace !== undefined
        property bool isSuperWorkspaceOccupied: Hyprland.workspaces.values.find(w => Math.floor((w.id - 1) / workspaceAmount) == index) !== undefined
        property bool isSuperWorkspaceFocused: Math.floor((Hyprland.focusedWorkspace?.id - 1) / workspaceAmount) == index

        color: {
            if(isFocused) return theme.base0D;
            if(workspace && workspace.urgent) return theme.base08;
            if(workspaceMouseArea.containsMouse) return theme.base03;
            return theme.base00;
        }
        
        scale: isFocused ? 1.2 : 1.0
        Text {
            anchors.centerIn: parent
            text: workspaceIndex
            color: isFocused ? theme.base00 : isOccupied ? theme.base05 : theme.base04
            font.bold: isOccupied
            font.family: root.fontFamily
            font.pointSize: root.fontSize
        }

        Rectangle {
            height: 1
            color: isSuperWorkspaceFocused ? theme.base0D : theme.base05
            opacity: isSuperWorkspaceFocused ? 0.9 : isSuperWorkspaceOccupied ? 0.5 : 0
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
        }

        MouseArea {
            id: workspaceMouseArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${workspaceId} })`);

            hoverEnabled: true
        }

        Behavior on scale {
            NumberAnimation {
                duration: 250
                easing.type: Easing.OutBack
                easing.overshoot: 2.5
            }
        }
    }
}
