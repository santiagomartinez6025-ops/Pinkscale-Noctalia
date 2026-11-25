import QtQuick

Rectangle {
    id: root

    property real uiScale: 1
    property string family: "Noto Sans"
    property string hostname: ""
    property string user: ""
    property string session: ""
    property string kernel: ""
    property string uptime: ""

    color: config.panel

    Image {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 20 * root.uiScale
        anchors.bottomMargin: 54 * root.uiScale
        width: 180 * root.uiScale
        height: width
        source: "../assets/arch.svg"
        fillMode: Image.PreserveAspectFit
        opacity: 0.055
        smooth: true
    }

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
                text: "SYSTEM"
                color: config.outline
                font.family: root.family
                font.pixelSize: 10 * root.uiScale
                font.weight: Font.Medium
                font.letterSpacing: 2 * root.uiScale
            }
        }

        Item {
            width: 1
            height: 22 * root.uiScale
        }

        Row {
            width: parent.width
            spacing: 12 * root.uiScale

            Image {
                width: 40 * root.uiScale
                height: 40 * root.uiScale
                source: "../assets/arch.svg"
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            Column {
                Text {
                    width: 200 * root.uiScale
                    text: root.hostname.length > 0 ? root.hostname : "archlinux"
                    color: config.text
                    font.family: root.family
                    font.pixelSize: 18 * root.uiScale
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }

                Text {
                    text: "Arch Linux"
                    color: config.muted
                    font.family: root.family
                    font.pixelSize: 12 * root.uiScale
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
            height: 18 * root.uiScale
        }

        InfoRow {
            width: parent.width
            label: "USER"
            value: root.user
            uiScale: root.uiScale
            family: root.family
        }

        InfoRow {
            width: parent.width
            label: "SESSION"
            value: root.session
            uiScale: root.uiScale
            family: root.family
        }

        InfoRow {
            width: parent.width
            label: "KERNEL"
            value: root.kernel
            uiScale: root.uiScale
            family: root.family
        }

        InfoRow {
            width: parent.width
            label: "UPTIME"
            value: root.uptime
            uiScale: root.uiScale
            family: root.family
        }

        InfoRow {
            width: parent.width
            label: "THEME"
            value: "Pinkscale"
            uiScale: root.uiScale
            family: root.family
        }
    }

    Row {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 26 * root.uiScale
        spacing: 8 * root.uiScale

        Item {
            width: 6 * root.uiScale
            height: 12 * root.uiScale

            Rectangle {
                anchors.centerIn: parent
                width: 6 * root.uiScale
                height: 6 * root.uiScale
                radius: width / 2
                color: config.primary

                SequentialAnimation on opacity {
                    loops: Animation.Infinite

                    NumberAnimation {
                        to: 0.3
                        duration: 1200
                        easing.type: Easing.InOutSine
                    }

                    NumberAnimation {
                        to: 1
                        duration: 1200
                        easing.type: Easing.InOutSine
                    }
                }
            }
        }

        Text {
            text: "READY TO SIGN IN"
            color: config.outline
            font.family: root.family
            font.pixelSize: 9.5 * root.uiScale
            font.letterSpacing: 1.6 * root.uiScale
        }
    }
}