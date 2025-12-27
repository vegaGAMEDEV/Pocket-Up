Script#!/bin/bash
set -e

# Pocket Up - APK Builder ScriptScript
# Этот скрипт подготавливаподготавливаетподготавливаподготавливаететет окружение и собирает APK

echo "================================"
echo "Pocket Up - APK Builder"
echo "================================"

# Step 1: Install dependencies
echo ""
echo "[1/5] Installing Java and build tools..."
sudo apt update
sudo apt install -y openjdk-11-jdk unzip wget curl

# Step 2: Setup Android SDK
echo ""
echo "[2/5] Setting up Android SDK..."
ANDROID_SDK_ROOT="$HOME/Android/sdk"
mkdir -p "$ANDROID_SDK_ROOT"

# Download Android Command-line Tools
echo "Downloading Android Command-line Tools..."
CMDLINE_VERSION="11076708"  # Latest version as of 2024
wget -q https://dl.google.com/android/repository/commandlinetools-linux-${CMDLINE_VERSION}_latest.zip -O /tmp/cmdline-tools.zip

# Extract and setup
unzip -q /tmp/cmdline-tools.zip -d "$ANDROID_SDK_ROOT"
rm /tmp/cmdline-tools.zip

# Setup environment variables
export ANDROID_SDK_ROOT="$HOME/Android/sdk"
export PATH="$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:$ANDROID_SDK_ROOT/platform-tools:$PATH"

# Accept licenses
echo ""
echo "[3/5] Installing Android SDK components..."
yes | $ANDROID_SDK_ROOT/cmdline-tools/latest/bin/sdkmanager --sdk_root=$ANDROID_SDK_ROOT "platform-tools"
yes | $ANDROID_SDK_ROOT/cmdline-tools/latest/bin/sdkmanager --sdk_root=$ANDROID_SDK_ROOT "platforms;android-33"
yes | $ANDROID_SDK_ROOT/cmdline-tools/latest/bin/sdkmanager --sdk_root=$ANDROID_SDK_ROOT "build-tools;33.0.2"

# Step 3: Download Solar2D
echo ""
echo "[4/5] Downloading Solar2D..."
SOLAR2D_VERSION="2024.3691"
mkdir -p "$HOME/Solar2D"
wget -q https://github.com/coronalabs/corona/releases/download/$SOLAR2D_VERSION/CoronaSDK-*.tar.gz -O /tmp/solar2d.tar.gz || \
wget -q https://builds.coronalabs.com/daily/CoronaSDK-*.tar.gz -O /tmp/solar2d.tar.gz

tar -xzf /tmp/solar2d.tar.gz -C "$HOME/Solar2D"
rm /tmp/solar2d.tar.gz

export CORONA_PATH="$HOME/Solar2D"
export PATH="$CORONA_PATH/bin:$PATH"

# Step 4: Build APK
echo ""
echo "[5/5] Building APK..."
cd "$(dirname "$0")"

# Create build command using Corona/Solar2D
# This assumes Solar2D CLI is available
coronabuilder="\$CORONA_PATH/bin/coronabuilder"

if [ -f "$coronabuilder" ]; then
    $coronabuilder \
        --platform android \
        --app-name "Pocket Up" \
        --package-name "com.sans3r.pocketup" \
        --version-code "1" \
        --version-name "1.0" \
        --android-sdk "$ANDROID_SDK_ROOT" \
        --output-dir "./build" \
        ./
    echo ""
    echo "✓ APK build completed!"
    echo "Output: ./build/app.apk"
else
    echo ""
    echo "Solar2D CLI not found. Using manual export method..."
    
    # Alternative: Manual export and Gradle build
    # Create a minimal Android project structure
    echo "Preparing Android project structure..."
    
    # This would require more complex setup
    # For now, provide guidance
    echo ""
    echo "Please use Corona Simulator GUI to build:"
    echo "1. Open this folder in Corona Simulator"
    echo "2. Click Build → Android"
    echo "3. Fill in the parameters"
    echo "4. Select output directory: ./build"
    echo "5. Click Build"
fi

echo ""
echo "================================"
echo "Build process completed!"
echo "================================"
