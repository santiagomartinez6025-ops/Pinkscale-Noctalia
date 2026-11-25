import QtQuick
import QtQuick.Effects
import "components"

Rectangle {
    id: root

    width: 1920
    height: 1080
    color: config.bg

    readonly property real cardH: height * 0.70
    readonly property real cardW: Math.min(cardH * 16 / 9, width * 0.92)
    readonly property real cardScale: cardH / 756
    readonly property real innerW: cardW - 64 * cardScale
    readonly property real gap: 40 * cardScale
    readonly property real sideW: 300 * cardScale
    readonly property real centerW: Math.max(320 * cardScale, innerW - 2 * sideW - 2 * gap)

    readonly property color cBg: config.bg
    readonly property color cSurface: config.surface
    readonly property color cPanel: config.panel
    readonly property color cPanelHigh: config.panelHigh
    readonly property color cText: config.text
    readonly property color cMuted: config.muted
    readonly property color cOutline: config.outline
    readonly property color cOutlineVariant: config.outlineVariant
    readonly property color cPrimary: config.primary
    readonly property color cSecondary: config.secondary
    readonly property color cOnPrimary: config.onPrimary

    readonly property string iconFont: msFont.status === FontLoader.Ready ? msFont.name : "Material Symbols Rounded"
    readonly property string uiFont: gsFont.status === FontLoader.Ready ? gsFont.name : config.font
    readonly property string hostname: sddm.hostName && sddm.hostName.length > 0 ? sddm.hostName : "archlinux"

    readonly property string previewUser: config.previewUser ? config.previewUser : ""

    readonly property string lastUser: {
        if (typeof userModel === "undefined")
            return previewUser;
        if (userModel.lastUser)
            return userModel.lastUser;
        try {
            if (userModel.count > 0)
                return userModel.get(0).name;
        } catch (e) {
            return previewUser;
        }
        return previewUser;
    }

    property var sessionNames: []

    property string currentUser: lastUser
    property bool changeUser: false
    property int sessionIndex: typeof sessionModel !== "undefined" && sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    readonly property string sessionName: {
        var n = sessionNames[sessionIndex];
        if (n && n.length > 0)
            return n;
        if (config.previewSession)
            return config.previewSession;
        return "Hyprland";
    }
    readonly property string initial: currentUser.length > 0 ? currentUser.charAt(0).toUpperCase() : "?"

    property string hours: Qt.formatTime(new Date(), "hh")
    property string minutes: Qt.formatTime(new Date(), "mm")
    property string dateText: Qt.formatDate(new Date(), "dddd • d MMMM").toUpperCase()
    property string kernelText: ""
    property string uptimeText: ""
    property string errorText: ""
    property string pendingPower: ""
    property bool loggingIn: false

    function tick() {
        var d = new Date();
        hours = Qt.formatTime(d, "hh");
        minutes = Qt.formatTime(d, "mm");
        dateText = Qt.formatDate(d, "dddd • d MMMM").toUpperCase();
    }

    function readFile(path) {
        try {
            var xhr = new XMLHttpRequest();
            xhr.open("GET", "file://" + path, false);
            xhr.send();
            if (xhr.status === 0 || xhr.status === 200)
                return xhr.responseText;
        } catch (e) {
            return "";
        }
        return "";
    }

    function formatUptime(seconds) {
        var d = Math.floor(seconds / 86400);
        var h = Math.floor(seconds % 86400 / 3600);
        var m = Math.floor(seconds % 3600 / 60);
        if (d > 0)
            return d + "d " + h + "h";
        if (h > 0)
            return h + "h " + m + "m";
        return m + "m";
    }

    function refreshSystem() {
        var kernel = readFile("/proc/sys/kernel/osrelease").trim();
        kernelText = kernel.length > 0 ? kernel : "";
        var uptime = readFile("/proc/uptime").trim().split(/\s+/)[0];
        if (uptime.length > 0)
            uptimeText = formatUptime(parseFloat(uptime));
    }

    function doLogin() {
        if (loggingIn)
            return;
        errorText = "";
        if (currentUser.length === 0) {
            changeUser = true;
            passwordField.focusUser();
            return;
        }
        if (passwordField.password.length === 0) {
            passwordField.forceFocus();
            return;
        }
        sddm.login(currentUser, passwordField.password, sessionIndex);
    }

    function performPower() {
        var action = pendingPower;
        pendingPower = "";
        if (action === "suspend")
            sddm.suspend();
        else if (action === "reboot")
            sddm.reboot();
        else if (action === "shutdown")
            sddm.powerOff();
    }

    FontLoader {
        id: gsFont

        source: "assets/GoogleSansFlex.ttf"
    }

    // Bundle the icon font so the greeter does not depend on it being installed
    // system-wide (it is not, which made every icon render as its ligature name).
    FontLoader {
        id: msFont

        source: "assets/MaterialSymbolsRounded.ttf"
    }

    Item {
        visible: false

        Repeater {
            model: typeof sessionModel !== "undefined" ? sessionModel : []

            delegate: Item {
                Component.onCompleted: {
                    var names = root.sessionNames.slice();
                    names[index] = name;
                    root.sessionNames = names;
                }
            }
        }
    }

    // The background is the live desktop wallpaper, pixel for pixel, with no
    // blur or tint. Keeping it untouched makes the greeter disappear into the
    // desktop instead of jumping to a different image when the session starts.
    Image {
        anchors.fill: parent
        source: "background.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
        cache: true
    }

    Item {
        id: cardGroup

        anchors.centerIn: parent
        width: root.cardW
        height: root.cardH
        opacity: 0
        scale: 0.98
        transformOrigin: Item.Center

        Rectangle {
            anchors.fill: parent
            color: root.cSurface
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "#b3000000"
                shadowBlur: 1.0
                shadowHorizontalOffset: 0
                shadowVerticalOffset: 24 * root.cardScale
                blurMax: 64
            }
        }

        Rectangle {
            id: card

            anchors.fill: parent
            color: root.cSurface
            border.width: 1
            border.color: Qt.alpha(root.cOutline, 0.35)

            Row {
                anchors.fill: parent
                anchors.margins: 32 * root.cardScale
                spacing: root.gap

                SystemPanel {
                    width: root.sideW
                    height: parent.height
                    uiScale: root.cardScale
                    family: root.uiFont
                    hostname: root.hostname
                    user: root.currentUser
                    session: root.sessionName
                    kernel: root.kernelText
                    uptime: root.uptimeText
                }

                Item {
                    width: root.centerW
                    height: parent.height

                    Column {
                        width: parent.width
                        anchors.top: parent.top
                        anchors.topMargin: 24 * root.cardScale
                        spacing: 0

                        Clock {
                            x: (parent.width - implicitWidth) / 2
                            hours: root.hours
                            minutes: root.minutes
                            uiScale: root.cardScale
                            family: root.uiFont
                        }

                        Item {
                            width: 1
                            height: 8 * root.cardScale
                        }

                        Text {
                            width: parent.width
                            height: 26 * root.cardScale
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: root.dateText
                            color: root.cMuted
                            font.family: root.uiFont
                            font.pixelSize: 21 * root.cardScale
                            font.weight: Font.DemiBold
                            font.letterSpacing: 2.2 * root.cardScale
                            elide: Text.ElideRight
                        }

                        Item {
                            width: 1
                            height: 40 * root.cardScale
                        }

                        Rectangle {
                            x: (parent.width - width) / 2
                            width: 180 * root.cardScale
                            height: width
                            color: root.cPanelHigh
                            border.width: 2 * root.cardScale
                            border.color: root.cPrimary

                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: 10 * root.cardScale
                                color: "transparent"
                                border.width: 1 * root.cardScale
                                border.color: Qt.alpha(root.cOutline, 0.35)
                            }

                            Text {
                                anchors.centerIn: parent
                                text: root.initial
                                color: root.cPrimary
                                font.family: root.uiFont
                                font.pixelSize: 68 * root.cardScale
                                font.weight: Font.Medium
                            }
                        }

                        Item {
                            width: 1
                            height: 14 * root.cardScale
                        }

                        Row {
                            x: (parent.width - width) / 2
                            spacing: 8 * root.cardScale

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.currentUser.length > 0 ? root.currentUser : "user"
                                color: root.cText
                                font.family: root.uiFont
                                font.pixelSize: 20 * root.cardScale
                                font.weight: Font.Medium
                            }

                            Item {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 22 * root.cardScale
                                height: 22 * root.cardScale

                                Text {
                                    anchors.centerIn: parent
                                    text: root.changeUser ? "close" : "swap_horiz"
                                    color: userSwitchArea.containsMouse ? root.cPrimary : root.cOutline
                                    font.family: root.iconFont
                                    font.pixelSize: 18 * root.cardScale

                                    Behavior on color {
                                        ColorAnimation {
                                            duration: 140
                                        }
                                    }
                                }

                                MouseArea {
                                    id: userSwitchArea

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (root.changeUser) {
                                            root.changeUser = false;
                                            root.currentUser = root.lastUser;
                                        } else {
                                            root.changeUser = true;
                                        }
                                        root.errorText = "";
                                    }
                                }
                            }
                        }

                        Item {
                            width: 1
                            height: 26 * root.cardScale
                        }

                        PasswordField {
                            id: passwordField

                            x: (parent.width - width) / 2
                            width: parent.width * 0.8
                            uiScale: root.cardScale
                            family: root.uiFont
                            iconFamily: root.iconFont
                            user: root.currentUser
                            lastUser: root.lastUser
                            changeUser: root.changeUser

                            onSubmitted: root.doLogin()
                            onTyped: root.errorText = ""
                            onUserEdited: function(value) {
                                root.currentUser = value;
                                root.errorText = "";
                            }
                            onUseLastUser: {
                                root.currentUser = root.lastUser;
                                root.changeUser = false;
                                root.errorText = "";
                                passwordField.forceFocus();
                            }
                        }

                        Item {
                            width: 1
                            height: 10 * root.cardScale
                        }

                        Text {
                            width: parent.width
                            height: visible ? 20 * root.cardScale : 0
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            visible: root.errorText.length > 0
                            text: root.errorText
                            color: config.error
                            font.family: root.uiFont
                            font.pixelSize: 13 * root.cardScale
                            font.weight: Font.Medium
                            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                        }
                    }
                }

                SessionPanel {
                    width: root.sideW
                    height: parent.height
                    uiScale: root.cardScale
                    family: root.uiFont
                    iconFamily: root.iconFont
                    currentIndex: root.sessionIndex

                    onSessionSelected: function(index) {
                        root.sessionIndex = index;
                    }
                    onPowerRequested: function(action) {
                        root.pendingPower = action;
                    }
                }
            }
        }
    }

    ConfirmDialog {
        id: confirmDialog

        open: root.pendingPower.length > 0
        action: root.pendingPower
        uiScale: root.cardScale
        family: root.uiFont

        onConfirmed: root.performPower()
        onCancelled: root.pendingPower = ""
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.tick()
    }

    Timer {
        interval: 60 * 1000
        running: true
        repeat: true
        onTriggered: root.refreshSystem()
    }

    Timer {
        interval: 280
        running: true
        repeat: false
        onTriggered: passwordField.forceFocus()
    }

    Timer {
        interval: 120
        running: true
        repeat: false
        onTriggered: intro.start()
    }

    ParallelAnimation {
        id: intro

        NumberAnimation {
            target: cardGroup
            property: "opacity"
            to: 1
            duration: 520
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: cardGroup
            property: "scale"
            to: 1
            duration: 620
            easing.type: Easing.OutQuint
        }
    }

    // On a successful login the greeter only lives for a moment. Fade the card
    // out quickly so the untouched wallpaper underneath is the last thing seen
    // before Hyprland takes over.
    ParallelAnimation {
        id: loginFade

        NumberAnimation {
            target: cardGroup
            property: "opacity"
            to: 0
            duration: 180
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: cardGroup
            property: "scale"
            to: 1.015
            duration: 220
            easing.type: Easing.OutCubic
        }
    }

    Connections {
        target: sddm

        function onLoginFailed() {
            root.errorText = "Incorrect password. Try again.";
            passwordField.clear();
            passwordField.forceFocus();
            passwordField.shake();
        }

        function onLoginSucceeded() {
            root.errorText = "";
            root.loggingIn = true;
            loginFade.start();
        }
    }

    Keys.onEscapePressed: {
        if (root.pendingPower.length > 0) {
            root.pendingPower = "";
            return;
        }
        if (root.changeUser) {
            root.changeUser = false;
            root.currentUser = root.lastUser;
            passwordField.forceFocus();
            return;
        }
        passwordField.clear();
    }

    Component.onCompleted: {
        tick();
        refreshSystem();
        if (root.currentUser.length === 0)
            root.changeUser = true;
    }
}