import QtQuick 2.6
import Sailfish.Silica 1.0

// Simple label/value row used on detail pages.
// Properties:
//   label - left aligned label
//   value - right aligned value
// Example: DetailRow { label: "Arena"; value: "Eidsiva Arena" }
ListItem {
    id: row

    property string label
    property string value

    contentHeight: Theme.itemSizeExtraSmall

    Label {
        x: Theme.horizontalPageMargin
        width: parent.width * 0.45 - Theme.horizontalPageMargin
        anchors.verticalCenter: parent.verticalCenter
        text: label
        font.pixelSize: Theme.fontSizeSmall
        color: row.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
        truncationMode: TruncationMode.Fade
    }
    Label {
        anchors {
            right: parent.right
            rightMargin: Theme.horizontalPageMargin
            verticalCenter: parent.verticalCenter
        }
        width: parent.width * 0.55 - Theme.horizontalPageMargin
        horizontalAlignment: Text.AlignRight
        text: value
        font.pixelSize: Theme.fontSizeSmall
        color: row.highlighted ? Theme.highlightColor : Theme.primaryColor
        truncationMode: TruncationMode.Fade
    }
}
