import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtMultimedia

ApplicationWindow {
    id: window
    width: 900
    height: 700
    minimumWidth: 540
    minimumHeight: 500
    visible: true
    title: qsTr("Змійка")
    color: "#111827"

    MainMenu {
        anchors.fill: parent
        visible: gameEngine.gameState === 0
    }

    GameScreen {
        id: gameScreen
        anchors.fill: parent
        visible: gameEngine.gameState !== 0
    }
}
