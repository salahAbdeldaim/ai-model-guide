#!/usr/bin/env bash
# Build the Flutter web app on Vercel.
#
# Vercel's Linux image does not include Flutter, so this script downloads the
# exact stable SDK version used by the team, then builds build/web. The
# download is cached under $HOME, so repeat builds can reuse it when Vercel
# preserves the build cache.
set -euo pipefail

FLUTTER_VERSION="3.50.3"
FLUTTER_HOME="$HOME/flutter-sdk-$FLUTTER_VERSION"
FLUTTER_BIN="$FLUTTER_HOME/flutter/bin/flutter"
ARCHIVE="flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
DOWNLOAD_URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/${ARCHIVE}"

# Always build from the repository root, even if the script is called from
# another directory.
cd "$(dirname "$0")/.."

if [ ! -x "$FLUTTER_BIN" ]; then
  echo "Downloading Flutter $FLUTTER_VERSION..."
  mkdir -p "$FLUTTER_HOME"
  curl --fail --location --retry 3 --retry-delay 5 \
    "$DOWNLOAD_URL" --output "/tmp/$ARCHIVE"
  tar --extract --file "/tmp/$ARCHIVE" --directory "$FLUTTER_HOME"
fi

export PATH="$FLUTTER_HOME/flutter/bin:$PATH"

# Flutter uses Git to inspect its own SDK checkout. Marking that checkout as
# safe avoids Git's "dubious ownership" error in container-like builders.
git config --global --add safe.directory "$FLUTTER_HOME/flutter" || true

flutter --version
flutter config --enable-web --no-analytics
flutter pub get
flutter build web --release --base-href /
