import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"
import "../js/nif.js" as Nif

Page {
    id: page

    property variant store

    SilicaListView {
        id: listView

        anchors.fill: parent
        header: Column {
            width: listView.width
            PageHeader {
                title: "Tabell"
                description: page.store.tournamentName + " " + page.store.seasonName
            }
            Row {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                bottomPadding: Theme.paddingSmall
                spacing: Theme.paddingSmall
                Label { width: Theme.fontSizeLarge * 1.2; text: "#"; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor }
                Label { width: parent.width * 0.34; text: "Lag"; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor }
                Label { width: parent.width * 0.09; horizontalAlignment: Text.AlignRight; text: "K"; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor }
                Label { width: parent.width * 0.09; horizontalAlignment: Text.AlignRight; text: "V"; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor }
                Label { width: parent.width * 0.09; horizontalAlignment: Text.AlignRight; text: "U"; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor }
                Label { width: parent.width * 0.09; horizontalAlignment: Text.AlignRight; text: "T"; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor }
                Label { width: parent.width * 0.16; horizontalAlignment: Text.AlignRight; text: "Mål"; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor }
                Label { width: parent.width * 0.10; horizontalAlignment: Text.AlignRight; text: "P"; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor }
            }
            SectionHeader { text: "Elitehockeyligaen " + page.store.seasonName }
        }

        PullDownMenu {
            MenuItem {
                text: "Oppdater nå"
                onClicked: page.store.refreshAll()
            }
        }

        model: page.store.standings

        delegate: StandingRow {
            standing: modelData
            onClicked: {
                var team = Nif.findTeam(page.store.teams, modelData.team)
                if (team) {
                    pageStack.push(Qt.resolvedUrl("TeamPage.qml"), { store: page.store, team: team })
                }
            }
        }

        ViewPlaceholder {
            enabled: !page.store.busy && page.store.standings.length === 0
            text: page.store.lastError !== "" ? page.store.lastError : "Ingen tabell ennå"
            hintText: "Trekk ned for å oppdatere"
        }

        VerticalScrollDecorator { }
    }
}
