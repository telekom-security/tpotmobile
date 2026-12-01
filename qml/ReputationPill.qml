import QtQuick
import "Theme.js" as Theme

Rectangle {
    id: pill
    objectName: "reputationPill"
    required property string label
    visible: label !== ""
    implicitWidth: Math.ceil(caption.implicitWidth) + 18
    implicitHeight: 23
    radius: height / 2
    color: Theme.background
    border.color: Theme.wax
    Text {
        id: caption
        x: 9; anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, parent.width - x - 9)
        text: pill.label; color: Theme.text
        font.pixelSize: 14
        textFormat: Text.PlainText; elide: Text.ElideRight
    }
}
