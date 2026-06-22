#!/bin/bash
# Extract Google Maps API key from Flutter dart-define and inject into Info.plist.
# Add this as a "Run Script" build phase in Xcode, BEFORE "Copy Bundle Resources".

if [ -n "$DART_DEFINES" ]; then
  KEY=$(echo "$DART_DEFINES" | tr ',' '\n' | while read -r encoded; do
    decoded=$(echo "$encoded" | base64 --decode 2>/dev/null || echo "$encoded" | base64 -D 2>/dev/null)
    if [ "${decoded#GOOGLE_MAPS_API_KEY=}" != "$decoded" ]; then
      echo "${decoded#GOOGLE_MAPS_API_KEY=}"
      break
    fi
  done)

  if [ -n "$KEY" ]; then
    /usr/libexec/PlistBuddy -c "Set :GoogleMapsApiKey $KEY" "$TARGET_BUILD_DIR/$INFOPLIST_PATH" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :GoogleMapsApiKey string $KEY" "$TARGET_BUILD_DIR/$INFOPLIST_PATH" 2>/dev/null || \
    echo "warning: Could not inject Google Maps API key into Info.plist"
    echo "Google Maps API key injected from dart-define."
  fi
fi
