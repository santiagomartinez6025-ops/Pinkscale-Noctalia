import QtQuick

Item {
    id: root

    property string label: ""
    property string value: ""
    property real uiScale: 1
    property string family: "Noto Sans"

    implicitHeight: value.length > 0 ? 44 * uiScale : 0
    visible: implicitHeight > 0

    Text {
        id: labelText

        text: root.label
        color: config.outline
        font.family: root.family
        font.pixelSize: 10 * root.uiScale
        font.weight: Font.Medium
        font.letterSpacing: 1.6 * root.uiScale
    }

    Text {
        anchors.top: labelText.bottom
        anchors.topMargin: 4 * root.uiScale
        width: root.width
        text: root.value
        color: config.text
        font.family: root.family
        font.pixelSize: 13.5 * root.uiScale
        font.weight: Font.Medium
        elide: Text.ElideRight
    }
}