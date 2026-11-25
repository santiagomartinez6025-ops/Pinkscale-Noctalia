import QtQuick

Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property real uiScale: 1
    property string family: "Noto Sans"
    property string iconFamily: "Material Symbols Rounded"

    signal clicked()

    implicitWidth: 76 * uiScale
    implicitHeight: 76 * uiScale
    color: area.containsMouse ? config.panelHigh : "transparent"
    border.width: 1
    border.color: area.containsMouse ? config.primary : config.outlineVariant
    scale: area.pressed ? 0.96 : 1

    Behavior on color {
        ColorAnimation {
            duration: 140
        }
    }

    Behavior on border.color {
        ColorAnimation {
            duration: 140
        }
    }

    Behavior on scale {
        NumberAnimation {
            duration: 90
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 5 * root.uiScale

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.icon
            color: area.containsMouse ? config.primary : config.muted
            font.family: root.iconFamily
            font.pixelSize: 24 * root.uiScale

            Behavior on color {
                ColorAnimation {
                    duration: 140
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.label
            color: area.containsMouse ? config.text : config.muted
            font.family: root.family
            font.pixelSize: 10 * root.uiScale
            font.letterSpacing: 0.4 * root.uiScale

            Behavior on color {
                ColorAnimation {
                    duration: 140
                }
            }
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}