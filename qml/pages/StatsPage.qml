import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"
import "../js/nif.js" as Nif

Page {
    id: page

    property variant store
    property int tab: 0
    property var currentModel: []

    function updateModel() {
        if (tab === 0) {
            currentModel = Nif.sortPlayers(page.store.players, "points")
        } else if (tab === 1) {
            currentModel = Nif.sortPlayers(page.store.players, "goals")
        } else if (tab === 2) {
            currentModel = Nif.sortPlayers(page.store.players, "assists")
        } else if (tab === 3) {
            currentModel = page.store.goalies.slice().sort(function (a, b) { return b.svPct - a.svPct })
        } else {
            currentModel = page.store.teamStats.slice().sort(function (a, b) { return b.ppPct - a.ppPct })
        }
    }

    function tabTitle() {
        var titles = ["Poeng", "Mål", "Assists", "Målvakter", "Lagstatistikk"]
        return titles[tab]
    }

    SilicaListView {
        id: listView

        anchors.fill: parent
        header: Column {
            width: listView.width
            PageHeader {
                title: "Statistikk"
                description: page.store.tournamentName + " " + page.store.seasonName
            }
            Row {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                spacing: Theme.paddingSmall

                Repeater {
                    model: ["Poeng", "Mål", "Assists", "Målvakter", "Lag"]
                    delegate: Button {
                        width: (parent.width - 4 * Theme.paddingSmall) / 5
                        text: modelData
                        enabled: page.tab !== index
                        opacity: page.tab === index ? 0.5 : 1.0
                        onClicked: {
                            page.tab = index
                            page.updateModel()
                        }
                    }
                }
            }
            SectionHeader { text: page.tabTitle() }
        }

        PullDownMenu {
            MenuItem {
                text: "Oppdater nå"
                onClicked: page.store.refreshAll()
            }
        }

        model: page.currentModel

        delegate: StatRow {
            rank: index + 1
            name: page.tab === 3 ? modelData.name : (modelData.name || modelData.team)
            team: page.tab === 4 ? "" : (modelData.team || "")
            value: page.tab === 0 ? modelData.points
                 : page.tab === 1 ? modelData.goals
                 : page.tab === 2 ? modelData.assists
                 : page.tab === 3 ? modelData.svPct + "%"
                 : modelData.ppPct + "% PP"
            secondary: page.tab === 0 || page.tab === 1 || page.tab === 2
                       ? modelData.goals + " mål, " + modelData.assists + " assist, " + modelData.games + " kamper"
                       : page.tab === 3 ? "GAA " + modelData.gaa + "  ·  " + modelData.games + " kamper"
                       : modelData.games + " kamper  ·  " + modelData.ppg + " PP-mål"
        }

        ViewPlaceholder {
            enabled: !page.store.busy && page.currentModel.length === 0
            text: page.store.lastError !== "" ? page.store.lastError : "Ingen statistikk ennå"
            hintText: "Trekk ned for å oppdatere"
        }

        VerticalScrollDecorator { }
    }

    Connections {
        target: page.store
        onUpdated: page.updateModel()
    }

    Component.onCompleted: updateModel()
}
