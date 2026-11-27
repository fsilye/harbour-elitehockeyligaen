import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"
import "../js/nif.js" as Nif

Page {
    id: page

    property variant store
    property var team
    property var info: ({})
    property string error: ""

    function load() {
        page.store.fetchTeamDetail(page.team, function (err, d) {
            page.error = err || ""
            page.info = d
        })
    }

    function clubInfo() {
        var list = page.info.clubTeams || []
        for (var i = 0; i < list.length; i++) {
            if (String(list[i].orgId) === String(page.team.teamId)) {
                return list[i]
            }
        }
        return null
    }

    SilicaFlickable {
        id: flickable

        anchors.fill: parent
        contentHeight: column.height
        clip: true

        PullDownMenu {
            MenuItem {
                text: "Oppdater lag"
                onClicked: page.load()
            }
        }

        Column {
            id: column

            width: parent.width
            spacing: Theme.paddingMedium

            PageHeader {
                title: Nif.shortTeamName(page.team.team)
                description: page.team.describingName || ""
            }

            Column {
                width: parent.width
                spacing: 0
                visible: page.clubInfo() !== null

                SectionHeader { text: "Klubb" }
                DetailRowLike {
                    visible: page.clubInfo() && page.clubInfo().mainArenaVenueUnitName
                    label: "Hovedarena"
                    value: page.clubInfo() ? page.clubInfo().mainArenaVenueUnitName : ""
                }
                DetailRowLike {
                    visible: page.clubInfo() && page.clubInfo().homePage
                    label: "Hjemmeside"
                    value: page.clubInfo() ? page.clubInfo().homePage : ""
                }
                DetailRowLike {
                    visible: page.clubInfo() && page.clubInfo().email
                    label: "E-post"
                    value: page.clubInfo() ? page.clubInfo().email : ""
                }
                Row {
                    x: Theme.horizontalPageMargin
                    width: parent.width - 2 * Theme.horizontalPageMargin
                    height: Theme.itemSizeExtraSmall
                    visible: page.clubInfo() && page.clubInfo().shirtColor
                    spacing: Theme.paddingMedium
                    Label {
                        text: "Draktfarger"
                        font.pixelSize: Theme.fontSizeSmall
                        color: Theme.secondaryColor
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Rectangle {
                        width: Theme.fontSizeLarge; height: Theme.fontSizeLarge
                        anchors.verticalCenter: parent.verticalCenter
                        color: page.clubInfo() ? "#" + page.clubInfo().shirtColor : "transparent"
                        border.color: Theme.secondaryColor
                    }
                    Rectangle {
                        width: Theme.fontSizeLarge; height: Theme.fontSizeLarge
                        anchors.verticalCenter: parent.verticalCenter
                        color: page.clubInfo() && page.clubInfo().pantsColor ? "#" + page.clubInfo().pantsColor : "transparent"
                        border.color: Theme.secondaryColor
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 0

                SectionHeader { text: "Tropp (" + ((page.info.roster || []).length) + ")" }
                Repeater {
                    model: page.info.roster || []
                    delegate: DetailRowLike {
                        label: (modelData.number ? "#" + modelData.number + " " : "") +
                               modelData.firstName + " " + modelData.lastName
                        value: modelData.position || ""
                    }
                }
            }

            Column {
                width: parent.width
                spacing: Theme.paddingSmall
                visible: (page.info.upcoming || []).length > 0

                SectionHeader { text: "Kommende kamper" }
                Repeater {
                    model: (page.info.upcoming || []).slice(0, 10)
                    delegate: MatchRow {
                        match: Nif.normalizeMatch(modelData, new Date())
                        onClicked: pageStack.push(Qt.resolvedUrl("MatchPage.qml"), {
                                                      store: page.store,
                                                      matchId: modelData.matchId,
                                                      summary: Nif.normalizeMatch(modelData, new Date())
                                                  })
                    }
                }
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                visible: page.error !== ""
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.errorColor
                text: page.error
            }
        }

        VerticalScrollDecorator { }
    }

    Component.onCompleted: load()
}
