// livery login screen (SDDM). One file, eight layouts, matching skins/lock/*.
// This code handles the password, so it is installed root-owned; everything a
// variant changes arrives as plain values in theme.conf (see tpl/greeter.conf.tpl).
import QtQuick

Rectangle {
    id: root
    width: 1920; height: 1280
    color: val("bg", "#101010")

    // sizes and offsets below are hyprlock's: logical pixels on a 1280-high
    // screen, y measured upwards, font sizes in points
    readonly property real u: height / 1280
    function val(k, d) { var v = config[k]; return v === undefined || v === null || v === "" ? d : v }
    function num(k, d) { var n = parseFloat(config[k]); return isNaN(n) ? d : n }
    function ink(name) { return val(name, "#d0d0d0") }

    readonly property var layouts: ({
        centre:   { clock: [0, 130, "c", "c", 96, "hi"], date: [0, 30, "c", "c", 16, "fg"],
                    field: [0, -70, "c", "c", 300, 46], caption: [0, 40, "c", "b", 11] },
        altar:    { head: [0, 250, "c", "c", 22, "accent"], clock: [0, 120, "c", "c", 120, "hi"], date: [0, 10, "c", "c", 17, "accent"],
                    field: [0, -90, "c", "c", 320, 44], caption: [0, 60, "c", "b", 13], edge: "accent", thin: true },
        tty:      { head: [60, -60, "l", "t", 18, "fg"], date: [60, -92, "l", "t", 18, "muted"], dateFormat: "%H:%M:%S  %d-%b-%y",
                    field: [48, -124, "l", "t", 420, 44], bare: true },
        page:     { panel: [0, 60, "c", "c", 620, 560, "muted", 1], head: [0, 210, "c", "c", 34, "hi"], clock: [0, 90, "c", "c", 74, "accent"],
                    sub: [0, 0, "c", "c", 16, "fg"], field: [0, -80, "c", "c", 300, 42], caption: [0, 50, "c", "b", 12],
                    edge: "fg", thin: true, italic: true },
        sheet:    { panel: [-60, 60, "r", "b", 520, 260, "fg", 2], clock: [-330, 185, "r", "b", 72, "hi"], date: [-90, 215, "r", "b", 13, "fg"],
                    head: [-90, 270, "r", "b", 14, "accent"], field: [-90, 120, "r", "b", 460, 40], caption: [-90, 82, "r", "b", 10],
                    edge: "fg", thin: true },
        heavy:    { clock: [70, -90, "l", "t", 230, "accent"], clockFormat: "%H%M", head: [84, -60, "l", "t", 26, "hi"],
                    field: [-84, 120, "r", "b", 420, 54], caption: [-84, 84, "r", "b", 12], edge: "accent", border: 3 },
        console:  { head: [0, -60, "c", "t", 14, "accent"], clock: [0, 210, "c", "b", 88, "accent"], date: [0, 180, "c", "b", 13, "data"],
                    field: [0, 110, "c", "b", 340, 40], caption: [0, 60, "c", "b", 11], edge: "accent", thin: true },
        terminal: { head: [60, -50, "l", "t", 14, "accentFg"], chip: true, clock: [56, 60, "l", "c", 110, "hi"], date: [64, -40, "l", "c", 14, "muted"],
                    upper: true, field: [60, -120, "l", "c", 380, 42], caption: [-60, 50, "r", "b", 10], edge: "accent" }
    })
    readonly property var lay: layouts[val("layout", "centre")] || layouts.centre

    function atX(p, w) { return p[2] === "l" ? p[0] * u : p[2] === "r" ? width - w + p[0] * u : (width - w) / 2 + p[0] * u }
    function atY(p, h) { return p[3] === "t" ? -p[1] * u : p[3] === "b" ? height - h - p[1] * u : (height - h) / 2 - p[1] * u }

    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }
    function two(n) { return (n < 10 ? "0" : "") + n }
    function strftime(f, d) {
        var l = Qt.locale("en_GB")
        return f.replace(/%(-?[A-Za-z])/g, function (m, c) {
            switch (c) {
            case "H": return two(d.getHours());   case "M": return two(d.getMinutes());  case "S": return two(d.getSeconds())
            case "d": return two(d.getDate());    case "-d": return "" + d.getDate();    case "m": return two(d.getMonth() + 1)
            case "Y": return "" + d.getFullYear(); case "y": return two(d.getFullYear() % 100)
            case "A": return d.toLocaleString(l, "dddd"); case "a": return d.toLocaleString(l, "ddd")
            case "B": return d.toLocaleString(l, "MMMM"); case "b": return d.toLocaleString(l, "MMM")
            case "j": return ("00" + Math.round((new Date(d.getFullYear(), d.getMonth(), d.getDate(), 12) - new Date(d.getFullYear(), 0, 0, 12)) / 86400000)).slice(-3)
            }
            return m
        })
    }

    FontLoader { id: face; source: root.val("fontFile", "") === "" ? "" : "file://" + config.fontFile }
    readonly property string family: face.status === FontLoader.Ready ? face.name : "Sans"

    component Line: Text {
        property var p
        visible: p !== undefined && text !== ""
        x: p ? root.atX(p, width) : 0
        y: p ? root.atY(p, height) : 0
        color: root.ink(p && p[5] ? p[5] : "muted")
        font.family: root.family
        font.pixelSize: Math.max(1, Math.round((p ? p[4] : 12) * 1.333 * root.u))
        textFormat: Text.PlainText
    }

    Image {
        anchors.fill: parent
        source: root.val("background", "") === "" ? "" : "file://" + config.background
        fillMode: Image.PreserveAspectCrop
        cache: false
    }
    Rectangle { anchors.fill: parent; color: "black"; opacity: 1 - root.num("dim", 0.75) }

    // SDDM draws this on every screen; only the primary one takes the password
    Item {
        id: form
        width: root.width; height: root.height
        // slide up when the on-screen keyboard would cover the password
        y: osk.shown ? -Math.max(0, field.y + field.height + 24 * root.u - osk.y) : 0
        visible: typeof primaryScreen === "undefined" || primaryScreen

        Rectangle {
            readonly property var p: root.lay.panel
            visible: p !== undefined
            width: p ? p[4] * root.u : 0; height: p ? p[5] * root.u : 0
            x: p ? root.atX(p, width) : 0; y: p ? root.atY(p, height) : 0
            color: root.ink("bg")
            border.color: root.ink(p ? p[6] : "line"); border.width: p ? Math.max(1, p[7] * root.u) : 0
        }
        Rectangle {
            visible: root.lay.chip === true && headLine.visible
            color: root.ink("accent"); anchors.fill: headLine
        }
        Line { id: headLine; p: root.lay.head; text: root.val("head", ""); font.italic: root.lay.italic === true }
        Line {
            visible: root.lay.chip === true
            p: [0, 0, "l", "t", 14, "accent"]; text: root.val("sub", "")
            x: headLine.x + headLine.width + 16 * root.u; y: headLine.y
        }
        Line { p: root.lay.sub; text: root.val("sub", ""); font.italic: root.lay.italic === true }
        Line { p: root.lay.clock; text: root.strftime(root.lay.clockFormat || "%H:%M", root.now) }
        Line {
            p: root.lay.date
            text: root.strftime(root.lay.dateFormat || root.val("dateFormat", "%A, %-d %B"), root.now)
            font.capitalization: root.lay.upper === true ? Font.AllUppercase : Font.MixedCase
        }
        Line { p: root.lay.caption; text: root.val("caption", "") }

        Rectangle {
            id: field
            readonly property var p: root.lay.field
            property bool failed: false
            property bool checking: false
            readonly property bool bare: root.lay.bare === true
            width: p[4] * root.u; height: p[5] * root.u
            x: root.atX(p, width); y: root.atY(p, height)
            color: bare ? "transparent" : root.ink("bg")
            radius: root.lay.thin === true || root.lay.border !== undefined ? 0 : root.num("radius", 0) * root.u
            border.width: bare ? 0 : Math.max(1, (root.lay.thin === true ? 1 : root.lay.border || root.num("borderWidth", 1)) * root.u)
            border.color: failed ? root.ink("alert") : checking ? root.ink("data") : keyboard.capsLock ? root.ink("warn") : root.ink(root.lay.edge || "line")

            Text {
                visible: password.text === ""
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: field.bare ? undefined : parent.horizontalCenter
                x: 12 * root.u
                text: field.failed ? root.val("failText", "Wrong password") : keyboard.capsLock ? "caps lock" : root.val("hint", "")
                color: field.failed ? root.ink("alert") : root.ink("muted")
                font.family: root.family; font.pixelSize: Math.round((field.bare ? 24 : 16) * root.u)
                textFormat: Text.PlainText
            }
            TextInput {
                id: password
                anchors.fill: parent
                anchors.leftMargin: 12 * root.u; anchors.rightMargin: 12 * root.u
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: field.bare ? TextInput.AlignLeft : TextInput.AlignHCenter
                echoMode: TextInput.Password; passwordCharacter: "•"
                color: root.ink("fg"); clip: true; focus: true
                enabled: !field.checking
                font.family: root.family; font.pixelSize: Math.round(22 * root.u)
                KeyNavigation.tab: user
                onTextChanged: if (text !== "") field.failed = false
                onAccepted: {
                    if (text === "" || user.text === "") return
                    field.checking = true
                    sddm.login(user.text, text, controls.session)
                }
            }
        }

        // who, which session, and power
        Rectangle {
            anchors.fill: controls; anchors.margins: -12 * root.u
            color: root.ink("bg"); opacity: 0.7; radius: field.radius
        }
        Row {
            id: controls
            property int session: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
            x: root.width - width - 40 * root.u; y: 32 * root.u - form.y
            spacing: 26 * root.u

            TextInput {
                id: user
                text: userModel.lastUser
                width: Math.max(contentWidth + 4, 60 * root.u)
                color: activeFocus ? root.ink("accent") : root.ink("fg")
                font.family: root.family; font.pixelSize: Math.round(17 * root.u)
                KeyNavigation.tab: password
                onAccepted: password.forceActiveFocus()
            }
            Repeater { // session names live in the model; show the chosen one, click for the next
                id: sessions
                model: sessionModel
                Action {
                    visible: index === controls.session
                    label: name
                    onChosen: controls.session = (controls.session + 1) % sessions.count
                }
            }
            Action {
                label: "keyboard"; visible: osk.status === Loader.Ready
                onChosen: { osk.wanted = !osk.wanted; password.forceActiveFocus(); if (osk.wanted) Qt.inputMethod.show() }
            }
            Action { label: "sleep"; visible: sddm.canSuspend; onChosen: sddm.suspend() }
            Action { label: "restart"; visible: sddm.canReboot; onChosen: sddm.reboot() }
            Action { label: "shut down"; visible: sddm.canPowerOff; onChosen: sddm.powerOff() }
        }
    }

    // With InputMethod=qtvirtualkeyboard, Qt pops its own keyboard over the
    // password unless the theme has one. Ours stays hidden until asked for.
    Loader {
        id: osk
        property bool wanted: false
        readonly property bool shown: wanted && Qt.inputMethod.visible
        source: "Keyboard.qml"
        width: root.width * 0.6
        x: (root.width - width) / 2; y: root.height - height
        visible: shown
    }
    Connections {
        target: Qt.inputMethod
        function onVisibleChanged() { if (!Qt.inputMethod.visible) osk.wanted = false }
    }

    component Action: Text {
        property string label
        signal chosen
        text: label
        color: area.containsMouse ? root.ink("accent") : root.ink("fg")
        font.family: root.family; font.pixelSize: Math.round(17 * root.u)
        textFormat: Text.PlainText
        MouseArea { id: area; anchors.fill: parent; anchors.margins: -8 * root.u; hoverEnabled: true; onClicked: { parent.chosen(); password.forceActiveFocus() } }
    }

    Connections {
        target: sddm
        function onLoginFailed() { field.checking = false; field.failed = true; password.text = ""; password.forceActiveFocus() }
    }
    Component.onCompleted: (user.text === "" ? user : password).forceActiveFocus()
}
