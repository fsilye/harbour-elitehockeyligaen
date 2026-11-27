import QtQuick 2.6
import Sailfish.Silica 1.0

// Non-interactive label/value row for read-only detail sections.
// Properties:
//   label - left aligned text
//   value - right aligned text
// Example: DetailRowLike { label: "1. periode"; value: "1 - 3" }
Item {
    id: row

    property string label
    property string value

    height: Theme.itemSizeExtraSmall
    width: parent ? parent.width : 0

    Label {
        x: Theme.horizontalPageMargin
        width: parent.width * 0.62 - Theme.horizontalPageMargin
        anchors.verticalCenter: parent.verticalCenter
        text: row.label
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.primaryColor
        truncationMode: TruncationMode.Fade
    }
    Label {
        anchors {
            right: parent.right
            rightMargin: Theme.horizontalPageMargin
            verticalCenter: parent.verticalCenter
        }
        width: parent.width * 0.38 - Theme.horizontalPageMargin
        horizontalAlignment: Text.AlignRight
        text: row.value
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.secondaryColor
        truncationMode: TruncationMode.Fade
    }
}
