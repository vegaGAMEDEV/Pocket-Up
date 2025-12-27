# Pocket Up APK - Краткая инструкция

## ⚡ Самый быстрый способ (1 минута)

Если у вас уже установлен Corona SDK или Solar2D:

### Способ 1: GUI (самый простой)

```bash
# 1. Откройте Corona Simulator или Solar2D
# 2. File → Open Project → выберите папку проекта
# 3. Build → Android
# 4. Заполните:
#    - App Name: Pocket Up
#    - Package: com.sans3r.pocketup
#    - Version: 1.0
# 5. Нажмите Build
```

**Готово! APK будет в выбранной папке.**

---

## 🐳 Способ 2: Docker (если не установлен Corona)

```bash
# 1. Установите Docker (если нужно)
# Ubuntu/Debian:
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# 2. Соберите образ
cd /workspaces/Pocket-Up
docker build -f Dockerfile.apk -t pocketup-builder .

# 3. Запустите сборку
docker run --rm -v $(pwd)/build:/project/build pocketup-builder

# APK появится в ./build/
```

---

## 📦 Способ 3: Локальная установка (Linux/Mac)

```bash
# 1. Установите Java
sudo apt install -y openjdk-11-jdk wget unzip

# 2. Скачайте Corona SDK
mkdir -p ~/Corona
cd ~/Corona
# Скачайте с https://coronalabs.com/corona-sdk/downloads/
# или используйте Solar2D:
wget https://github.com/coronalabs/corona/releases/download/2024.3691/CoronaSDK-Linux-2024.3691.tar.gz
tar -xzf CoronaSDK-*.tar.gz
export PATH="$PATH:~/Corona/bin"

# 3. Создайте keystore для подписи (только один раз)
keytool -genkey -v -keystore ~/.android/pocketup.keystore \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias pocketup \
  -dname "CN=Pocket Up,O=Your Company,C=RU"

# 4. Запустите сборку
cd /workspaces/Pocket-Up
chmod +x build_apk_simple.sh
./build_apk_simple.sh
```

---

## ✅ Проверка проекта перед сборкой

```bash
# Запустите скрипт проверки
lua check_project.lua

# Должны быть зелёные галочки ✓ напротив всех файлов
```

---

## 🔍 Параметры сборки

| Параметр | Значение |
|----------|----------|
| **App Name** | Pocket Up |
| **Package Name** | com.sans3r.pocketup |
| **Version Code** | 1 |
| **Version Name** | 1.0 |
| **Min SDK** | 21 |
| **Target SDK** | 33 |

---

## 📱 После сборки

### Установить на устройство

```bash
# Через ADB (Android Debug Bridge)
adb install ./build/Pocket-Up.apk

# Или через компьютер, если устройство подключено
adb devices
adb install -r ./build/Pocket-Up.apk
```

### Отправить на Google Play

```bash
# 1. Подпишите APK (если ещё не подписано)
jarsigner -verbose -sigalg SHA256withRSA -digestalg SHA-256 \
  -keystore ~/.android/pocketup.keystore \
  ./build/Pocket-Up.apk pocketup

# 2. Оптимизируйте
zipalign -v 4 ./build/Pocket-Up.apk ./build/Pocket-Up-aligned.apk

# 3. Загрузите ./build/Pocket-Up-aligned.apk в Google Play Console
```

---

## 🆘 Если что-то не работает

### "Corona SDK not found"
→ Скачайте с https://coronalabs.com или установите Solar2D

### "No space left"
→ Очистите временные файлы: `docker system prune` или удалите старые сборки

### "Permission denied"
→ `chmod +x build_apk_simple.sh` и попробуйте снова

### "APK не устанавливается"
→ Может быть более старая версия уже установлена:
```bash
adb uninstall com.sans3r.pocketup
adb install ./build/Pocket-Up.apk
```

---

## 📚 Ссылки

- **Corona SDK**: https://coronalabs.com
- **Solar2D**: https://github.com/coronalabs/corona/releases
- **Android SDK**: https://developer.android.com/studio/command-line
- **Google Play Console**: https://play.google.com/console

---

**🎮 Готово! Ваше приложение собрано и готово к тестированию!**
