import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: page

    property variant store
    property string status: ""

    function save() {
        page.store.apiBase = apiBaseField.text
        page.store.tokenUrl = tokenUrlField.text
        page.store.scope = scopeField.text
        page.store.clientId = clientIdField.text
        page.store.clientSecret = clientSecretField.text
        page.store.accessToken = tokenField.text
        page.store.liveUpdates = liveSwitch.checked
        page.store.liveInterval = intervalSlider.value
        page.store.saveSettings()
        page.status = "Innstillinger lagret. Oppdaterer..."
        page.store.refreshAll(function (err) {
            page.status = err ? err : "Oppdatert " + page.store.lastUpdated
        })
    }

    SilicaFlickable {
        id: flickable

        anchors.fill: parent
        contentHeight: column.height
        clip: true

        PullDownMenu {
            MenuItem {
                text: "Lagre og oppdater"
                onClicked: page.save()
            }
        }

        Column {
            id: column

            width: parent.width
            spacing: Theme.paddingMedium

            PageHeader { title: "Innstillinger" }

            SectionHeader { text: "NIF Data API (data.nif.no)" }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryColor
                text: "Appen bruker NIF Data API på data.nif.no. API-et krever OAuth2 " +
                      "client credentials som bestilles hos NIF Digital, eller et ferdig " +
                      "access token."
            }
            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                text: '<a href="https://forms.office.com/r/LNSJAxKJZu">Bestill API-tilgang hos NIF</a>'
                onLinkActivated: Qt.openUrlExternally(link)
            }

            TextField {
                id: clientIdField
                width: parent.width
                label: "Client ID"
                text: page.store.clientId
                placeholderText: "fra NIF Digital"
            }
            PasswordField {
                id: clientSecretField
                width: parent.width
                label: "Client Secret"
                text: page.store.clientSecret
            }
            PasswordField {
                id: tokenField
                width: parent.width
                label: "Access token (valgfritt)"
                placeholderText: "lim inn et eksisterende Bearer-token"
                text: page.store.accessToken
            }
            TextField {
                id: apiBaseField
                width: parent.width
                label: "API base-URL"
                text: page.store.apiBase
            }
            TextField {
                id: tokenUrlField
                width: parent.width
                label: "Token-URL"
                text: page.store.tokenUrl
            }
            TextField {
                id: scopeField
                width: parent.width
                label: "Scope"
                text: page.store.scope
            }

            SectionHeader { text: "Oppdatering" }

            TextSwitch {
                id: liveSwitch
                width: parent.width
                text: "Live-oppdatering av kamper"
                description: "Poll data.nif.no mens appen er aktiv"
                checked: page.store.liveUpdates
            }
            Slider {
                id: intervalSlider
                width: parent.width
                minimumValue: 10
                maximumValue: 120
                stepSize: 5
                value: page.store.liveInterval
                label: "Live-intervall (sekunder)"
                valueText: value + " s"
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Lagre og test"
                onClicked: page.save()
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: page.status.indexOf("HTTP") === 0 || page.status.indexOf("Kunne") === 0 ||
                       page.status.indexOf("Mangler") === 0 || page.status.indexOf("Fant") === 0
                       ? Theme.errorColor : Theme.secondaryColor
                text: page.status
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
                text: "Data fra data.nif.no (NIF Data API). " +
                      "Sist oppdatert: " + (page.store.lastUpdated || "aldri")
            }
        }

        VerticalScrollDecorator { }
    }
}
