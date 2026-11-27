import QtQuick 2.6
import Sailfish.Silica 1.0
import "../js/nif.js" as Nif

CoverBackground {
    id: cover

    property variant store

    Column {
        anchors {
            top: parent.top
            topMargin: Theme.paddingLarge
            horizontalCenter: parent.horizontalCenter
        }
        width: parent.width - 2 * Theme.horizontalPageMargin
        spacing: Theme.paddingMedium

        Label {
            text: "Elitehockeyligaen"
            width: parent.width
            font.pixelSize: Theme.fontSizeMedium
            color: Theme.highlightColor
            truncationMode: TruncationMode.Fade
        }

        Repeater {
            model: cover.store ? cover.store.standings.slice(0, 3) : []

            delegate: Label {
                width: parent.width
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.primaryColor
                text: (index + 1) + ". " + modelData.team + "  " + modelData.points + " p"
                truncationMode: TruncationMode.Fade
            }
        }

        Label {
            width: parent.width
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.secondaryColor
            visible: cover.store && cover.store.lastUpdated !== ""
            text: "Oppdatert " + (cover.store ? cover.store.lastUpdated : "")
            truncationMode: TruncationMode.Fade
        }
    }
}
