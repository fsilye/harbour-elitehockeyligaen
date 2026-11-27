import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: mainPage

    property variant store

    SilicaListView {
        id: listView

        anchors.fill: parent
        header: PageHeader {
            title: "Elitehockeyligaen"
            description: mainPage.store.tournamentName + " " +
                         (mainPage.store.seasonName || "") +
                         (mainPage.store.busy ? "  (oppdaterer...)" : "")
        }

        PullDownMenu {
            MenuItem {
                text: "Oppdater nå"
                onClicked: mainPage.store.refreshAll()
            }
            MenuItem {
                text: "Innstillinger"
                onClicked: pageStack.push(Qt.resolvedUrl("SettingsPage.qml"), { store: mainPage.store })
            }
        }

        model: ListModel {
            ListElement { title: "Tabell"; hint: "Stilling i Elitehockeyligaen"; page: "StandingsPage.qml" }
            ListElement { title: "Kamper"; hint: "Resultater og terminliste"; page: "ResultsPage.qml" }
            ListElement { title: "Statistikk"; hint: "Poeng, mål, assists, målvakter"; page: "StatsPage.qml" }
            ListElement { title: "Lag"; hint: "Lag og spillere"; page: "TeamsPage.qml" }
        }

        delegate: ListItem {
            id: menuItem

            contentHeight: Theme.itemSizeMedium

            Label {
                x: Theme.horizontalPageMargin
                anchors.verticalCenter: parent.verticalCenter
                text: model.title
                color: menuItem.highlighted ? Theme.highlightColor : Theme.primaryColor
            }
            Label {
                anchors {
                    right: parent.right
                    rightMargin: Theme.horizontalPageMargin
                    verticalCenter: parent.verticalCenter
                }
                text: model.hint
                font.pixelSize: Theme.fontSizeSmall
                color: menuItem.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
                truncationMode: TruncationMode.Fade
            }
            onClicked: pageStack.push(Qt.resolvedUrl(model.page), { store: mainPage.store })
        }

        ViewPlaceholder {
            enabled: !mainPage.store.busy && mainPage.store.matches.length === 0
            text: mainPage.store.lastError !== "" ? mainPage.store.lastError
                                                  : "Ingen data ennå"
            hintText: "Trekk ned for å oppdatere. API-nøkkel kan settes i Innstillinger."
        }

        VerticalScrollDecorator { }
    }

    Label {
        anchors {
            bottom: parent.bottom
            bottomMargin: Theme.paddingMedium
            horizontalCenter: parent.horizontalCenter
        }
        visible: mainPage.store.lastUpdated !== "" && !mainPage.store.busy
        font.pixelSize: Theme.fontSizeExtraSmall
        color: Theme.secondaryColor
        text: "Sist oppdatert " + mainPage.store.lastUpdated +
              (mainPage.store.liveUpdates ? "  ·  live-oppdatering på" : "")
    }
}
