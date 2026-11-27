import QtQuick 2.6
import Sailfish.Silica 1.0

// One row in the standings table.
// Properties:
//   standing - normalized standing object from Nif.normalizeStanding()
// Example: StandingRow { standing: modelData }
ListItem {
    id: row

    property var standing

    contentHeight: Theme.itemSizeSmall

    Row {
        x: Theme.horizontalPageMargin
        width: parent.width - 2 * Theme.horizontalPageMargin
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.paddingSmall

        Label {
            width: Theme.fontSizeLarge * 1.2
            text: standing.position
            color: row.highlighted ? Theme.highlightColor : Theme.primaryColor
        }
        Label {
            width: parent.width * 0.34
            text: standing.team
            truncationMode: TruncationMode.Fade
            color: row.highlighted ? Theme.highlightColor : Theme.primaryColor
        }
        Label {
            width: parent.width * 0.09
            horizontalAlignment: Text.AlignRight
            text: standing.matches
            color: row.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
        }
        Label {
            width: parent.width * 0.09
            horizontalAlignment: Text.AlignRight
            text: standing.wins
            color: row.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
        }
        Label {
            width: parent.width * 0.09
            horizontalAlignment: Text.AlignRight
            text: standing.draws
            color: row.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
        }
        Label {
            width: parent.width * 0.09
            horizontalAlignment: Text.AlignRight
            text: standing.losses
            color: row.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
        }
        Label {
            width: parent.width * 0.16
            horizontalAlignment: Text.AlignRight
            text: standing.goalsFor + "-" + standing.goalsAgainst
            color: row.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
        }
        Label {
            width: parent.width * 0.10
            horizontalAlignment: Text.AlignRight
            font.bold: true
            text: standing.points
            color: row.highlighted ? Theme.highlightColor : Theme.primaryColor
        }
    }
}
