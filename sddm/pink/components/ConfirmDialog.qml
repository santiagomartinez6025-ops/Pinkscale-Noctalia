import QtQuick

Item {
    id: root

    property bool open: false
    property string action: ""
    property real uiScale: 1
    property string family: "Noto Sans"

    signal confirmed()
    signal cancelled()

    readonly property string title: action === "shutdown" ? "Shut down?" : action === "reboot" ? "Restart?" : "Suspend?"
    readonly property string body: action === "shutdown" ? "Your session will end and the computer will power off." : action === "reboot" ? "Your session will end and the computer will restart." : "The computer will sleep. Press any key to wake it."
    readonly property string confirmLabel: action === "shutdown" ? "Shut down" : action === "reboot" ? "Restart" : "Suspend"

    anchors.fill: parent
    visible: opacity > 0
    opacity: open ? 1 : 0

    Behavior on opacity {
        NumberAnimation {
            duration: 180
        }
    }

    onOpenChanged: {
        if (open)
            forceActiveFocus();
    }

    Keys.onEscapePressed: root.cancelled()
    Keys.onReturnPressed: root.cancelled()
    Keys.onEnterPressed: root.cancelled()

    Rectangle {
        anchors.fill: parent
        color: "#99000000"
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.cancelled()
    }

    Rectangle {
        id: dialog

        anchors.centerIn: parent
        width: 380 * root.uiScale
        height: 224 * root.uiScale
        color: config.surface
        border.width: 1
        border.color: config.outline
        scale: root.open ? 1 : 0.96

        Behavior on scale {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            anchors.fill: parent
        }

        Column {
            anchors.fill: parent
            anchors.margins: 26 * root.uiScale
            spacing: 8 * root.uiScale

            Row {
                spacing: 8 * root.uiScale

                Item {
                    width: 16 * root.uiScale
                    height: 14 * root.uiScale

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16 * root.uiScale
                        height: 3 * root.uiScale
                        color: config.primary
                    }
                }

                Text {
                    text: "CONFIRM"
                    color: config.outline
                    font.family: root.family
                    font.pixelSize: 10 * root.uiScale
                    font.weight: Font.Medium
                    font.letterSpacing: 2 * root.uiScale
                }
            }

            Text {
                text: root.title
                color: config.text
                font.family: root.family
                font.pixelSize: 24 * root.uiScale
                font.weight: Font.Medium
            }

            Text {
                width: parent.width
                text: root.body
                color: config.muted
                font.family: root.family
                font.pixelSize: 12.5 * root.uiScale
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                lineHeight: 1.25
            }

            Item {
                width: 1
                height: 8 * root.uiScale
            }

            Row {
                width: parent.width
                spacing: 10 * root.uiScale

                Rectangle {
                    width: (parent.width - 10 * root.uiScale) / 2
                    height: 40 * root.uiScale
                    color: cancelArea.containsMouse ? config.panelHigh : "transparent"
                    border.width: 1
                    border.color: cancelArea.containsMouse ? config.primary : config.outlineVariant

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

                    Text {
                        anchors.centerIn: parent
                        text: "Cancel"
                        color: config.text
                        font.family: root.family
                        font.pixelSize: 12 * root.uiScale
                    }

                    MouseArea {
                        id: cancelArea

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.cancelled()
                    }
                }

                Rectangle {
                    width: (parent.width - 10 * root.uiScale) / 2
                    height: 40 * root.uiScale
                    color: confirmArea.pressed ? Qt.darker(config.primary, 0.92) : config.primary

                    Behavior on color {
                        ColorAnimation {
                            duration: 140
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: root.confirmLabel
                        color: config.onPrimary
                        font.family: root.family
                        font.pixelSize: 12 * root.uiScale
                        font.weight: Font.Medium
                    }

                    MouseArea {
                        id: confirmArea

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.confirmed()
                    }
                }
            }
        }
    }
}