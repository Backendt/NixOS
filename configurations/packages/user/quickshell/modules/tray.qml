import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

Repeater {
    model: SystemTray.items

    Item {
        id: trayItem

        width: 20
        height: 20

        Image {
            anchors.fill: parent
            source: modelData.icon
            fillMode: Image.PreserveAspectFit
            sourceSize: Qt.size(20, 20)
        }

        QsMenuAnchor {
            id: trayMenu
            menu: modelData.menu
            anchor {
                item: trayItem
                edges: Edges.Bottom
                gravity: Edges.Bottom
            }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton && !modelData.onlyMenu) modelData.activate();
                else if (modelData.hasMenu) trayMenu.open();
            }
        }
    }
}
