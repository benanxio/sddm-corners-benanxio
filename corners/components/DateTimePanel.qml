import QtQuick 2.15
import QtQuick.Controls 2.15
import "../i18n/Strings.js" as Strings

Column {
    spacing: config.DateTimeSpacing
    property var locale: Qt.locale(Strings.get(config.Language, Qt.locale().name).locale)

    Component.onCompleted: {
        timeLabel.updateTime();
        dateLabel.updateDate();
    }

    Text {
        id: dateLabel

        function updateDate() {
            text = new Date().toLocaleDateString(locale, config.DateFormat);
        }

        font {
            family: config.FontFamily
            pointSize: config.DateSize
            bold: config.DateIsBold === "true"
        }

        anchors { right: parent.right }

        opacity: config.DateOpacity
        renderType: Text.NativeRendering
        color: config.DateColor
    }

    Text {
        id: timeLabel

        function updateTime() {
            text = new Date().toLocaleTimeString(locale, config.TimeFormat);
        }

        font {
            family: config.FontFamily
            pointSize: config.TimeSize
            bold: config.TimeIsBold === "true"
        }

        anchors { right: parent.right }

        opacity: config.TimeOpacity
        renderType: Text.NativeRendering
        color: config.TimeColor
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        
        onTriggered: {
            timeLabel.updateTime();
            dateLabel.updateDate();
        }
    }
}
