import QtQuick
import "Theme.js" as Theme

Rectangle {
    id: pill
    objectName: "servicePill"
    required property string label
    required property color accent
    implicitWidth: Math.ceil(caption.implicitWidth) + 26
    implicitHeight: 23
    radius: height / 2
    color: Theme.background
    border.color: accent
    Rectangle {
        x: 8; anchors.verticalCenter: parent.verticalCenter
        width: 6; height: 6; radius: 3; color: pill.accent
    }
    Text {
        id: caption
        x: 18; anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, parent.width - x - 8)
        text: pill.label; color: Theme.text
        font.pixelSize: 14; font.weight: Font.DemiBold
        textFormat: Text.PlainText; elide: Text.ElideRight
    }
}
