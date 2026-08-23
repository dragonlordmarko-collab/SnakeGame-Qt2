import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtMultimedia

FocusScope {
    id: root

    focus: visible
    Keys.priority: Keys.BeforeItem

    function handleDirection(event) {
        const text = event.text ? event.text.toLowerCase() : ""

        // Support both Latin W/A/S/D and the same physical keys on common
        // Ukrainian/Russian layouts: W=ц, A=ф, S=і/ы, D=в.
        if (event.key === Qt.Key_Up || text === "w" || text === "ц") {
            gameEngine.setDirection(0)
            return true
        }
        if (event.key === Qt.Key_Down || text === "s" || text === "і" || text === "ы") {
            gameEngine.setDirection(1)
            return true
        }
        if (event.key === Qt.Key_Left || text === "a" || text === "ф") {
            gameEngine.setDirection(2)
            return true
        }
        if (event.key === Qt.Key_Right || text === "d" || text === "в") {
            gameEngine.setDirection(3)
            return true
        }
        return false
    }

    onVisibleChanged: {
        if (visible && (gameEngine.gameState === 1 || gameEngine.gameState === 2))
            Qt.callLater(root.forceActiveFocus)
    }

    Keys.onPressed: event => {
        const text = event.text ? event.text.toLowerCase() : ""
        const pausePressed = event.key === Qt.Key_Space || text === "p" || text === "з"

        if (pausePressed) {
            // Ignore key auto-repeat so holding Space/P cannot rapidly toggle pause.
            if (!event.isAutoRepeat) {
                if (gameEngine.gameState === 1)
                    gameEngine.pauseGame()
                else if (gameEngine.gameState === 2)
                    gameEngine.resumeGame()
            }
            event.accepted = true
            return
        }

        if (gameEngine.gameState !== 1)
            return

        if (handleDirection(event))
            event.accepted = true
    }

    Rectangle {
        anchors.fill: parent
        color: "#111827"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 12

        HudPanel {
            Layout.fillWidth: true
        }

        GameBoard {
            Layout.fillWidth: true
            Layout.fillHeight: true
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: gameEngine.gameState === 2
        color: "#B30b1220"
        z: 10

        ColumnLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width * 0.76, 380)
            spacing: 14

            Label {
                Layout.alignment: Qt.AlignHCenter
                text: qsTr("ПАУЗА")
                color: "#f9fafb"
                font.pixelSize: 34
                font.bold: true
            }

            Button {
                Layout.fillWidth: true
                text: qsTr("Продовжити")
                focusPolicy: Qt.NoFocus
                onClicked: {
                    gameEngine.resumeGame()
                    Qt.callLater(root.forceActiveFocus)
                }
            }

            Button {
                Layout.fillWidth: true
                text: qsTr("Головне меню")
                focusPolicy: Qt.NoFocus
                onClicked: gameEngine.returnToMenu()
            }
        }
    }

    GameOverOverlay {
        anchors.fill: parent
        visible: gameEngine.gameState === 3
        z: 11
    }

    // SoundEffect loads audio asynchronously.  On some Windows/FFmpeg setups
    // the first play() can arrive before the sample is Ready.  Keep a pending
    // flag and replay as soon as loading finishes instead of silently losing
    // the sound event.
    property bool pendingEatSound: false
    property bool pendingGameOverSound: false

    function playEatSound() {
        if (!gameEngine.soundEnabled)
            return
        eatSound.stop()
        if (eatSound.status === SoundEffect.Ready) {
            eatSound.play()
        } else if (eatSound.status === SoundEffect.Loading || eatSound.status === SoundEffect.Null) {
            pendingEatSound = true
        } else {
            console.warn("eat.wav is not ready; SoundEffect status:", eatSound.status)
        }
    }

    function playGameOverSound() {
        if (!gameEngine.soundEnabled)
            return
        gameOverSound.stop()
        if (gameOverSound.status === SoundEffect.Ready) {
            gameOverSound.play()
        } else if (gameOverSound.status === SoundEffect.Loading || gameOverSound.status === SoundEffect.Null) {
            pendingGameOverSound = true
        } else {
            console.warn("gameover.wav is not ready; SoundEffect status:", gameOverSound.status)
        }
    }

    SoundEffect {
        id: eatSound
        source: "qrc:/assets/sounds/eat.wav"
        volume: 1.0
        muted: !gameEngine.soundEnabled

        onStatusChanged: {
            if (status === SoundEffect.Ready && root.pendingEatSound) {
                root.pendingEatSound = false
                stop()
                play()
            } else if (status === SoundEffect.Error) {
                root.pendingEatSound = false
                console.warn("Failed to load eat.wav")
            }
        }
    }

    SoundEffect {
        id: gameOverSound
        source: "qrc:/assets/sounds/gameover.wav"
        volume: 1.0
        muted: !gameEngine.soundEnabled

        onStatusChanged: {
            if (status === SoundEffect.Ready && root.pendingGameOverSound) {
                root.pendingGameOverSound = false
                stop()
                play()
            } else if (status === SoundEffect.Error) {
                root.pendingGameOverSound = false
                console.warn("Failed to load gameover.wav")
            }
        }
    }

    Connections {
        target: gameEngine

        function onGameStateChanged() {
            if (gameEngine.gameState === 1 || gameEngine.gameState === 2)
                Qt.callLater(root.forceActiveFocus)
        }

        function onSoundEnabledChanged() {
            if (!gameEngine.soundEnabled) {
                root.pendingEatSound = false
                root.pendingGameOverSound = false
                eatSound.stop()
                gameOverSound.stop()
            }
        }

        function onFoodEaten() {
            root.playEatSound()
        }

        function onGameOver() {
            root.playGameOverSound()
        }
    }
}
