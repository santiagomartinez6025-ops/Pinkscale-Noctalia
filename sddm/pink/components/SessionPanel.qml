import QtQuick

Rectangle {
    id: root

    property real uiScale: 1
    property string family: "Noto Sans"
    property string iconFamily: "Material Symbols Rounded"
    property int currentIndex: 0

    signal sessionSelected(int index)
    signal powerRequested(string action)

    color: config.panel

    Column {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 26 * root.uiScale
        spacing: 0

        Row {
            spacing: 8 * root.uiScale

            Item {
                width: 16 * root.uiScale
                height: 12 * root.uiScale

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16 * root.uiScale
                    height: 3 * root.uiScale
                    color: config.primary
                }
            }

            Text {
                text: "SESSION"
                color: config.outline
                font.family: root.family
                font.pixelSize: 10 * root.uiScale
                font.weight: Font.Medium
                font.letterSpacing: 2 * root.uiScale
            }
        }

        Item {
            width: 1
            height: 14 * root.uiScale
        }

        Column {
            width: parent.width
            spacing: 4 * root.uiScale

            Text {
                width: parent.width
                height: visible ? 42 * root.uiScale : 0
                visible: typeof sessionModel === "undefined" || sessionModel.count === 0
                verticalAlignment: Text.AlignVCenter
                text: "Hyprland"
                color: config.text
                font.family: root.family
                font.pixelSize: 12.5 * root.uiScale
                font.weight: Font.Medium
            }

            Repeater {
                model: typeof sessionModel !== "undefined" ? sessionModel : []

                delegate: Rectangle {
                    id: entry

                    required property string name
                    required property int index

                    width: parent.width
                    height: 42 * root.uiScale
                    color: index === root.currentIndex ? config.panelHigh : entryArea.containsMouse ? Qt.alpha(config.panelHigh, 0.55) : "transparent"

                    Behavior on color {
                        ColorAnimation {
                            duration: 120
                        }
                    }

                    Rectangle {
                        width: 3 * root.uiScale
                        height: parent.height
                        color: config.primary
                        visible: entry.index === root.currentIndex
                    }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 14 * root.uiScale
                        anchors.right: parent.right
                        anchors.rightMargin: 10 * root.uiScale
                        anchors.verticalCenter: parent.verticalCenter
                        text: entry.name
                        color: entry.index === root.currentIndex ? config.text : config.muted
                        font.family: root.family
                        font.pixelSize: 12.5 * root.uiScale
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }

                    MouseArea {
                        id: entryArea

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.sessionSelected(entry.index)
                    }
                }
            }
        }

        Item {
            width: 1
            height: 22 * root.uiScale
        }

        Rectangle {
            width: parent.width
            height: 1 * root.uiScale
            color: config.outlineVariant
        }

        Item {
            width: 1
            height: 20 * root.uiScale
        }

        Row {
            spacing: 8 * root.uiScale

            Item {
                width: 16 * root.uiScale
                height: 12 * root.uiScale

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16 * root.uiScale
                    height: 3 * root.uiScale
                    color: config.primary
                }
            }

            Text {
                text: "POWER"
                color: config.outline
                font.family: root.family
                font.pixelSize: 10 * root.uiScale
                font.weight: Font.Medium
                font.letterSpacing: 2 * root.uiScale
            }
        }

        Item {
            width: 1
            height: 14 * root.uiScale
        }

        Row {
            width: parent.width
            spacing: 8 * root.uiScale

            PowerButton {
                width: (parent.width - 2 * 8 * root.uiScale) / 3
                height: 76 * root.uiScale
                icon: "bedtime"
                label: "Sleep"
                uiScale: root.uiScale
                family: root.family
                iconFamily: root.iconFamily
                onClicked: root.powerRequested("suspend")
            }

            PowerButton {
                width: (parent.width - 2 * 8 * root.uiScale) / 3
                height: 76 * root.uiScale
                icon: "restart_alt"
                label: "Restart"
                uiScale: root.uiScale
                family: root.family
                iconFamily: root.iconFamily
                onClicked: root.powerRequested("reboot")
            }

            PowerButton {
                width: (parent.width - 2 * 8 * root.uiScale) / 3
                height: 76 * root.uiScale
                icon: "power_settings_new"
                label: "Shut down"
                uiScale: root.uiScale
                family: root.family
                iconFamily: root.iconFamily
                onClicked: root.powerRequested("shutdown")
            }
        }
    }

    Row {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 26 * root.uiScale
        spacing: 8 * root.uiScale

        Text {
            text: "keyboard_return"
            color: config.outline
            font.family: root.iconFamily
            font.pixelSize: 16 * root.uiScale
        }

        Text {
            text: "SIGN IN"
            color: config.outline
            font.family: root.family
            font.pixelSize: 9.5 * root.uiScale
            font.letterSpacing: 1.6 * root.uiScale
        }
    }
}