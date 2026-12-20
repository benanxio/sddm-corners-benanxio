import QtQuick 2.15
import QtCore

Text {
    text: "<font color='#b4befe'>●</font> " + (sddm.hostName || SystemInformation.machineHostName) + "  //  " + SystemInformation.prettyProductName.replace(/ \(.*\)/, "")
          + "  //  kernel " + SystemInformation.kernelVersion.split("-")[0]
    textFormat: Text.StyledText
    color: config.DateColor
    opacity: 0.7
    style: Text.Outline
    styleColor: config.WelcomeOutlineColor
    font.family: config.FontFamily
    font.pointSize: config.FontSize
    renderType: Text.NativeRendering
}
