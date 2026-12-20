import QtQuick 2.15
import QtQuick.Controls 2.15
import Qt5Compat.GraphicalEffects
import "../i18n/Strings.js" as Strings

TextField {
    id: passwordField
    focus: true
    selectByMouse: true

    property bool showPassword: false
    property var tr: Strings.get(config.Language, Qt.locale().name)

    echoMode: showPassword ? TextInput.Normal
                            : (config.HidePassword === "true" ? TextInput.Password : TextInput.Normal)
    passwordCharacter: "•"

    font {
        family: config.FontFamily
        pointSize: config.FontSize
        bold: true
    }
    placeholderText: config.PassPlaceholderText || tr.password
    placeholderTextColor: "#a6adc8"
    horizontalAlignment: TextInput.AlignHCenter
    color: config.InputTextColor
    selectionColor: config.InputTextColor
    renderType: Text.NativeRendering

    leftPadding: toggleIcon.width + 20
    rightPadding: toggleIcon.width + 20

    states: [
        State {
            name: "focused"
            when: passwordField.activeFocus
            PropertyChanges {
                target: passFieldBg
                color: Qt.darker(config.InputColor, 1.2)
                border.width: config.InputBorderWidth
            }
        },
        State {
            name: "hovered"
            when: passwordField.hovered
            PropertyChanges {
                target: passFieldBg
                color: Qt.darker(config.InputColor, 1.2)
            }
        }
    ]

    background: Rectangle {
        id: passFieldBg
        border {
            color: config.InputBorderColor
            width: 0
        }
        color: config.InputColor
        radius: config.Radius
    }

    transitions: Transition {
        PropertyAnimation {
            properties: "color, border.width"
            duration: 150
        }
    }

    // Icono base (invisible, solo fuente para el overlay)
    Image {
        id: toggleIconSource
        source: passwordField.showPassword
                ? Qt.resolvedUrl("../icons/eye-off.svg")
                : Qt.resolvedUrl("../icons/eye.svg")
        width: 20
        height: 20
        sourceSize.width: 20
        sourceSize.height: 20
        fillMode: Image.PreserveAspectFit
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        visible: false
    }

    // Overlay that tints the icon with the text color
    ColorOverlay {
        anchors.fill: toggleIconSource
        source: toggleIconSource
        color: config.InputTextColor

        MouseArea {
            id: toggleIcon
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            hoverEnabled: true
            onClicked: passwordField.showPassword = !passwordField.showPassword
        }
    }
}
