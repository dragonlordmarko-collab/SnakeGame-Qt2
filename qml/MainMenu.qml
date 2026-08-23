import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    color: "#111827"

    property int selectedDifficulty: 1

    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width * 0.82, 520)
        spacing: 20

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: qsTr("ЗМІЙКА")
            color: "#f9fafb"
            font.pixelSize: 44
            font.bold: true
        }

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: qsTr("Кросплатформна гра на Qt 6, C++ та QML")
            color: "#9ca3af"
            font.pixelSize: 16
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: difficultyColumn.implicitHeight + 32
            radius: 16
            color: "#1f2937"
            border.color: "#374151"

            ColumnLayout {
                id: difficultyColumn
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: qsTr("Рівень складності")
                    color: "#e5e7eb"
                    font.pixelSize: 18
                    font.bold: true
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Repeater {
                        model: [
                            { label: qsTr("Easy"), value: 0 },
                            { label: qsTr("Normal"), value: 1 },
                            { label: qsTr("Hard"), value: 2 }
                        ]

                        delegate: Button {
                            required property var modelData
                            Layout.fillWidth: true
                            text: modelData.label
                            checkable: true
                            checked: root.selectedDifficulty === modelData.value
                            onClicked: root.selectedDifficulty = modelData.value
                        }
                    }
                }
            }
        }

        Button {
            Layout.fillWidth: true
            text: qsTr("Почати гру")
            font.pixelSize: 18
            onClicked: gameEngine.startNewGame(root.selectedDifficulty)
        }

        RowLayout {
            Layout.fillWidth: true

            Label {
                Layout.fillWidth: true
                text: qsTr("Найкращий результат: %1").arg(gameEngine.bestScore)
                color: "#d1d5db"
                font.pixelSize: 16
            }

            RowLayout {
                spacing: 8

                Switch {
                    id: soundSwitch
                    text: ""
                    checked: gameEngine.soundEnabled
                    focusPolicy: Qt.NoFocus
                    onToggled: gameEngine.setSoundEnabled(checked)
                }

                Label {
                    text: soundSwitch.checked ? qsTr("Звук: увімкнено") : qsTr("Звук: вимкнено")
                    color: "#d1d5db"
                    font.pixelSize: 14
                }
            }
        }

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: qsTr("Керування: стрілки або W/A/S/D, пауза: Space або P")
            color: "#6b7280"
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }
    }
}
