import Qt5Compat.GraphicalEffects
import QtQuick 2.15
import QtQuick.Controls 2.15
import "../i18n/Strings.js" as Strings

TextField {
    id: usernameField

    property var tr: Strings.get(config.Language, Qt.locale().name)

    height: inputHeight
    width: inputWidth
    selectByMouse: true

    font {
        family: config.FontFamily
        pointSize: config.FontSize
        bold: true
    }

    text: userModel.lastUser
    placeholderText: config.UserPlaceholderText || tr.user
    placeholderTextColor: "#a6adc8"
    horizontalAlignment: Text.AlignHCenter

    color: config.InputTextColor
    selectionColor: config.InputTextColor
    renderType: Text.NativeRendering
 
    states: [
        State {
            name: "focused"
            when: usernameField.activeFocus

            PropertyChanges {
                target: userFieldBackground
                color: Qt.darker(config.InputColor, 1.2)
                border.width: config.InputBorderWidth
            }
        },
        State {
            name: "hovered"
            when: usernameField.hovered

            PropertyChanges {
                target: userFieldBackground
                color: Qt.darker(config.InputColor, 1.2)
            }
        }
    ]

    background: Rectangle {
        id: userFieldBackground

        color: config.InputColor
        border.color: config.InputBorderColor
        border.width: 0
        radius: config.Radius
    }

    transitions: Transition {
        PropertyAnimation {
            properties: "color, border.width"
            duration: 150
        }
    }
}
