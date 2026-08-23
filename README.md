# Snake Game

Qt/QML implementation of the classic Snake game developed as a coursework project.

## Features

- Grid-based Snake gameplay on a 24 × 18 field
- Arrow keys or W/A/S/D for movement
- Easy, Normal and Hard difficulty modes
- Score and persistent high score via `QSettings`
- Automatic speed increase during a game
- Pause/resume and restart
- Sound effects for food and Game Over
- Wall and self-collision detection

## Technologies

- C++17
- Qt 6.5+
- QML / Qt Quick
- Qt Quick Controls 2
- Qt Multimedia
- CMake 3.21+

## Build

1. Install Qt 6.5 or newer with Quick, Quick Controls 2 and Multimedia modules.
2. Open `CMakeLists.txt` in Qt Creator.
3. Select a compatible Qt kit and run **Configure Project**.
4. Build and run the `SnakeGame` target.

The project was runtime-tested on Windows x64. Linux and macOS are not claimed as tested platforms.

## Controls

- Arrow keys or W/A/S/D — movement
- Space or P — pause/resume
- Main menu — select difficulty and toggle sound

## Gameplay parameters

| Difficulty | Start interval | Minimum interval | Score per food |
|---|---:|---:|---:|
| Easy | 180 ms | 110 ms | 10 |
| Normal | 130 ms | 75 ms | 20 |
| Hard | 90 ms | 55 ms | 30 |

The snake starts with 4 segments moving right. After every 5 food items, the movement interval decreases by 8 ms until the selected minimum interval is reached.
