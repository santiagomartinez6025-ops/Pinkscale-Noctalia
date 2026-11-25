import QtQuick

Item {
    id: root

    property real uiScale: 1
    property string family: "Noto Sans"
    property string iconFamily: "Material Symbols Rounded"
    property string user: ""
    property string lastUser: ""
    property bool changeUser: false

    readonly property bool hasPassword: passwordInput.text.length > 0
    readonly property alias password: passwordInput.text

    signal submitted()
    signal userEdited(string value)
    signal useLastUser()
    signal typed()

    implicitWidth: 480 * uiScale
    implicitHeight: column.implicitHeight

    function clear() {
        passwordInput.text = "";
    }

    function forceFocus() {
        if (root.changeUser)
            userInput.forceActiveFocus();
        else
            passwordInput.forceActiveFocus();
    }

    function focusUser() {
        userInput.forceActiveFocus();
    }

    function shake() {
        shakeAnim.restart();
    }

    onChangeUserChanged: {
        if (changeUser) {
            userInput.text = root.user;
            userInput.forceActiveFocus();
        } else {
            passwordInput.forceActiveFocus();
        }
    }

    Column {
        id: column

        width: parent.width
        spacing: 12 * root.uiScale

        Rectangle {
            id: userPill

            width: parent.width
            height: 48 * root.uiScale
            visible: root.changeUser
            color: config.panel
            radius: height / 2
            border.width: userInput.activeFocus ? 2 : 1
            border.color: userInput.activeFocus ? config.primary : config.outlineVariant

            Behavior on border.color {
                ColorAnimation {
                    duration: 160
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: userInput.forceActiveFocus()
            }

            Text {
                id: userIcon

                anchors.left: parent.left
                anchors.leftMargin: 18 * root.uiScale
                anchors.verticalCenter: parent.verticalCenter
                text: "person"
                color: userInput.activeFocus ? config.primary : config.outline
                font.family: root.iconFamily
                font.pixelSize: 20 * root.uiScale

                Behavior on color {
                    ColorAnimation {
                        duration: 160
                    }
                }
            }

            TextInput {
                id: userInput

                anchors.left: userIcon.right
                anchors.leftMargin: 12 * root.uiScale
                anchors.right: parent.right
                anchors.rightMargin: 18 * root.uiScale
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                text: root.user
                color: config.text
                font.family: root.family
                font.pixelSize: 16 * root.uiScale
                selectionColor: config.primary
                selectedTextColor: config.onPrimary
                selectByMouse: true

                onTextEdited: root.userEdited(text)

                KeyNavigation.tab: passwordInput
                KeyNavigation.down: passwordInput

                onAccepted: root.submitted()
            }

            Text {
                anchors.left: userInput.left
                anchors.verticalCenter: parent.verticalCenter
                visible: userInput.text.length === 0
                text: "username"
                color: config.outline
                font.family: root.family
                font.pixelSize: 16 * root.uiScale
            }
        }

        Rectangle {
            id: pill

            width: parent.width
            height: 56 * root.uiScale
            color: config.panel
            radius: height / 2
            border.width: passwordInput.activeFocus ? 2 : 1
            border.color: passwordInput.activeFocus ? config.primary : config.outlineVariant

            Behavior on border.color {
                ColorAnimation {
                    duration: 160
                }
            }

            transform: Translate {
                id: shakeTranslate
            }

            MouseArea {
                z: -1
                anchors.fill: parent
                onClicked: passwordInput.forceActiveFocus()
            }

            Text {
                id: lockIcon

                anchors.left: parent.left
                anchors.leftMargin: 20 * root.uiScale
                anchors.verticalCenter: parent.verticalCenter
                text: passwordInput.echoMode === TextInput.Normal ? "lock_open" : "lock"
                color: passwordInput.activeFocus ? config.primary : config.outline
                font.family: root.iconFamily
                font.pixelSize: 22 * root.uiScale

                Behavior on color {
                    ColorAnimation {
                        duration: 160
                    }
                }
            }

            TextInput {
                id: passwordInput

                anchors.left: lockIcon.right
                anchors.leftMargin: 12 * root.uiScale
                anchors.right: revealButton.left
                anchors.rightMargin: revealButton.visible ? 8 * root.uiScale : 0
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                echoMode: TextInput.Password
                passwordCharacter: "●"
                passwordMaskDelay: 0
                color: config.text
                font.family: root.family
                font.pixelSize: 17 * root.uiScale
                font.letterSpacing: 3 * root.uiScale
                selectionColor: config.primary
                selectedTextColor: config.onPrimary
                selectByMouse: true

                onTextEdited: root.typed()

                onAccepted: root.submitted()
            }

            Text {
                anchors.left: passwordInput.left
                anchors.verticalCenter: parent.verticalCenter
                visible: passwordInput.text.length === 0
                text: "Enter your password"
                color: config.outline
                font.family: root.family
                font.pixelSize: 16 * root.uiScale
            }

            Item {
                id: revealButton

                anchors.right: arrowButton.left
                anchors.rightMargin: visible ? 8 * root.uiScale : 0
                anchors.verticalCenter: parent.verticalCenter
                width: visible ? 32 * root.uiScale : 0
                height: 32 * root.uiScale
                visible: passwordInput.text.length > 0

                Text {
                    anchors.centerIn: parent
                    text: passwordInput.echoMode === TextInput.Normal ? "visibility_off" : "visibility"
                    color: revealArea.containsMouse ? config.text : config.outline
                    font.family: root.iconFamily
                    font.pixelSize: 20 * root.uiScale
                }

                MouseArea {
                    id: revealArea

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: passwordInput.echoMode = passwordInput.echoMode === TextInput.Password ? TextInput.Normal : TextInput.Password
                }
            }

            Rectangle {
                id: arrowButton

                anchors.right: parent.right
                anchors.rightMargin: 8 * root.uiScale
                anchors.verticalCenter: parent.verticalCenter
                width: 40 * root.uiScale
                height: 40 * root.uiScale
                radius: width / 2
                color: root.hasPassword ? config.primary : config.panelHigh
                scale: arrowArea.pressed ? 0.92 : 1

                Behavior on color {
                    ColorAnimation {
                        duration: 160
                    }
                }

                Behavior on scale {
                    NumberAnimation {
                        duration: 90
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: "arrow_forward"
                    color: root.hasPassword ? config.onPrimary : config.outline
                    font.family: root.iconFamily
                    font.pixelSize: 20 * root.uiScale
                }

                MouseArea {
                    id: arrowArea

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.submitted()
                }
            }
        }

        Item {
            width: parent.width
            height: visible ? 14 * root.uiScale : 0
            visible: root.changeUser && root.lastUser.length > 0

            Text {
                anchors.centerIn: parent
                text: "Use last user"
                color: useLastArea.containsMouse ? config.primary : config.outline
                font.family: root.family
                font.pixelSize: 11.5 * root.uiScale
                font.letterSpacing: 0.6 * root.uiScale

                MouseArea {
                    id: useLastArea

                    anchors.fill: parent
                    anchors.margins: -6 * root.uiScale
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.useLastUser()
                }
            }
        }
    }

    SequentialAnimation {
        id: shakeAnim

        NumberAnimation {
            target: shakeTranslate
            property: "x"
            to: -8 * root.uiScale
            duration: 55
            easing.type: Easing.OutQuad
        }

        NumberAnimation {
            target: shakeTranslate
            property: "x"
            to: 8 * root.uiScale
            duration: 70
            easing.type: Easing.InOutQuad
        }

        NumberAnimation {
            target: shakeTranslate
            property: "x"
            to: -5 * root.uiScale
            duration: 60
            easing.type: Easing.InOutQuad
        }

        NumberAnimation {
            target: shakeTranslate
            property: "x"
            to: 0
            duration: 60
            easing.type: Easing.OutQuad
        }
    }
}