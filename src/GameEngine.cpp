#include "GameEngine.h"

#include <QRandomGenerator>
#include <QSettings>
#include <QVariantMap>
#include <QtGlobal>

#include <algorithm>

GameEngine::GameEngine(QObject *parent)
    : QObject(parent)
{
    // QTimer drives the only authoritative game tick. QML never updates game coordinates.
    m_timer.setTimerType(Qt::PreciseTimer);
    connect(&m_timer, &QTimer::timeout, this, &GameEngine::tick);

    QSettings settings;
    m_bestScore = settings.value(QStringLiteral("bestScore"), 0).toInt();
}

QVariantList GameEngine::snakeSegments() const
{
    // The bridge format is intentionally simple: [{x, y}, ...].
    // Index 0 is always the head; the final item is the tail.
    QVariantList result;
    result.reserve(m_snake.size());

    for (const QPoint &point : m_snake) {
        QVariantMap segment;
        segment.insert(QStringLiteral("x"), point.x());
        segment.insert(QStringLiteral("y"), point.y());
        result.append(segment);
    }

    return result;
}

void GameEngine::startNewGame(int difficultyValue)
{
    m_timer.stop();

    difficultyValue = std::clamp(difficultyValue,
                                 static_cast<int>(Easy),
                                 static_cast<int>(Hard));
    const Difficulty newDifficulty = static_cast<Difficulty>(difficultyValue);
    if (m_difficulty != newDifficulty) {
        m_difficulty = newDifficulty;
        emit difficultyChanged();
    }

    m_score = 0;
    m_foodCount = 0;
    m_currentDirection = Right;
    m_nextDirection = Right;
    m_directionLocked = false;
    applyDifficultySettings();

    const int centerX = m_gridWidth / 2;
    const int centerY = m_gridHeight / 2;
    m_snake = {
        QPoint(centerX, centerY),
        QPoint(centerX - 1, centerY),
        QPoint(centerX - 2, centerY),
        QPoint(centerX - 3, centerY)
    };

    spawnFood();

    emit scoreChanged();
    emit snakeChanged();

    if (m_state != Playing) {
        m_state = Playing;
        emit gameStateChanged();
    }

    m_timer.start(m_tickInterval);
}

void GameEngine::setDirection(int directionValue)
{
    if (m_state != Playing || m_directionLocked) {
        return;
    }

    if (directionValue < static_cast<int>(Up) || directionValue > static_cast<int>(Right)) {
        return;
    }

    const Direction requested = static_cast<Direction>(directionValue);

    // Compare against the direction currently applied to the snake. Once one valid turn is
    // accepted, directionLocked rejects a second turn until the next tick. This prevents a
    // hidden 180-degree reversal caused by two rapid key presses between timer timeouts.
    if (isOpposite(requested, m_currentDirection) || requested == m_currentDirection) {
        return;
    }

    m_nextDirection = requested;
    m_directionLocked = true;
}

void GameEngine::pauseGame()
{
    if (m_state != Playing) {
        return;
    }

    m_timer.stop();
    m_state = Paused;
    emit gameStateChanged();
}

void GameEngine::resumeGame()
{
    if (m_state != Paused) {
        return;
    }

    m_state = Playing;
    emit gameStateChanged();
    m_timer.start(m_tickInterval);
}

void GameEngine::restartGame()
{
    startNewGame(static_cast<int>(m_difficulty));
}

void GameEngine::returnToMenu()
{
    m_timer.stop();
    m_snake.clear();
    m_food = QPoint(-1, -1);
    m_score = 0;
    m_foodCount = 0;
    m_directionLocked = false;

    emit snakeChanged();
    emit foodChanged();
    emit scoreChanged();

    if (m_state != Menu) {
        m_state = Menu;
        emit gameStateChanged();
    }
}

void GameEngine::setSoundEnabled(bool enabled)
{
    if (m_soundEnabled == enabled) {
        return;
    }

    m_soundEnabled = enabled;
    emit soundEnabledChanged();
}

