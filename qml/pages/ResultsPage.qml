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
        header: PageHeader {
            title: "Kamper"
            description: page.store.tournamentName + (page.store.busy ? "  (oppdaterer...)" : "")
        }

        PullDownMenu {
            MenuItem {
                text: "Oppdater nå"
                onClicked: page.store.refreshMatches()
            }
        }

        model: page.store.matches
        section.property: "section"
        section.delegate: SectionHeader {
            text: section
            height: Theme.itemSizeExtraSmall
        }

        delegate: MatchRow {
            match: modelData
            onClicked: pageStack.push(Qt.resolvedUrl("MatchPage.qml"), {
                                          store: page.store,
                                          matchId: modelData.matchId,
                                          summary: modelData
                                      })
        }

        ViewPlaceholder {
            enabled: !page.store.busy && page.store.matches.length === 0
            text: page.store.lastError !== "" ? page.store.lastError : "Ingen kamper ennå"
            hintText: "Trekk ned for å oppdatere"
        }

        VerticalScrollDecorator { }
    }
}
