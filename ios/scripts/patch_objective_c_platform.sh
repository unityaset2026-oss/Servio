#!/bin/bash
set -euo pipefail

FRAMEWORK_PATH="${TARGET_BUILD_DIR}/${FRAMEWORKS_FOLDER_PATH}/objective_c.framework/objective_c"

if [[ "${SDK_NAME:-}" == iphonesimulator* || "${EFFECTIVE_PLATFORM_NAME:-}" == "-iphonesimulator" ]]; then
  echo "Skipping objective_c.framework platform patch for iOS simulator"
  exit 0
fi

if [ ! -f "$FRAMEWORK_PATH" ]; then
  echo "objective_c.framework not found, skipping patch"
  exit 0
fi

PLATFORM=$(xcrun vtool -show-build "$FRAMEWORK_PATH" 2>/dev/null | grep platform | awk '{print $2}')

if [ "$PLATFORM" != "IOS" ]; then
  echo "Patching objective_c.framework platform from $PLATFORM to IOS"
  export FRAMEWORK_PATH
  python3 - "$FRAMEWORK_PATH" << 'PYEOF'
import struct, sys

path = sys.argv[1]

with open(path, 'rb') as f:
    data = bytearray(f.read())

magic = struct.unpack('<I', data[0:4])[0]

if magic == 0xBEBAFECA:
    nfat = struct.unpack('>I', data[4:8])[0]
    idx = 8
    for _ in range(nfat):
        cpu_type = struct.unpack('>I', data[idx:idx+4])[0]
        arch_offset = struct.unpack('>I', data[idx+8:idx+12])[0]
        arch_size = struct.unpack('>I', data[idx+12:idx+16])[0]
        if cpu_type == 0x100000c:  # ARM64
            slice_data = data[arch_offset:arch_offset+arch_size]
            ncmds = struct.unpack('<I', slice_data[16:20])[0]
            cmd_offset = 32
            for _ in range(ncmds):
                cmd = struct.unpack('<I', slice_data[cmd_offset:cmd_offset+4])[0]
                cmdsize = struct.unpack('<I', slice_data[cmd_offset+4:cmd_offset+8])[0]
                if cmd == 0x32:
                    pl_off = cmd_offset + 8
                    platform = struct.unpack('<I', slice_data[pl_off:pl_off+4])[0]
                    if platform == 7:
                        slice_data[pl_off:pl_off+4] = struct.pack('<I', 2)
                        data[arch_offset:arch_offset+arch_size] = slice_data
                        with open(path, 'wb') as f:
                            f.write(data)
                        print("Patched successfully")
                        sys.exit(0)
                cmd_offset += cmdsize
        idx += 20
PYEOF
  echo "Patch complete"
else
  echo "objective_c.framework already targets IOS, no patch needed"
fi
