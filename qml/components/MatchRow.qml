import QtQuick 2.6
import Sailfish.Silica 1.0
import "../js/nif.js" as Nif

// One match in a results/fixtures list.
// Properties:
//   match - normalized match object from Nif.normalizeMatch()
// Example: MatchRow { match: modelData }
ListItem {
    id: row

    property var match

    contentHeight: Theme.itemSizeMedium

    Column {
        x: Theme.horizontalPageMargin
        width: parent.width - 2 * Theme.horizontalPageMargin
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.paddingSmall

        Row {
            width: parent.width
            Label {
                width: parent.width * 0.42
                text: match.home
                truncationMode: TruncationMode.Fade
                color: row.highlighted ? Theme.highlightColor : Theme.primaryColor
            }
            Label {
                width: parent.width * 0.16
                horizontalAlignment: Text.AlignHCenter
                font.bold: match.status !== "scheduled"
                text: match.status === "scheduled" ? Nif.formatTime(match.startTime)
                                                    : (match.result || "")
                color: match.status === "live" ? Theme.errorColor
                            : (row.highlighted ? Theme.highlightColor : Theme.primaryColor)
            }
            Label {
                width: parent.width * 0.42
                text: match.away
                truncationMode: TruncationMode.Fade
                color: row.highlighted ? Theme.highlightColor : Theme.primaryColor
            }
        }
        Label {
            width: parent.width
            font.pixelSize: Theme.fontSizeExtraSmall
            color: row.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
            truncationMode: TruncationMode.Fade
            text: (match.status === "live" ? "LIVE  " : "") +
                  Nif.formatDate(Nif.parseDate(match.date)) + "  " + match.roundName +
                  (match.venue ? "  ·  " + match.venue : "") +
                  (match.status === "finished" && match.spectators > 0 ? "  ·  " + match.spectators + " tilskuere" : "")
        }
    }
}
