import QtQuick 2.12
import QtGraphicalEffects 1.0

FocusScope {
    id: root
    focus: true

    property real unit: Math.min(width / 1920, height / 1080)
    property int collectionIndex: 0
    property var collection: api.collections.count > 0 ? api.collections.get(collectionIndex) : null
    property var game: collection && shelf.currentIndex >= 0 && shelf.currentIndex < collection.games.count
                       ? collection.games.get(shelf.currentIndex) : null

    function changeCollection(step) {
        if (!api.collections.count) return
        collectionIndex = (collectionIndex + step + api.collections.count) % api.collections.count
        shelf.currentIndex = 0
    }

    function launch() {
        if (!game || game.missing) return
        api.memory.set("collection", collection.name)
        api.memory.set("game", game.title)
        game.launch()
    }

    Keys.onPressed: {
        if (api.keys.isPrevPage(event) || event.key === Qt.Key_Up) {
            changeCollection(-1); event.accepted = true
        } else if (api.keys.isNextPage(event) || event.key === Qt.Key_Down) {
            changeCollection(1); event.accepted = true
        } else if (event.key === Qt.Key_Left) {
            shelf.decrementCurrentIndex(); event.accepted = true
        } else if (event.key === Qt.Key_Right) {
            shelf.incrementCurrentIndex(); event.accepted = true
        } else if (api.keys.isAccept(event)) {
            launch(); event.accepted = true
        }
    }

    Component.onCompleted: {
        var savedCollection = api.memory.get("collection")
        var savedGame = api.memory.get("game")
        for (var i = 0; i < api.collections.count; i++) {
            if (api.collections.get(i).name === savedCollection) {
                collectionIndex = i
                for (var j = 0; j < collection.games.count; j++) {
                    if (collection.games.get(j).title === savedGame) {
                        shelf.currentIndex = j
                        break
                    }
                }
                break
            }
        }
    }

    Rectangle { anchors.fill: parent; color: "#10131c" }

    Image {
        anchors.fill: parent
        source: root.game ? (root.game.assets.background || root.game.assets.screenshot || root.game.assets.banner || "") : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: 0.58
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#a30a0d15" }
            GradientStop { position: 0.45; color: "#8c0a0d15" }
            GradientStop { position: 0.78; color: "#f20a0d15" }
            GradientStop { position: 1.0; color: "#ff0a0d15" }
        }
    }
    Rectangle {
        width: parent.width * 0.7; height: parent.height * 0.69
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#bd0a0d15" }
            GradientStop { position: 1.0; color: "#000a0d15" }
        }
    }

    Row {
        x: 108 * root.unit; y: 65 * root.unit; spacing: 18 * root.unit
        Text { text: "◈"; color: "#ffffff"; font.pixelSize: 32 * root.unit }
        Text { text: "LIVING ROOM"; color: "#ffffff"; font.pixelSize: 21 * root.unit; font.bold: true; font.letterSpacing: 4 * root.unit; anchors.verticalCenter: parent.verticalCenter }
    }
    Text {
        anchors.right: parent.right; anchors.rightMargin: 108 * root.unit; y: 72 * root.unit
        text: root.collection ? (root.collectionIndex + 1) + " / " + api.collections.count : ""
        color: "#b8c0ce"; font.pixelSize: 20 * root.unit; font.letterSpacing: 2 * root.unit
    }

    Column {
        x: 108 * root.unit; y: 204 * root.unit; width: parent.width * 0.56; spacing: 18 * root.unit
        Text {
            text: root.collection ? root.collection.name.toUpperCase() : "YOUR LIBRARY"
            color: "#9fc9ff"; font.pixelSize: 19 * root.unit; font.bold: true; font.letterSpacing: 3 * root.unit
            width: parent.width; elide: Text.ElideRight
        }
        Text {
            text: root.game ? root.game.title : "Your games live here."
            color: "white"; font.pixelSize: 64 * root.unit; font.bold: true
            width: parent.width; maximumLineCount: 2; wrapMode: Text.WordWrap; elide: Text.ElideRight
        }
        Text {
            text: root.game ? [root.game.releaseYear || "", root.game.genre || ""].filter(function(v) { return v }).join("   •   ") : "Add a game collection in Pegasus to get started."
            color: "#d4d9e1"; font.pixelSize: 21 * root.unit
            width: parent.width; elide: Text.ElideRight
        }
        Text {
            text: root.game ? (root.game.summary || root.game.description || "Choose a game and settle in.") : ""
            color: "#c4cbd5"; font.pixelSize: 22 * root.unit; lineHeight: 1.25
            width: parent.width * 0.9; maximumLineCount: 3; wrapMode: Text.WordWrap; elide: Text.ElideRight
        }
        Rectangle {
            visible: !!root.game
            width: 160 * root.unit; height: 54 * root.unit; radius: 27 * root.unit; color: "white"
            Text { anchors.centerIn: parent; text: root.game && root.game.missing ? "UNAVAILABLE" : "▶   PLAY"; color: "#11141c"; font.pixelSize: 16 * root.unit; font.bold: true }
        }
    }

    Text {
        x: 108 * root.unit; y: 669 * root.unit
        text: root.collection ? root.collection.name : "Games"
        color: "white"; font.pixelSize: 27 * root.unit; font.bold: true
    }
    Text {
        anchors.right: parent.right; anchors.rightMargin: 108 * root.unit; y: 679 * root.unit
        text: root.collection ? root.collection.games.count + " GAMES" : ""
        color: "#a7b1bf"; font.pixelSize: 15 * root.unit; font.letterSpacing: 2 * root.unit
    }
    ListView {
        id: shelf
        x: 108 * root.unit; y: 718 * root.unit
        width: parent.width - x; height: 300 * root.unit
        orientation: ListView.Horizontal; spacing: 28 * root.unit
        model: root.collection ? root.collection.games : null
        currentIndex: 0; interactive: false; clip: true
        highlightMoveDuration: 220
        delegate: Item {
            width: 380 * root.unit; height: 290 * root.unit
            property bool selected: ListView.isCurrentItem
            Rectangle {
                id: card
                x: 4 * root.unit; y: 4 * root.unit
                width: parent.width - 8 * root.unit; height: 210 * root.unit
                radius: 24 * root.unit; color: "#30394a"
                border.color: selected ? "white" : "#55ffffff"; border.width: selected ? 4 * root.unit : 1 * root.unit
                Image {
                    anchors.fill: parent; anchors.margins: selected ? 4 * root.unit : 1 * root.unit
                    source: modelData.assets.banner || modelData.assets.steam || modelData.assets.screenshot || modelData.assets.boxFront || ""
                    fillMode: Image.PreserveAspectCrop; asynchronous: true
                    clip: true
                    layer.enabled: true
                    layer.effect: OpacityMask {
                        maskSource: Rectangle {
                            width: card.width - 2 * card.border.width
                            height: card.height - 2 * card.border.width
                            radius: Math.max(0, card.radius - card.border.width)
                        }
                    }
                }
                Text {
                    anchors.centerIn: parent; width: parent.width - 24 * root.unit
                    visible: !modelData.assets.banner && !modelData.assets.steam && !modelData.assets.screenshot && !modelData.assets.boxFront
                    text: modelData.title; color: "white"; horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap; maximumLineCount: 3; elide: Text.ElideRight
                    font.pixelSize: 20 * root.unit; font.bold: true
                }
            }
            Text {
                anchors.top: card.bottom; anchors.topMargin: 15 * root.unit; x: 4 * root.unit
                width: parent.width - 8 * root.unit; text: modelData.title; elide: Text.ElideRight
                color: selected ? "white" : "#b0b9c7"; font.pixelSize: 19 * root.unit; font.bold: selected
            }
            MouseArea { anchors.fill: parent; onClicked: { if (shelf.currentIndex === index) root.launch(); else shelf.currentIndex = index } }
        }
    }
    Text {
        x: 108 * root.unit; anchors.bottom: parent.bottom; anchors.bottomMargin: 38 * root.unit
        text: "←  →  BROWSE     ↑  ↓  COLLECTIONS     SELECT  PLAY"
        color: "#a7b1bf"; font.pixelSize: 15 * root.unit; font.letterSpacing: 1.2 * root.unit
    }
}