void GameEngine::tick()
{
    if (m_state != Playing || m_snake.isEmpty()) {
        return;
    }

    m_currentDirection = m_nextDirection;
    m_directionLocked = false;

    const QPoint newHead = m_snake.first() + directionVector(m_currentDirection);

    if (newHead.x() < 0 || newHead.x() >= m_gridWidth ||
        newHead.y() < 0 || newHead.y() >= m_gridHeight) {
        finishGame();
        return;
    }

    const bool willGrow = (newHead == m_food);

    // On a normal move the old tail disappears in this same tick. Excluding that single
    // cell from collision checking avoids a false self-collision when the head enters it.
    if (hitsSelf(newHead, willGrow)) {
        finishGame();
        return;
    }

    m_snake.prepend(newHead);

    if (willGrow) {
        ++m_foodCount;
        m_score = m_foodCount * scorePerFood();
        emit scoreChanged();

        maybeAccelerate();
        emit snakeChanged();
        emit foodEaten();

        if (m_snake.size() >= m_gridWidth * m_gridHeight) {
            m_food = QPoint(-1, -1);
            emit foodChanged();
            finishGame();
            return;
        }

        spawnFood();
    } else {
        m_snake.removeLast();
        emit snakeChanged();
    }
}

bool GameEngine::isOpposite(Direction a, Direction b) const
{
    return (a == Up && b == Down) ||
           (a == Down && b == Up) ||
           (a == Left && b == Right) ||
           (a == Right && b == Left);
}

QPoint GameEngine::directionVector(Direction direction) const
{
    switch (direction) {
    case Up:    return QPoint(0, -1);
    case Down:  return QPoint(0, 1);
    case Left:  return QPoint(-1, 0);
    case Right: return QPoint(1, 0);
    }

    return QPoint(0, 0);
}

bool GameEngine::hitsSelf(const QPoint &newHead, bool willGrow) const
{
    int endExclusive = m_snake.size();
    if (!willGrow && endExclusive > 0) {
        --endExclusive;
    }

    for (int i = 0; i < endExclusive; ++i) {
        if (m_snake.at(i) == newHead) {
            return true;
        }
    }

    return false;
}

void GameEngine::spawnFood()
{
    // Building freeCells is bounded by the 24 x 18 grid and cannot loop indefinitely,
    // even when the snake occupies almost the entire board.
    QVector<QPoint> freeCells;
    freeCells.reserve(m_gridWidth * m_gridHeight - m_snake.size());

    for (int y = 0; y < m_gridHeight; ++y) {
        for (int x = 0; x < m_gridWidth; ++x) {
            const QPoint candidate(x, y);
            if (!m_snake.contains(candidate)) {
                freeCells.append(candidate);
            }
        }
    }

    if (freeCells.isEmpty()) {
        m_food = QPoint(-1, -1);
        emit foodChanged();
        return;
    }

    const int index = QRandomGenerator::global()->bounded(freeCells.size());
    m_food = freeCells.at(index);
    emit foodChanged();
}

void GameEngine::finishGame()
{
    m_timer.stop();
    updateBestScore();

    if (m_state != GameOver) {
        m_state = GameOver;
        emit gameStateChanged();
    }

    emit gameOver();
}

void GameEngine::updateBestScore()
{
    if (m_score <= m_bestScore) {
        return;
    }

    m_bestScore = m_score;
    QSettings settings;
    settings.setValue(QStringLiteral("bestScore"), m_bestScore);
    emit bestScoreChanged();
}

void GameEngine::applyDifficultySettings()
{
    int newInterval = 130;
    switch (m_difficulty) {
    case Easy:   newInterval = 180; break;
    case Normal: newInterval = 130; break;
    case Hard:   newInterval = 90;  break;
    }

    if (m_tickInterval != newInterval) {
        m_tickInterval = newInterval;
        emit speedChanged();
    }
}

void GameEngine::maybeAccelerate()
{
    if (m_foodCount == 0 || (m_foodCount % 5) != 0) {
        return;
    }

    const int accelerated = std::max(minimumInterval(), m_tickInterval - 8);
    if (accelerated == m_tickInterval) {
        return;
    }

    m_tickInterval = accelerated;
    m_timer.setInterval(m_tickInterval);
    emit speedChanged();
}

int GameEngine::scorePerFood() const
{
    switch (m_difficulty) {
    case Easy:   return 10;
    case Normal: return 20;
    case Hard:   return 30;
    }

    return 20;
}

int GameEngine::minimumInterval() const
{
    switch (m_difficulty) {
    case Easy:   return 110;
    case Normal: return 75;
    case Hard:   return 55;
    }

    return 75;
}
