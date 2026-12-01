import QtQuick
import "Theme.js" as Theme

Item {
    id: icon
    objectName: "statusIcon"
    property string kind: "wifi"
    property var value: null
    property bool charging: false
    property color accent: Theme.magenta
    property string followLabel: ""
    readonly property bool followToggle: kind === "pause" || kind === "resume"
    signal clicked()
    implicitWidth: followToggle ? 102 : 46
    implicitHeight: 46
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.background
        border.color: icon.activeFocus ? Theme.magenta : icon.kind === "resume" ? Theme.warn : Theme.petrol
    }
    Canvas {
        id: drawing
        objectName: "statusDrawing"
        width: 46; height: parent.height
        anchors.left: parent.left
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            ctx.clearRect(0, 0, width, height)
            ctx.translate(width / 2 - 16, height / 2 - 16)
            ctx.lineWidth = 2
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.strokeStyle = icon.accent
            ctx.fillStyle = icon.accent
            if (icon.kind === "fixture") {
                ctx.beginPath(); ctx.moveTo(16, 5); ctx.lineTo(27, 16)
                ctx.lineTo(16, 27); ctx.lineTo(5, 16); ctx.closePath(); ctx.stroke()
            } else if (icon.kind === "healthy") {
                ctx.beginPath(); ctx.arc(16, 16, 11, 0, Math.PI * 2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(10, 16); ctx.lineTo(14, 20); ctx.lineTo(22, 12); ctx.stroke()
            } else if (icon.kind === "resume") {
                ctx.beginPath(); ctx.moveTo(10, 6); ctx.lineTo(25, 16); ctx.lineTo(10, 26); ctx.closePath(); ctx.fill()
            } else if (icon.kind === "pause") {
                ctx.fillRect(9, 5, 5, 22); ctx.fillRect(18, 5, 5, 22)
            } else if (icon.kind === "warning") {
                ctx.beginPath(); ctx.arc(16, 16, 11, 0, Math.PI * 2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(16, 9); ctx.lineTo(16, 18); ctx.stroke()
                ctx.beginPath(); ctx.arc(16, 23, 1.4, 0, Math.PI * 2); ctx.fill()
            } else if (icon.kind === "wifi") {
                const known = typeof icon.value === "number"
                for (let i = 0; i < 3; ++i) {
                    ctx.strokeStyle = known && icon.value > [65, 35, 0][i] ? Theme.magenta : Theme.petrol
                    ctx.beginPath()
                    ctx.arc(16, 25, [20, 13.33, 6.67][i], -Math.PI * .75, -Math.PI * .25)
                    ctx.stroke()
                }
                ctx.fillStyle = known && icon.value > 0 ? Theme.magenta : Theme.petrol
                ctx.beginPath(); ctx.arc(16, 25, 1.6, 0, Math.PI * 2); ctx.fill()
                if (!known || icon.value === 0) {
                    ctx.strokeStyle = Theme.warn
                    ctx.beginPath(); ctx.moveTo(5, 5); ctx.lineTo(27, 27); ctx.stroke()
                }
            } else if (icon.kind === "power") {
                ctx.beginPath()
                ctx.moveTo(11, 4); ctx.lineTo(11, 10)
                ctx.moveTo(21, 4); ctx.lineTo(21, 10)
                ctx.moveTo(7, 10); ctx.lineTo(25, 10); ctx.lineTo(25, 15)
                ctx.quadraticCurveTo(25, 23, 16, 23)
                ctx.quadraticCurveTo(7, 23, 7, 15); ctx.closePath()
                ctx.moveTo(16, 23); ctx.lineTo(16, 29); ctx.stroke()
            } else if (icon.kind === "battery") {
                ctx.strokeStyle = typeof icon.value === "number" && icon.value < 10 ? Theme.error : Theme.text
                ctx.strokeRect(2, 6, 26, 20)
                ctx.fillStyle = Theme.text; ctx.fillRect(30, 11, 2, 10)
                ctx.fillStyle = typeof icon.value === "number" && icon.value < 10 ? Theme.error : Theme.magenta
                if (typeof icon.value === "number")
                    ctx.fillRect(5, 9, 20 * Math.max(0, Math.min(100, icon.value)) / 100, 14)
                if (icon.charging) {
                    ctx.strokeStyle = Theme.text
                    ctx.beginPath(); ctx.moveTo(15, 21); ctx.lineTo(15, 11)
                    ctx.moveTo(11, 15); ctx.lineTo(15, 11); ctx.lineTo(19, 15); ctx.stroke()
                } else if (typeof icon.value !== "number") {
                    ctx.fillStyle = Theme.text; ctx.font = "16px sans-serif"; ctx.textAlign = "center"; ctx.fillText("?", 15, 22)
                }
            }
        }
    }
    Text {
        visible: icon.followToggle
        anchors.left: drawing.right
        anchors.verticalCenter: parent.verticalCenter
        text: icon.followLabel
        color: icon.kind === "resume" ? Theme.warn : Theme.text
        font.pixelSize: 13
        font.weight: Font.DemiBold
    }
    onValueChanged: drawing.requestPaint()
    onChargingChanged: drawing.requestPaint()
    onKindChanged: drawing.requestPaint()
    onAccentChanged: drawing.requestPaint()
    Component.onCompleted: drawing.requestPaint()
    TapHandler { onTapped: icon.clicked() }
    Accessible.role: Accessible.Button
    Accessible.name: kind === "wifi" ? "Wi-Fi details" : kind === "battery" ? charging ? "Battery charging; details" : "Battery details" : kind === "power" ? "External power; UPS disabled; details" : kind === "fixture" ? "Synthetic fixture information" : kind === "pause" ? "Live; pause alarm and stream" : kind === "resume" ? followLabel + "; resume live alarms" : "Data status"
    Accessible.onPressAction: clicked()
}
