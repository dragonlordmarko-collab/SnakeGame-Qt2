import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    implicitHeight: 62
    radius: 12
    color: "#1f2937"
    border.color: "#374151"

    readonly property string difficultyLabel: {
        if (gameEngine.difficulty === 0) return qsTr("Easy")
        if (gameEngine.difficulty === 1) return qsTr("Normal")
        return qsTr("Hard")
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 14

        Label {
            text: qsTr("Рахунок: %1").arg(gameEngine.score)
            color: "#f9fafb"
            font.pixelSize: 17
            font.bold: true

            SequentialAnimation on scale {
                id: scorePulse
                running: false
                NumberAnimation { to: 1.16; duration: 90 }
                NumberAnimation { to: 1.0; duration: 140 }
            }

            Connections {
                target: gameEngine
                function onFoodEaten() { scorePulse.restart() }
            }
        }

        Label {
            text: qsTr("Рекорд: %1").arg(gameEngine.bestScore)
            color: "#d1d5db"
            font.pixelSize: 15
        }

        Item { Layout.fillWidth: true }

        Label {
            text: qsTr("%1 | %2 мс").arg(root.difficultyLabel).arg(gameEngine.tickInterval)
            color: "#9ca3af"
            font.pixelSize: 14
        }

        Button {
            text: qsTr("Пауза")
            enabled: gameEngine.gameState === 1
            focusPolicy: Qt.NoFocus
            onClicked: gameEngine.pauseGame()
        }
    }
}
