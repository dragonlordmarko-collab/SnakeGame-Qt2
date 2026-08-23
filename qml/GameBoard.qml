import QtQuick

Item {
    id: root

    readonly property int cellSize: Math.max(
        1,
        Math.floor(Math.min(width / gameEngine.gridWidth,
                            height / gameEngine.gridHeight)))
    readonly property real boardWidth: cellSize * gameEngine.gridWidth
    readonly property real boardHeight: cellSize * gameEngine.gridHeight

    Rectangle {
        id: board
        width: root.boardWidth
        height: root.boardHeight
        anchors.centerIn: parent
        color: "#0b1220"
        border.color: "#4b5563"
        border.width: 2
        clip: true

        Repeater {
            model: gameEngine.snakeSegments

            delegate: Rectangle {
                required property var modelData
                required property int index

                width: root.cellSize - 1
                height: root.cellSize - 1
                x: modelData.x * root.cellSize
                y: modelData.y * root.cellSize
                radius: Math.max(1, root.cellSize * 0.18)
                color: index === 0 ? "#34d399" : "#10b981"
                border.color: index === 0 ? "#d1fae5" : "#6ee7b7"
                border.width: index === 0 ? 1 : 0
            }
        }

        Rectangle {
            id: food
            visible: gameEngine.foodX >= 0 && gameEngine.foodY >= 0
            width: root.cellSize - 2
            height: root.cellSize - 2
            x: gameEngine.foodX * root.cellSize + 1
            y: gameEngine.foodY * root.cellSize + 1
            radius: width / 2
            color: "#fb7185"

            SequentialAnimation on scale {
                loops: Animation.Infinite
                NumberAnimation { from: 0.90; to: 1.08; duration: 420; easing.type: Easing.InOutQuad }
                NumberAnimation { from: 1.08; to: 0.90; duration: 420; easing.type: Easing.InOutQuad }
            }
        }
    }
}
