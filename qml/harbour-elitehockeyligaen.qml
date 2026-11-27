import QtQuick 2.6
import Sailfish.Silica 1.0
import "js/nif.js" as Nif
import "pages"
import "cover"

ApplicationWindow {
    id: window

    property alias store: store

    initialPage: Component { MainPage { store: window.store } }
    cover: Component { CoverPage { store: window.store } }

    allowedOrientations: Orientation.Portrait

    Store {
        id: store
    }

    Timer {
        id: liveTimer

        interval: Math.max(10, window.store.liveInterval) * 1000
        repeat: true
        running: window.store.liveUpdates && window.applicationActive && window.store.tournamentId > 0
        onTriggered: window.store.refreshLive()
    }

    Connections {
        target: store
        onFailed: console.log("EHL: " + message)
    }

    Component.onCompleted: store.refreshAll()
}
