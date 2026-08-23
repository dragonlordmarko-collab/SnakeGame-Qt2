#pragma once

#include <QObject>
#include <QPoint>
#include <QTimer>
#include <QVariantList>
#include <QVector>

class GameEngine final : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QVariantList snakeSegments READ snakeSegments NOTIFY snakeChanged)
    Q_PROPERTY(int foodX READ foodX NOTIFY foodChanged)
    Q_PROPERTY(int foodY READ foodY NOTIFY foodChanged)
    Q_PROPERTY(int score READ score NOTIFY scoreChanged)
    Q_PROPERTY(int bestScore READ bestScore NOTIFY bestScoreChanged)
    Q_PROPERTY(int tickInterval READ tickInterval NOTIFY speedChanged)
    Q_PROPERTY(int difficulty READ difficulty NOTIFY difficultyChanged)
    Q_PROPERTY(int gameState READ gameState NOTIFY gameStateChanged)
    Q_PROPERTY(bool soundEnabled READ soundEnabled NOTIFY soundEnabledChanged)
    Q_PROPERTY(int gridWidth READ gridWidth CONSTANT)
    Q_PROPERTY(int gridHeight READ gridHeight CONSTANT)

public:
    enum Direction {
        Up = 0,
        Down = 1,
        Left = 2,
        Right = 3
    };
    Q_ENUM(Direction)

    enum Difficulty {
        Easy = 0,
        Normal = 1,
        Hard = 2
    };
    Q_ENUM(Difficulty)

    enum GameState {
        Menu = 0,
        Playing = 1,
        Paused = 2,
        GameOver = 3
    };
    Q_ENUM(GameState)

    explicit GameEngine(QObject *parent = nullptr);

    QVariantList snakeSegments() const;
    int foodX() const { return m_food.x(); }
    int foodY() const { return m_food.y(); }
    int score() const { return m_score; }
    int bestScore() const { return m_bestScore; }
    int tickInterval() const { return m_tickInterval; }
    int difficulty() const { return static_cast<int>(m_difficulty); }
    int gameState() const { return static_cast<int>(m_state); }
    bool soundEnabled() const { return m_soundEnabled; }
    int gridWidth() const { return m_gridWidth; }
    int gridHeight() const { return m_gridHeight; }

    Q_INVOKABLE void startNewGame(int difficultyValue);
    Q_INVOKABLE void setDirection(int directionValue);
    Q_INVOKABLE void pauseGame();
    Q_INVOKABLE void resumeGame();
    Q_INVOKABLE void restartGame();
    Q_INVOKABLE void returnToMenu();
    Q_INVOKABLE void setSoundEnabled(bool enabled);

signals:
    void snakeChanged();
    void foodChanged();
    void scoreChanged();
    void bestScoreChanged();
    void speedChanged();
    void difficultyChanged();
    void gameStateChanged();
    void soundEnabledChanged();
    void foodEaten();
    void gameOver();

private slots:
    void tick();

private:
    bool isOpposite(Direction a, Direction b) const;
    QPoint directionVector(Direction direction) const;
    bool hitsSelf(const QPoint &newHead, bool willGrow) const;
    void spawnFood();
    void finishGame();
    void updateBestScore();
    void applyDifficultySettings();
    void maybeAccelerate();
    int scorePerFood() const;
    int minimumInterval() const;

    QVector<QPoint> m_snake;
    QPoint m_food{-1, -1};
    Direction m_currentDirection{Right};
    Direction m_nextDirection{Right};
    bool m_directionLocked{false};
    int m_score{0};
    int m_bestScore{0};
    Difficulty m_difficulty{Normal};
    int m_tickInterval{130};
    GameState m_state{Menu};
    bool m_soundEnabled{true};
    QTimer m_timer;
    int m_foodCount{0};

    const int m_gridWidth{24};
    const int m_gridHeight{18};
};
