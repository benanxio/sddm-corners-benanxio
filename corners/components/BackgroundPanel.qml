import QtQml.Models 2.15
import QtQuick 2.15
import QtQuick.Controls 2.15
import "../i18n/Strings.js" as Strings

Item {
    id: bgPanelRoot

    property var bgModel: null
    property int currentIndex: 0
    property var tr: Strings.get(config.Language, Qt.locale().name)

    signal backgroundSelected(int index)

    implicitHeight: backgroundButton.height
    implicitWidth: backgroundButton.width

    DelegateModel {
        id: backgroundWrapper

        model: bgModel

        delegate: ItemDelegate {
            id: backgroundEntry

            height: inputHeight
            width: parent.width
            highlighted: currentIndex === index

            states: [
                State {
                    name: "hovered"
                    when: backgroundEntry.hovered

                    PropertyChanges {
                        target: backgroundEntryBg
                        color: highlighted ? Qt.darker(config.PopupActiveColor, 1.2) : Qt.darker(config.PopupColor, 1.2)
                    }
                }
            ]

            MouseArea {
                anchors { fill: parent }

                onClicked: {
                    backgroundSelected(index);
                    backgroundPopup.close();
                }
            }

            contentItem: Text {
                font {
                    family: config.FontFamily
                    pointSize: config.FontSize
                    bold: true
                }

                renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                color: highlighted ? config.PopupActiveTextColor : config.PopupActiveColor
                text: bgPanelRoot.tr.backgrounds[name] || name
            }

            background: Rectangle {
                id: backgroundEntryBg

                color: highlighted ? config.PopupActiveColor : config.PopupColor
                radius: config.Radius
            }

            transitions: Transition {
                PropertyAnimation {
                    property: "color"
                    duration: 150
                }
            }
        }
    }

    Button {
        id: backgroundButton

        icon {
            source: Qt.resolvedUrl("../icons/wallpaper.svg")
            height: height * 0.6
            width: width * 0.6
            color: config.BackgroundIconColor
        }

        height: inputHeight
        width: inputHeight
        hoverEnabled: true

        onClicked: {
            backgroundPopup.visible ? backgroundPopup.close() : backgroundPopup.open();
            backgroundButton.state = "pressed";
        }

        states: [
            State {
                name: "pressed"
                when: backgroundButton.down

                PropertyChanges {
                    target: backgroundButtonBg
                    color: Qt.darker(config.BackgroundButtonColor, 1.2)
                }
            },
            State {
                name: "hovered"
                when: backgroundButton.hovered

                PropertyChanges {
                    target: backgroundButtonBg
                    color: Qt.darker(config.BackgroundButtonColor, 1.2)
                }
            },
            State {
                name: "selection"
                when: backgroundPopup.visible

                PropertyChanges {
                    target: backgroundButtonBg
                    color: Qt.darker(config.BackgroundButtonColor, 1.2)
                }
            }
        ]

        background: Rectangle {
            id: backgroundButtonBg

            color: config.BackgroundButtonColor
            radius: config.Radius
        }

        transitions: Transition {
            PropertyAnimation {
                properties: "color"
                duration: 150
            }
        }
    }

    Popup {
        id: backgroundPopup

        width: inputWidth + padding * 2
        x: backgroundButton.width + backgroundList.spacing
        y: -(contentHeight + padding * 2) + backgroundButton.height
        padding: 15

        background: Rectangle {
            radius: config.Radius * 1.8
            color: config.PopupColor
        }

        contentItem: ListView {
            id: backgroundList

            implicitHeight: contentHeight
            spacing: 8
            model: backgroundWrapper
            currentIndex: bgPanelRoot.currentIndex
            clip: true
        }

        enter: Transition {
            ParallelAnimation {
                NumberAnimation {
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: 400
                    easing.type: Easing.OutExpo
                }

                NumberAnimation {
                    property: "x"
                    from: backgroundPopup.x - (inputWidth * 0.1)
                    to: backgroundPopup.x
                    duration: 500
                    easing.type: Easing.OutExpo
                }
            }
        }

        exit: Transition {
            NumberAnimation {
                property: "opacity"
                from: 1
                to: 0
                duration: 300
                easing.type: Easing.OutExpo
            }
        }
    }
}
