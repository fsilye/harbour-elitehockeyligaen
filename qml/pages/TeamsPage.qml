import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"

Page {
    id: page

    property variant store

    SilicaListView {
        id: listView

        anchors.fill: parent
        header: PageHeader {
            title: "Lag"
            description: page.store.tournamentName + " " + page.store.seasonName
        }

        PullDownMenu {
            MenuItem {
                text: "Oppdater nå"
                onClicked: page.store.refreshAll()
            }
        }

        model: page.store.teams

        delegate: TeamRow {
            teamName: modelData.team
            subtitle: modelData.describingName || ""
            onClicked: pageStack.push(Qt.resolvedUrl("TeamPage.qml"), { store: page.store, team: modelData })
        }

        ViewPlaceholder {
            enabled: !page.store.busy && page.store.teams.length === 0
            text: page.store.lastError !== "" ? page.store.lastError : "Ingen lag ennå"
            hintText: "Trekk ned for å oppdatere"
        }

        VerticalScrollDecorator { }
    }
}
