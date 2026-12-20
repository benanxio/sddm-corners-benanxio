import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Window 2.15
import QtMultimedia
import QtCore
import "./components"

Rectangle {
    id: root
    height: Screen.height
    width: Screen.width
    color: "black"

    // ---- Background model, loaded from theme.conf ----
    ListModel {
        id: backgroundsModel
    }

    Component.onCompleted: {
        function toList(value) {
            if (!value) return []
            if (Array.isArray(value)) return value
            // QML may expose it as a QStringList: array-like but not a real Array
            if (typeof value === "object" && value.length !== undefined) {
                var arr = []
                for (var j = 0; j < value.length; j++) arr.push(value[j])
                return arr
            }
            // Plain string: split it
            return String(value).split(",")
        }

        var names = toList(config.BackgroundNames)
        var types = toList(config.BackgroundTypes)
        var paths = toList(config.BackgroundPaths)

        for (var i = 0; i < paths.length; i++) {
            var p = String(paths[i]).trim()
            if (p !== "") {
                backgroundsModel.append({
                    name: String(names[i] || ("background-" + (i + 1))).trim(),
                    type: String(types[i] || "image").trim(),
                    path: p
                })
            }
        }

        if (backgroundsModel.count === 0) {
            backgroundsModel.append({
                name: "background",
                type: "image",
                path: config.BgSource || ""
            })
        }

        Qt.callLater(readBgIndex)
    }

    // ---- Persisted across boots ----
    Settings {
        id: bgSettings
        location: "file:///var/lib/sddm/theme-background.conf"
        category: "background"
    }

    // Each screen has its own copy of the theme: the choice is shared through Settings
    property int bgIndex: 0

    function readBgIndex() {
        bgSettings.sync()
        var v = Number(bgSettings.value("currentIndex", 0))
        if (v >= 0 && v < backgroundsModel.count && v !== bgIndex) bgIndex = v
    }

    function firstImage() {
        for (var i = 0; i < backgroundsModel.count; i++)
            if (backgroundsModel.get(i).type === "image") return i
        return 0
    }

    function selectBackground(index) {
        bgIndex = index
        bgSettings.setValue("currentIndex", index)
        bgSettings.sync()
    }

    Timer {
        interval: 500
        repeat: true
        running: true
        onTriggered: root.readBgIndex()
    }

    property var currentBg: backgroundsModel.count > 0
        ? backgroundsModel.get(bgIndex)
        : { name: "", type: "image", path: "" }

    // ---- Dynamic loader ----
    Loader {
        id: bgLoader
        anchors.fill: parent
        sourceComponent: root.componentFor(root.currentBg.type)

        onLoaded: {
            item.source = Qt.resolvedUrl(root.currentBg.path)
            if (root.currentBg.type === "video") {
                item.play()
            }
        }
    }

    function componentFor(type) {
        if (type === "video") return videoComponent
        return type === "span" ? spanComponent : imageComponent
    }

    // One picture across all monitors: each screen shows its own slice.
    // With a single monitor it uses the file without the "-dual" suffix.
    Component {
        id: spanComponent
        Item {
            id: span
            property url source
            clip: true

            readonly property var desktop: {
                var s = Qt.application.screens
                var left = s[0].virtualX, top = s[0].virtualY, right = left, bottom = top
                for (var i = 0; i < s.length; i++) {
                    left = Math.min(left, s[i].virtualX)
                    top = Math.min(top, s[i].virtualY)
                    right = Math.max(right, s[i].virtualX + s[i].width)
                    bottom = Math.max(bottom, s[i].virtualY + s[i].height)
                }
                return { count: s.length, x: left, y: top, width: right - left, height: bottom - top }
            }
            readonly property bool single: desktop.count < 2

            Image {
                x: span.single ? 0 : span.desktop.x - span.Screen.virtualX
                y: span.single ? 0 : span.desktop.y - span.Screen.virtualY
                width: span.single ? span.width : span.desktop.width
                height: span.single ? span.height : span.desktop.height
                source: span.single ? String(span.source).replace("-dual", "") : span.source
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }
    }

    Component {
        id: imageComponent
        Image {
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }

    Component {
        id: videoComponent
        Video {
            fillMode: VideoOutput.PreserveAspectCrop
            loops: MediaPlayer.Infinite
            autoPlay: true
            volume: 0.0

            onErrorOccurred: {
                if (error !== MediaPlayer.NoError) {
                    console.log("Video error:", errorString, "-> falling back to an image")
                    root.selectBackground(root.firstImage())
                }
            }
        }
    }

    onCurrentBgChanged: {
        bgLoader.sourceComponent = undefined
        bgLoader.sourceComponent = componentFor(currentBg.type)
    }

    // Shading so text stays readable on any background
    Rectangle {
        anchors { top: parent.top; left: parent.left; right: parent.right }
        height: parent.height * 0.22
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#b011111b" }
            GradientStop { position: 1.0; color: "#0011111b" }
        }
    }
    Rectangle {
        anchors { bottom: parent.bottom; left: parent.left; right: parent.right }
        height: parent.height * 0.18
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0011111b" }
            GradientStop { position: 1.0; color: "#b011111b" }
        }
    }

    Item {
        anchors {
            fill: parent
            margins: config.Padding
        }
        DateTimePanel {
            anchors {
                top: parent.top
                right: parent.right
            }
        }
        WelcomePanel {
            anchors {
                top: parent.top
                left: parent.left
            }
        }
        StatusPanel {
            anchors {
                bottom: parent.bottom
                bottomMargin: -config.Padding * 0.6
                horizontalCenter: parent.horizontalCenter
            }
        }
        LoginPanel {
            anchors { fill: parent }
            bgModel: backgroundsModel
            bgIndex: root.bgIndex

            onBackgroundSelected: index => {
                root.selectBackground(index)
            }
        }
    }
}
