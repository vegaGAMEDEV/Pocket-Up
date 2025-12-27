# Сборка APK с помощью Docker

Этот документ содержит инструкции для сборки Pocket Up в APK файл внутри Docker контейнера.

## Вариант 1: Docker (рекомендуется)

### Требования:
- Docker установлен и запущен
- ~4 GB свободного места на диске

### Шаги:

```bash
# 1. Перейдите в корень проекта
cd /workspaces/Pocket-Up

# 2. Соберите Docker образ
docker build -f Dockerfile.apk -t pocketup-builder .

# 3. Запустите сборку
docker run --rm -v $(pwd)/build:/project/build pocketup-builder
```

APK файл будет сохранён в `/workspaces/Pocket-Up/build/`

---

## Вариант 2: Локальная установка (Linux/Ubuntu)

### Требования:
- Java 11+ (`openjdk-11-jdk`)
- Android SDK
- Corona SDK / Solar2D
- ~5 GB свободного места

### Шаги:

```bash
# 1. Сделайте скрипт исполняемым
chmod +x /workspaces/Pocket-Up/build-apk.sh

# 2. Запустите скрипт
/workspaces/Pocket-Up/build-apk.sh

# 3. APK будет в папке build/
```

---

## Вариант 3: Corona Simulator GUI (самый простой)

Если у вас установлен Corona SDK или Solar2D:

1. **Откройте Corona Simulator**
2. **File → Open → выберите папку `/workspaces/Pocket-Up`**
3. **Нажмите Build → Android**
4. **Заполните параметры:**
   - App Name: `Pocket Up`
   - Package Name: `com.sans3r.pocketup`
   - Version Code: `1`
   - Version Name: `1.0`
5. **Нажмите Build**
6. **APK сохранится в выбранной папке**

---

## Параметры сборки

| Параметр | Значение |
|----------|----------|
| App Name | Pocket Up |
| Package Name | com.sans3r.pocketup |
| Version Code | 1 |
| Version Name | 1.0 |
| Min SDK | 21 |
| Target SDK | 33 |
| Orientation | Portrait |

---

## Решение проблем

### "Corona SDK not found"
- Скачайте Corona SDK с https://coronalabs.com/corona-sdk/downloads/
- Или используйте Solar2D: https://github.com/coronalabs/corona/releases

### "Android SDK not found"
- Скрипт автоматически скачивает Android SDK
- Если это не работает, установите вручную: https://developer.android.com/studio/command-line

### "No space left on device"
- Требуется ~5 GB свободного места
- Очистите временные файлы: `docker system prune`

### Сборка зависает
- Это нормально для первой сборки (установка зависимостей)
- Дождитесь завершения (может занять 10-20 минут)

---

## Проверка APK после сборки

```bash
# Проверить содержимое APK
unzip -l build/app.apk

# Установить на устройство/эмулятор
adb install build/app.apk

# Запустить приложение
adb shell am start -n com.sans3r.pocketup/.MainActivity
```

---

## Подпись APK для Google Play

После успешной сборки:

```bash
# 1. Создайте keystore (если его ещё нет)
keytool -genkey -v -keystore pocketup.keystore \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias pocketup

# 2. Подпишите APK
jarsigner -verbose -sigalg SHA256withRSA -digestalg SHA-256 \
  -keystore pocketup.keystore \
  build/app.apk pocketup

# 3. Оптимизируйте APK
zipalign -v 4 build/app.apk build/app-aligned.apk

# 4. Используйте build/app-aligned.apk для Google Play
```

---

**Готово! 🎮 Ваш APK готов к тестированию!**
