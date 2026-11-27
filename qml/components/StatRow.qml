import QtQuick 2.6
import Sailfish.Silica 1.0

// One row in a statistics list (scorers, assists, goalies, team stats).
// Properties:
//   rank      - position number (int)
//   name      - player/team name
//   team      - team short name
//   value     - primary stat value (string)
//   secondary - secondary info shown right-aligned below/next to value
// Example: StatRow { rank: index+1; name: modelData.name; team: modelData.team; value: modelData.points }
ListItem {
    id: row

    property int rank
    property string name
    property string team
    property string value
    property string secondary

    contentHeight: Theme.itemSizeSmall

    Row {
        x: Theme.horizontalPageMargin
        width: parent.width - 2 * Theme.horizontalPageMargin
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.paddingSmall

        Label {
            width: Theme.fontSizeLarge * 1.4
            text: rank
            color: row.highlighted ? Theme.highlightColor : Theme.secondaryColor
        }
        Column {
            width: parent.width - Theme.fontSizeLarge * 1.4 - Theme.fontSizeLarge * 2 - 2 * Theme.paddingSmall
            anchors.verticalCenter: parent.verticalCenter
            Label {
                width: parent.width
                text: name
                truncationMode: TruncationMode.Fade
                color: row.highlighted ? Theme.highlightColor : Theme.primaryColor
            }
            Label {
                width: parent.width
                font.pixelSize: Theme.fontSizeExtraSmall
                text: team + (secondary !== "" ? "  ·  " + secondary : "")
                truncationMode: TruncationMode.Fade
                color: row.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
            }
        }
        Label {
            width: Theme.fontSizeLarge * 2
            horizontalAlignment: Text.AlignRight
            font.bold: true
            text: value
            color: row.highlighted ? Theme.highlightColor : Theme.primaryColor
        }
    }
}
