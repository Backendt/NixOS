import QtQuick
import QtQuick.Layouts

import "../modules"

Row {
    anchors.horizontalCenter: parent.horizontalCenter
    spacing: 15
    Clock { }
    Weather { }
}
