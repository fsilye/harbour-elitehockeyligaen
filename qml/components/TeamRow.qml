import QtQuick 2.6
import Sailfish.Silica 1.0

// One team in the teams list.
// Properties:
//   teamName  - display name of the team
//   subtitle  - extra info (club name / arena)
// Example: TeamRow { teamName: modelData.team; subtitle: "Storhamar" }
ListItem {
    id: row

    property string teamName
    property string subtitle

    contentHeight: Theme.itemSizeMedium

    Column {
        x: Theme.horizontalPageMargin
        width: parent.width - 2 * Theme.horizontalPageMargin
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.paddingSmall
        Label {
            width: parent.width
            text: teamName
            truncationMode: TruncationMode.Fade
            color: row.highlighted ? Theme.highlightColor : Theme.primaryColor
        }
        Label {
            width: parent.width
            visible: subtitle !== ""
            font.pixelSize: Theme.fontSizeExtraSmall
            text: subtitle
            truncationMode: TruncationMode.Fade
            color: row.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
        }
    }
}
