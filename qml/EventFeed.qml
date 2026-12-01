import QtQuick
import "Theme.js" as Theme

GridView {
    id: feed
    objectName: "eventFeed"
    property bool compact: false
    property bool expanded: false
    signal selected(string identity)
    readonly property int columns: expanded && !compact ? 2 : 1
    cellWidth: width / columns
    cellHeight: expanded ? compact ? 96 : 158 : 99
    clip: true
    model: backend.events
    // Holding an alarm and browsing the stream are independent gestures.
    property bool browsing: false
    onMovementStarted: browsing = true
    onMovementEnded: browsing = !atYBeginning
    function showHead() {
        if (!browsing && !moving) {
            forceLayout()
            positionViewAtBeginning()
        }
    }
    Connections {
        target: feed.model
        function onRowsInserted() { Qt.callLater(feed.showHead) }
        function onRowsMoved() { Qt.callLater(feed.showHead) }
    }
    Connections {
        target: backend
        function onLiveResumed() {
            feed.cancelFlick()
            feed.browsing = false
            Qt.callLater(feed.showHead)
        }
    }
    delegate: Rectangle {
        id: row
        objectName: "eventCard"
        required property int index
        required property string identity
        required property string timestamp
        required property string honeypot
        required property string country
        required property string countryCode
        required property string sourceIp
        required property string protocol
        required property string family
        required property string port
        required property string reputation
        required property string command
        width: feed.cellWidth - (feed.columns === 2 ? 10 : 0)
        height: feed.cellHeight - 8
        radius: 8
        readonly property bool chosen: backend.state.following ? index === 0 : backend.selected.identity === identity
        color: chosen ? Theme.comb : Theme.panel
        border.color: chosen ? Theme.magenta : Theme.line
        border.width: chosen ? 2 : 1
        Image {
            id: flag
            x: 12; anchors.verticalCenter: parent.verticalCenter
            width: feed.expanded ? 60 : 54; height: width * 2 / 3
            source: row.countryCode ? "../flags/" + row.countryCode + ".png" : ""
            sourceSize: Qt.size(120, 80)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            visible: status === Image.Ready
        }
        Item {
            x: flag.visible ? flag.x + flag.width + 12 : 14
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - x - 12
            height: feed.expanded && !feed.compact ? 110 : 74
            Text {
                width: parent.width - clock.width - 10
                text: row.honeypot; color: Theme.text
                font.pixelSize: feed.expanded ? 20 : 19; font.weight: Font.DemiBold
                elide: Text.ElideRight; textFormat: Text.PlainText
            }
            Text {
                id: clock
                objectName: "eventTimestamp"
                anchors.right: parent.right
                text: Theme.time(row.timestamp)
                color: Theme.muted; font.family: uiMonoFamily
                font.pixelSize: feed.expanded && feed.compact ? 16 : 18
            }
            Text {
                y: 25
                width: parent.width
                text: row.country + " · " + row.sourceIp
                color: Theme.muted; font.pixelSize: feed.expanded ? 16 : 14
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }
            Item {
                id: chips
                y: feed.expanded ? 49 : 47
                width: parent.width; height: service.height
                ServicePill {
                    id: service
                    width: Math.min(implicitWidth, chips.width)
                    label: Theme.service(row); accent: Theme.familyColor(row.family)
                }
                ReputationPill {
                    id: reputation
                    x: service.width + 6
                    width: Math.min(implicitWidth, Math.max(0, chips.width - x))
                    visible: label !== "" && width >= 48
                    label: row.reputation
                }
            }
            Text {
                // The 4.3-inch list keeps three complete cards by sharing the chip row.
                readonly property bool besideChips: feed.expanded && feed.compact
                x: besideChips ? (reputation.visible ? reputation.x + reputation.width : service.width) + 12 : 0
                y: besideChips ? chips.y + (chips.height - height) / 2 : 82
                width: Math.max(0, parent.width - x)
                visible: feed.expanded
                text: row.command || "No command recorded"
                maximumLineCount: 1
                color: Theme.text; font.family: uiMonoFamily; font.pixelSize: besideChips ? 14 : 16
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }
        }
        TapHandler { onTapped: feed.selected(row.identity) }
    }
    Text {
        anchors.centerIn: parent
        visible: feed.count === 0
        text: "No recent events\nCheck connection and service status under System."
        color: Theme.muted
        font.pixelSize: 16
        horizontalAlignment: Text.AlignHCenter
    }
}
