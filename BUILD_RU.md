# B-Human 2026: запуск симулятора

## macOS (Apple Silicon)

Распакуйте `BHuman-SimRobot-macOS-arm64.zip` и запустите `Run B-Human.command`.
Будет открыта быстрая сцена одного робота K1. Другие сцены находятся в
`Config/Scenes/K1` и `Config/Scenes/T1`.

Для пересборки из исходников нужны Xcode и CMake. Запустите
`Make/macOS/generate`, затем соберите цель `SimRobot` в конфигурации `Release`
из `Make/macOS/B-Human.xcodeproj`. Пакет создаёт `Make/macOS/package-release`.

## Windows x64 без WSL

Нужны Visual Studio с компонентом «Desktop development with C++» и CMake.
Запустите `Make\Windows\build-native.cmd`. Скрипт загружает проверенный
ONNX Runtime 1.22.0 из NuGet, строит цель `SimRobot` через MSVC и создаёт
`dist\BHuman-SimRobot-Windows-x64-Release.zip`. Если установлена Visual Studio
2022, используйте `Make\Windows\build-native.cmd -Generator "Visual Studio 17 2022"`.
В готовом архиве запускается `SimRobot.exe`; сцены лежат в `Config\Scenes`.
Для трёхмерных сцен нужен видеодрайвер с поддержкой OpenGL 3.3. На
виртуальном Windows Server без такого драйвера окно программы открывается,
но загрузка 3D-сцены не работает.

## Работа с поведением

В SimRobot можно менять и проверять поведение B-Human. Встроенный тестовый
фреймворк запускает повторные игры и игровые ситуации; команды `test game`
и `test situation` вводятся в консоли сцены. Исходники поведения находятся в
`Src/Modules/BehaviorControl` и `Src/Tools/BehaviorControl`. После правок
нужно пересобрать `SimRobot`.

Этот репозиторий не содержит готового обучения политики для Roki 2 и не
поддерживает прямое развёртывание на Roki 2. Для переноса нужны отдельные
адаптеры кинематики, сенсоров и движений. Начните с проверки алгоритма в
сценах B-Human и зафиксируйте входы, выходы и результаты тестов, прежде чем
переносить его в код Roki 2.

Больше команд тестирования: https://docs.b-human.de/coderelease2026/test-framework/

This product includes software developed by B-Human (http://www.b-human.de).
