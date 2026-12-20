import QtQuick 2.15
import QtCore
import "../i18n/Strings.js" as Strings

Item {
    id: root
    width: parent ? parent.width * 0.5 : 400
    height: welcomeText.implicitHeight

    // Phrases live in i18n/Strings.js
    property var phrases: Strings.get(config.Language, Qt.locale().name).phrases
    property string currentPhrase: ""
    property int shown: 0
    property bool cursorOn: true

    // Each screen has its own copy of the theme: the phrase is shared through Settings
    Settings {
        id: shared
        location: "file:///var/lib/sddm/theme-background.conf"
        category: "welcome"
    }

    function show(phrase) {
        if (phrase === currentPhrase || phrases.indexOf(phrase) < 0) return
        shown = 0
        currentPhrase = phrase
        typing.restart()
    }

    function pickRandomPhrase() {
        var next = currentPhrase
        while (next === currentPhrase)
            next = phrases[Math.floor(Math.random() * phrases.length)]
        shared.setValue("phrase", next)
        shared.setValue("stamp", String(Date.now()))
        shared.sync()
        show(next)
    }

    // The first screen picks; the others copy its phrase if it is recent
    // callLater: Settings is not ready while components are being created
    Component.onCompleted: Qt.callLater(start)
    function start() {
        shared.sync()
        if (Date.now() - Number(shared.value("stamp", 0)) < 5000)
            show(String(shared.value("phrase", "")))
        if (currentPhrase === "")
            pickRandomPhrase()
    }

    Timer {
        interval: 500
        repeat: true
        running: true
        onTriggered: {
            shared.sync()
            root.show(String(shared.value("phrase", "")))
        }
    }

    Timer {
        id: typing
        interval: 45
        repeat: true
        onTriggered: {
            if (root.shown < root.currentPhrase.length) root.shown++
            else stop()
        }
    }

    Timer {
        interval: 500
        repeat: true
        running: true
        onTriggered: root.cursorOn = !root.cursorOn
    }

    Text {
        id: welcomeText
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: root.width
        textFormat: Text.StyledText
        text: "<font color='#b4befe'>&gt;</font> " + root.currentPhrase.substring(0, root.shown)
              + (root.cursorOn ? "<font color='#b4befe'>_</font>" : "")
        color: config.WelcomeColor
        style: Text.Outline
        styleColor: config.WelcomeOutlineColor
        font.family: config.FontFamily
        font.pointSize: parseFloat(config.WelcomeSize) * config.Scale
        font.bold: true
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.WordWrap
    }

    // Click the phrase to get another one
    MouseArea {
        anchors.fill: welcomeText
        cursorShape: Qt.PointingHandCursor
        onClicked: root.pickRandomPhrase()
    }
}
