#!/bin/sh
# Runs inside VideoLAN's Android build image. Builds VLC for Android (arm64,
# nightly build type, debug-signed) with the VLC fix in /build/fix.patch.
set -ex

# Not named ABI: GMP's configure reads $ABI from the environment
TARGET_ABI="${TARGET_ABI:-arm64}"

git config --global --add safe.directory '*'
git config --global user.name "android-build"
git config --global user.email "android-build@localhost"

cd /build
if [ ! -d vlc-android ]; then
    git clone https://github.com/videolan/vlc-android.git
fi
cd vlc-android
git checkout -q "$VLC_ANDROID_REF"

mkdir -p "$HOME/.android"
cp /build/debug.keystore "$HOME/.android/debug.keystore"

# Web interface for remote access (optional: the app builds without it)
./buildsystem/compile-remoteaccess.sh --download || echo "WARNING: remote access web interface not bundled"

# Fetch libvlcjni and the VLC sources it pins
./buildsystem/compile.sh --init -a "$TARGET_ABI"

# Apply the fix on top of the pinned VLC 3.0.x sources
cd libvlcjni/vlc
git log --oneline -1
if ! git am -3 /build/fix.patch; then
    git am --abort || true
    echo "::error title=Patch did not apply::The fix does not apply to the VLC sources pinned by libvlcjni"
    exit 1
fi
git log --oneline -3
cd ../..

# Build libvlc (prebuilt contribs when available), medialibrary and the app.
# -b keeps our patched VLC sources instead of resetting them.
./buildsystem/compile.sh -b -t --nightly -a "$TARGET_ABI"

ls -la application/app/build/outputs/apk/nightly/
