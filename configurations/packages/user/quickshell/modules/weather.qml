import QtQuick

Text {
    visible: text !== ""
    text: root.weather.text
    color: theme.base05
    font.pointSize: root.fontSize
    font.family: root.fontFamily
}
