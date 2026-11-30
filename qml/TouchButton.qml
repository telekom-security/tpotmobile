import QtQuick
import "Theme.js" as Theme

Rectangle {
    id: control
    objectName: "touchControl"
    property string text: ""
    property bool highlighted: false
    property color accent: Theme.magenta
    signal clicked()
    implicitWidth: Math.max(120, Math.ceil(label.implicitWidth) + 24)
    implicitHeight: 60
    radius: height / 2
    color: handler.pressed || highlighted ? Theme.comb : Theme.background
    border.color: handler.pressed || highlighted || activeFocus ? accent : Theme.petrol
    opacity: enabled ? 1 : 0.4
    Text {
        id: label
        anchors.centerIn: parent
        text: control.text
        color: highlighted ? Theme.text : Theme.muted
        font.pixelSize: 18
        font.weight: Font.DemiBold
        textFormat: Text.PlainText
    }
    TapHandler {
        id: handler
        onTapped: control.clicked()
    }
}
