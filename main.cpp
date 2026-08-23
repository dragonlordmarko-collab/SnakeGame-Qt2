#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QCoreApplication>

#include "src/GameEngine.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QCoreApplication::setOrganizationName(QStringLiteral("CourseProject"));
    QCoreApplication::setApplicationName(QStringLiteral("SnakeGame"));

    GameEngine gameEngine;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("gameEngine"), &gameEngine);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(EXIT_FAILURE); },
        Qt::QueuedConnection);

    engine.loadFromModule(QStringLiteral("SnakeGame"), QStringLiteral("Main"));

    return app.exec();
}
