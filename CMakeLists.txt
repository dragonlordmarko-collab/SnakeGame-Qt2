cmake_minimum_required(VERSION 3.21)

project(SnakeGame VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(Qt6 6.5 REQUIRED COMPONENTS Quick QuickControls2 Multimedia)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(SnakeGame
    MANUAL_FINALIZATION
    main.cpp
    src/GameEngine.cpp
    src/GameEngine.h
)


set_source_files_properties(qml/Main.qml PROPERTIES QT_RESOURCE_ALIAS Main.qml)
set_source_files_properties(qml/MainMenu.qml PROPERTIES QT_RESOURCE_ALIAS MainMenu.qml)
set_source_files_properties(qml/GameScreen.qml PROPERTIES QT_RESOURCE_ALIAS GameScreen.qml)
set_source_files_properties(qml/GameBoard.qml PROPERTIES QT_RESOURCE_ALIAS GameBoard.qml)
set_source_files_properties(qml/HudPanel.qml PROPERTIES QT_RESOURCE_ALIAS HudPanel.qml)
set_source_files_properties(qml/GameOverOverlay.qml PROPERTIES QT_RESOURCE_ALIAS GameOverOverlay.qml)

qt_add_qml_module(SnakeGame
    URI SnakeGame
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/MainMenu.qml
        qml/GameScreen.qml
        qml/GameBoard.qml
        qml/HudPanel.qml
        qml/GameOverOverlay.qml
)

qt_add_resources(SnakeGame snake_audio
    PREFIX "/"
    FILES
        assets/sounds/eat.wav
        assets/sounds/gameover.wav
)

target_link_libraries(SnakeGame
    PRIVATE
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::Multimedia
)

qt_finalize_executable(SnakeGame)
