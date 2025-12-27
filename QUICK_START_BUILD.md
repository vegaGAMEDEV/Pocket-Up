# Быстрый старт - Многоформатная сборка

## За 5 минут

### 1. Открытие интерфейса сборки
1. Запустите Pocket-Up
2. Выберите или создайте проект
3. В меню проекта нажмите **"Многоформатная сборка"** ✨ (новая кнопка!)

### 2. Выбор платформы
Вы увидите 4 варианта:
- 🤖 **Android (APK)** - для смартфонов/планшетов Android
- 🍎 **iOS (IPA)** - для iPhone/iPad
- 🌐 **Web (HTML)** - для браузера на любом устройстве
- 🪟 **Windows (EXE)** - для компьютеров Windows

### 3. Заполнение параметров

#### Для APK (Android):
```
App Name:      My Game
Package Name:  com.example.mygame
Version Code:  1
Version Name:  1.0
```

#### Для IPA (iOS):
```
App Name:  My Game
Bundle ID: com.example.mygame
Team ID:   XXXXXXXXXX (ваш Apple Team ID)
```

#### Для HTML (Web):
```
App Name:     My Game
Output Path:  /path/to/output
```

#### Для EXE (Windows):
```
App Name:     My Game
Output Path:  C:\Games\MyGame
```

### 4. Сборка
Нажмите кнопку **"BUILD [ФОРМАТ]"** и ждите уведомления о результате!

## Советы

💡 **Совет 1:** Для Android используйте `com.yourcompany.gamename` как Package Name

💡 **Совет 2:** Для iOS нужна регистрация в Apple Developer Program (стоит $99 в год)

💡 **Совет 3:** HTML-версия работает везде - отличный вариант для быстрого распространения

💡 **Совет 4:** На Windows-системе EXE-сборка работает лучше всего

## Какой формат выбрать?

| Формат | Где запускать | Установка | Лучше всего для |
|--------|---------------|-----------|----------------|
| **APK** | Android-устройства | Google Play, сайт | Мобильные игры |
| **IPA** | iPhone, iPad | App Store | Мобильные игры iOS |
| **HTML** | Любой браузер | Просто откройте HTML | Быстрое распространение |
| **EXE** | Windows ПК | Скачать и запустить | Десктоп игры |

## Что делает приложение?

1. ✅ Экспортирует ваш проект
2. ✅ Упаковывает его в ZIP
3. ✅ Подготавливает к сборке на выбранную платформу
4. ✅ Отправляет на сборку (если доступна)
5. ✅ Показывает уведомление о результате

## Обработка ошибок

❌ **"All fields are required"** - Заполните все поля
❌ **"IPA build requires macOS"** - iOS сборка только на Mac
❌ **Сборка не начинается** - Проверьте наличие свободного места на диске

## Пример использования из Lua-кода

```lua
local multiBuilder = require('plugins.multiBuilder')

-- Простая сборка
local result = multiBuilder.build({
    platform = "apk",
    appName = "My Game",
    appPackage = "com.example.mygame",
    versionCode = "1",
    versionName = "1.0",
    pathToUp = system.pathForFile('export.zip', system.DocumentsDirectory)
})

-- Проверка результата
if result.status == "building" then
    print("Сборка началась!")
elseif result.status == "error" then
    print("Ошибка: " .. result.message)
end
```

## Следующие шаги

- 📖 Прочитайте полное руководство: [BUILD_FORMATS_GUIDE.md](BUILD_FORMATS_GUIDE.md)
- 🔧 Используйте готовые шаблоны: [plugins/buildConfigs.lua](plugins/buildConfigs.lua)
- 📝 Проверьте детали реализации: [BUILD_IMPLEMENTATION_NOTES.md](BUILD_IMPLEMENTATION_NOTES.md)

## Часто задаваемые вопросы

**Q: Почему HTML версия медленнее?**
A: HTML требует запуска через браузер, который медленнее нативного приложения.

**Q: Могу ли я выбрать ориентацию экрана?**
A: Да, отредактируйте файл `plugins/buildConfigs.lua` и в шаблоне измените `orientations`.

**Q: Как изменить иконку приложения?**
A: Для Android используйте папку `AndroidResources/res/`, для iOS - `Images.xcassets/`.

**Q: Сколько времени занимает сборка?**
A: Обычно 1-5 минут в зависимости от размера проекта и платформы.

---

**Удачи в создании игр! 🎮**
