import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    color: "#CC0b1220"
    opacity: visible ? 1 : 0

    Behavior on opacity {
        NumberAnimation { duration: 220 }
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width * 0.76, 400)
        spacing: 14

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: qsTr("GAME OVER")
            color: "#f9fafb"
            font.pixelSize: 38
            font.bold: true
        }

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: qsTr("Рахунок: %1").arg(gameEngine.score)
            color: "#e5e7eb"
            font.pixelSize: 20
        }

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: qsTr("Рекорд: %1").arg(gameEngine.bestScore)
            color: "#9ca3af"
            font.pixelSize: 16
        }

        Button {
            Layout.fillWidth: true
            text: qsTr("Зіграти ще раз")
            focusPolicy: Qt.NoFocus
            onClicked: gameEngine.restartGame()
        }

        Button {
            Layout.fillWidth: true
            text: qsTr("Головне меню")
            focusPolicy: Qt.NoFocus
            onClicked: gameEngine.returnToMenu()
        }
    }
}
