#!/bin/sh
# Extract Google Maps API key from Flutter dart-define and inject into Info.plist.
# Add this as a "Run Script" build phase in Xcode after the app Info.plist exists.

if [ -z "$DART_DEFINES" ] && [ -f "$SRCROOT/Flutter/flutter_export_environment.sh" ]; then
  # shellcheck disable=SC1091
  . "$SRCROOT/Flutter/flutter_export_environment.sh"
fi

if [ -z "$DART_DEFINES" ]; then
  echo "warning: DART_DEFINES is empty; Google Maps API key was not injected."
  exit 0
fi

KEY=$(printf '%s' "$DART_DEFINES" | tr ',' '\n' | while read -r encoded; do
  decoded=$(printf '%s' "$encoded" | base64 --decode 2>/dev/null || printf '%s' "$encoded" | base64 -D 2>/dev/null)
  if [ "${decoded#GOOGLE_MAPS_API_KEY=}" != "$decoded" ]; then
    printf '%s' "${decoded#GOOGLE_MAPS_API_KEY=}"
    break
  fi
done)

if [ -z "$KEY" ]; then
  echo "warning: GOOGLE_MAPS_API_KEY dart-define is empty; Google Maps API key was not injected."
  exit 0
fi

PLIST_PATH="$TARGET_BUILD_DIR/$INFOPLIST_PATH"
if [ ! -f "$PLIST_PATH" ]; then
  echo "warning: Info.plist not found at $PLIST_PATH; Google Maps API key was not injected."
  exit 0
fi

/usr/libexec/PlistBuddy -c "Set :GoogleMapsApiKey $KEY" "$PLIST_PATH" 2>/dev/null || \
/usr/libexec/PlistBuddy -c "Add :GoogleMapsApiKey string $KEY" "$PLIST_PATH" 2>/dev/null || {
  echo "warning: Could not inject Google Maps API key into Info.plist."
  exit 0
}

echo "Google Maps API key injected from dart-define."
