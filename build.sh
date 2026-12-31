#!/bin/sh
# Builds the tiny dev/wireless adb APK.
# Usage: ./build.sh [debug|release]
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
MODE="${1:-debug}"
case "$MODE" in
    debug|release) ;;
    *) echo "usage: $0 [debug|release]" >&2; exit 2 ;;
esac

SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
BT=$(ls -d "$SDK"/build-tools/* 2>/dev/null | sort -V | tail -n 1)
if [ -d "$SDK/platforms/android-36" ]; then
    PLATFORM="$SDK/platforms/android-36"
else
    PLATFORM=$(ls -d "$SDK"/platforms/android-* 2>/dev/null | sort -V | tail -n 1)
fi
JAR="$PLATFORM/android.jar"
BUILD="$ROOT/build"
DIST="$ROOT/dist"
if [ "$MODE" = "release" ]; then
    APK="$DIST/DevWirelessAdb-release.apk"
else
    APK="$DIST/DevWirelessAdb.apk"
fi

if [ -z "$BT" ] || [ ! -f "$JAR" ]; then
    echo "Android SDK not found. Set ANDROID_HOME." >&2
    echo "Need build-tools and platforms/android-36." >&2
    exit 1
fi

rm -rf "$BUILD"
mkdir -p "$BUILD/classes" "$BUILD/dex" "$DIST"

# Icon and manifest resources.
"$BT/aapt2" compile --dir "$ROOT/res" -o "$BUILD/res.zip"
"$BT/aapt2" link -o "$BUILD/base.apk" -I "$JAR" \
    --manifest "$ROOT/AndroidManifest.xml" "$BUILD/res.zip"

# Java to DEX.
javac --release 8 -classpath "$JAR" -d "$BUILD/classes" \
    "$ROOT/java/com/example/devoptions/MainActivity.java"
jar cf "$BUILD/classes.jar" -C "$BUILD/classes" .
"$BT/d8" --release --min-api 21 --lib "$JAR" \
    --output "$BUILD/dex" "$BUILD/classes.jar"

# Add classes.dex and align.
cp "$BUILD/base.apk" "$BUILD/unsigned.apk"
(cd "$BUILD/dex" && zip -q -j "$BUILD/unsigned.apk" classes.dex)
"$BT/zipalign" -f -p 4 "$BUILD/unsigned.apk" "$BUILD/aligned.apk"

# Sign.
if [ "$MODE" = "release" ]; then
    KEYSTORE="${RELEASE_KEYSTORE:-$ROOT/.signing/release.keystore}"
    ALIAS="${RELEASE_ALIAS:-devoptions}"
    if [ ! -f "$KEYSTORE" ]; then
        echo "Release keystore not found: $KEYSTORE" >&2
        exit 1
    fi
    if [ -n "${RELEASE_PASSWORD:-}" ]; then
        PASS="$RELEASE_PASSWORD"
    elif [ -f "$ROOT/.signing/release.pass" ]; then
        PASS=$(cat "$ROOT/.signing/release.pass")
    else
        echo "Release password not set. Set RELEASE_PASSWORD or create .signing/release.pass." >&2
        exit 1
    fi
    "$BT/apksigner" sign --ks "$KEYSTORE" --ks-key-alias "$ALIAS" \
        --ks-pass "pass:$PASS" --key-pass "pass:$PASS" \
        --out "$APK" "$BUILD/aligned.apk"
else
    KEYSTORE="$HOME/.android/debug.keystore"
    if [ ! -f "$KEYSTORE" ]; then
        KEYSTORE="$BUILD/debug.keystore"
        keytool -genkeypair -keystore "$KEYSTORE" -alias androiddebugkey \
            -storepass android -keypass android -keyalg RSA -keysize 2048 \
            -validity 10000 -dname "CN=Android Debug,O=Android,C=US" >/dev/null
    fi
    "$BT/apksigner" sign --ks "$KEYSTORE" --ks-key-alias androiddebugkey \
        --ks-pass pass:android --key-pass pass:android \
        --out "$APK" "$BUILD/aligned.apk"
fi

"$BT/apksigner" verify "$APK"
echo "$APK"
ls -lh "$APK" | awk '{print $5}'
