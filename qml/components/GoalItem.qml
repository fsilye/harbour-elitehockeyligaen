import QtQuick 2.6
import Sailfish.Silica 1.0

// One goal entry on the match page.
// Properties:
//   goal - normalized goal from Nif.normalizeGoal()
// Example: GoalItem { goal: modelData }
Item {
    id: item

    property var goal

    height: content.height + Theme.paddingSmall
    width: parent ? parent.width : 0

    Column {
        id: content

        x: Theme.horizontalPageMargin
        width: parent.width - 2 * Theme.horizontalPageMargin
        spacing: 2

        Label {
            width: parent.width
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.primaryColor
            truncationMode: TruncationMode.Fade
            text: (item.goal.period ? item.goal.period + " " : "") +
                  item.goal.time + "  " +
                  (item.goal.home ? "H: " : "B: ") +
                  item.goal.scorer + (item.goal.shirtNo ? " #" + item.goal.shirtNo : "")
        }
        Label {
            width: parent.width
            font.pixelSize: Theme.fontSizeExtraSmall
            color: Theme.secondaryColor
            truncationMode: TruncationMode.Fade
            text: (item.goal.assists.length > 0 ? "Assist: " + item.goal.assists.join(", ") : "Ingen assist") +
                  (item.goal.goalType ? "  ·  " + item.goal.goalType : "") +
                  (item.goal.emptyNet ? "  ·  tomt mål" : "") +
                  (item.goal.penaltyShot ? "  ·  straffeslag" : "") +
                  (item.goal.gwg ? "  ·  GWG" : "")
        }
    }
}
