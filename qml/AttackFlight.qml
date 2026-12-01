import QtQuick
import QtQuick.Shapes
import "Theme.js" as Theme

Item {
    id: flight
    objectName: "attackFlight"
    property point origin: Qt.point(0, 0)
    property point destination: Qt.point(0, 0)
    property point control: Qt.point(0, 0)
    property bool destinationKnown: false
    property bool active: false
    property real progress: 0
    property string family: "other"
    readonly property color accent: Theme.familyColor(family)
    readonly property real lineWidth: family === "other" ? 1.25 : 2
    readonly property real travel: Math.min(1, progress / .75)
    // For a quadratic subcurve [a,b], its control points are P(a,a), P(a,b), P(b,b).
    function curvePoint(a, b) {
        const head = (1 - a) * (1 - b), bend = a + b - 2 * a * b, tail = a * b
        return Qt.point(head * origin.x + bend * control.x + tail * destination.x,
                        head * origin.y + bend * control.y + tail * destination.y)
    }
    readonly property point beamPosition: curvePoint(travel, travel)
    visible: active
    function start(source, target, known, serviceFamily) {
        motion.stop()
        origin = source
        destination = target
        destinationKnown = known
        control = Qt.point((source.x + target.x) / 2,
                           Math.min(source.y, target.y) - Math.min(130, Math.abs(source.x - target.x) * .3 + 30))
        family = serviceFamily
        progress = 0
        active = true
        motion.start()
    }
    function stop() { motion.stop(); active = false; progress = 0 }
    Item {
        anchors.fill: parent; visible: flight.destinationKnown
        opacity: Math.min(1, flight.progress * 8) * (1 - flight.progress) * .85
        Repeater {
            id: segments
            model: 8
            Shape {
                id: segment
                required property int index
                anchors.fill: parent
                readonly property real a: index / segments.model
                readonly property real b: (index + 1) / segments.model
                readonly property point start: flight.curvePoint(a, a)
                readonly property point bend: flight.curvePoint(a, b)
                readonly property point end: flight.curvePoint(b, b)
                opacity: .15 + .85 * b
                ShapePath {
                    strokeColor: flight.accent; strokeWidth: flight.lineWidth
                    fillColor: "transparent"; capStyle: ShapePath.FlatCap
                    startX: segment.start.x; startY: segment.start.y
                    PathQuad {
                        x: segment.end.x; y: segment.end.y
                        controlX: segment.bend.x; controlY: segment.bend.y
                    }
                }
            }
        }
    }
    Rectangle {
        objectName: "attackBeam"
        x: flight.beamPosition.x - width / 2; y: flight.beamPosition.y - height / 2
        width: 8; height: 8; radius: 4
        color: flight.accent
        visible: flight.destinationKnown && flight.progress < .78
        Canvas {
            id: halo
            objectName: "flightHalo"
            anchors.centerIn: parent; z: -1
            width: parent.width + 24; height: width
            visible: flight.family !== "other"
            readonly property color tint: flight.accent
            onTintChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d"), r = width / 2
                const glow = ctx.createRadialGradient(r, r, 2, r, r, r)
                glow.addColorStop(0, Qt.alpha(tint, .85))
                glow.addColorStop(1, Qt.alpha(tint, 0))
                ctx.clearRect(0, 0, width, height)
                ctx.fillStyle = glow; ctx.fillRect(0, 0, width, height)
            }
        }
    }
    Rectangle {
        x: flight.origin.x - width / 2; y: flight.origin.y - height / 2
        width: 12 + flight.progress * 56; height: width; radius: width / 2
        color: "transparent"; border.color: flight.accent; border.width: 2
        opacity: 1 - flight.progress
    }
    Rectangle {
        readonly property real arrival: Math.max(0, (flight.progress - .65) / .35)
        x: flight.destination.x - width / 2; y: flight.destination.y - height / 2
        width: 12 + arrival * 56; height: width; radius: width / 2
        visible: flight.destinationKnown && flight.progress >= .65
        color: "transparent"; border.color: flight.accent; border.width: 2
        opacity: 1 - arrival
    }
    NumberAnimation {
        id: motion
        target: flight; property: "progress"
        from: 0; to: 1; duration: 1350
        onFinished: flight.active = false
    }
    Component.onDestruction: motion.stop()
}
