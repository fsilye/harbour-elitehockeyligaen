import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"
import "../js/nif.js" as Nif

Page {
    id: page

    property variant store
    property int matchId
    property var summary
    property var detail: ({})
    property string error: ""

    function load() {
        page.store.fetchMatchDetail(page.matchId, function (err, d) {
            page.error = err || ""
            page.detail = d
        })
    }

    SilicaFlickable {
        id: flickable

        anchors.fill: parent
        contentHeight: column.height
        clip: true

        PullDownMenu {
            MenuItem {
                text: "Oppdater kamp"
                onClicked: page.load()
            }
        }

        Column {
            id: column

            width: parent.width
            spacing: Theme.paddingMedium

            PageHeader {
                title: page.summary ? page.summary.home + " - " + page.summary.away : "Kamp"
                description: page.summary ? (page.summary.roundName + "  ·  " +
                    Nif.formatDate(Nif.parseDate(page.summary.date))) : ""
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                font.pixelSize: Theme.fontSizeHuge
                font.bold: true
                color: page.summary && page.summary.status === "live" ? Theme.errorColor : Theme.highlightColor
                text: page.summary && page.summary.status !== "scheduled"
                      ? page.summary.result
                      : Nif.formatTime(page.summary ? page.summary.startTime : "")
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryColor
                visible: page.summary && page.summary.status === "live"
                text: "LIVE - oppdateres automatisk"
            }

            Column {
                width: parent.width
                spacing: Theme.paddingSmall
                visible: page.detail.periods && page.detail.periods.length > 0

                SectionHeader { text: "Perioderesultater" }
                Repeater {
                    model: page.detail.periods || []
                    delegate: DetailRowLike {
                        label: modelData.partialResultType
                        value: modelData.homeGoals + " - " + modelData.awayGoals
                    }
                }
            }

            Column {
                width: parent.width
                spacing: Theme.paddingSmall
                visible: (page.detail.goals || []).length > 0

                SectionHeader { text: "Mål (" + page.detail.goals.length + ")" }
                Repeater {
                    model: page.detail.goals || []
                    delegate: GoalItem { goal: modelData }
                }
            }

            Column {
                width: parent.width
                spacing: Theme.paddingSmall
                visible: (page.detail.penalties || []).length > 0

                SectionHeader { text: "Utvisninger (" + page.detail.penalties.length + ")" }
                Repeater {
                    model: page.detail.penalties || []
                    delegate: DetailRowLike {
                        label: modelData.player + " (" + modelData.team + ")"
                        value: modelData.minutes + " min - " + modelData.infraction
                    }
                }
            }

            Column {
                width: parent.width
                spacing: Theme.paddingSmall
                visible: (page.detail.goalies || []).length > 0

                SectionHeader { text: "Målvakter" }
                Repeater {
                    model: page.detail.goalies || []
                    delegate: DetailRowLike {
                        label: modelData.firstName + " " + modelData.lastName + " (" + (modelData.teamShortName || modelData.teamName) + ")"
                        value: "Redninger: " + modelData.svPct + "%  ·  GAA: " + modelData.gaa
                    }
                }
            }

            Column {
                width: parent.width
                spacing: Theme.paddingSmall
                visible: (page.detail.players || []).length > 0

                SectionHeader { text: "Beste spillere i kampen" }
                Repeater {
                    model: topPlayers()
                    delegate: DetailRowLike {
                        label: modelData.firstName + " " + modelData.lastName + " (" + (modelData.teamShortName || modelData.teamName) + ")"
                        value: (modelData.points || modelData.pts) + " p  (" + modelData.goalsScored + " mål, " + modelData.assists + " assist)"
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

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                visible: page.summary && page.summary.venue !== ""
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryColor
                text: page.summary.venue +
                      (page.summary.spectators > 0 ? "  ·  " + page.summary.spectators + " tilskuere" : "")
            }
        }

        VerticalScrollDecorator { }
    }

    Timer {
        interval: Math.max(10, page.store.liveInterval) * 1000
        repeat: true
        running: page.summary && page.summary.status === "live" && page.store.liveUpdates
        onTriggered: page.load()
    }

    function topPlayers() {
        var list = (page.detail.players || []).slice()
        list.sort(function (a, b) { return (b.points || b.pts || 0) - (a.points || a.pts || 0) })
        return list.slice(0, 5)
    }

    Component.onCompleted: load()
}
