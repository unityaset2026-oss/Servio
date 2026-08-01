#!/bin/bash
set -euo pipefail

FRAMEWORK_PATH="${TARGET_BUILD_DIR}/${FRAMEWORKS_FOLDER_PATH}/objective_c.framework/objective_c"

if [ ! -f "$FRAMEWORK_PATH" ]; then
  echo "objective_c.framework not found, skipping patch"
  exit 0
fi

PLATFORM=$(xcrun vtool -show-build "$FRAMEWORK_PATH" 2>/dev/null | grep platform | awk '{print $2}')

if [[ "${SDK_NAME:-}" == iphonesimulator* || "${EFFECTIVE_PLATFORM_NAME:-}" == "-iphonesimulator" ]]; then
  TARGET_PLATFORM_NAME="IOSSIMULATOR"
  TARGET_PLATFORM_CODE=7
else
  TARGET_PLATFORM_NAME="IOS"
  TARGET_PLATFORM_CODE=2
fi

if [ "$PLATFORM" != "$TARGET_PLATFORM_NAME" ]; then
  echo "Patching objective_c.framework platform from $PLATFORM to $TARGET_PLATFORM_NAME"
  python3 - "$FRAMEWORK_PATH" "$TARGET_PLATFORM_CODE" << 'PYEOF'
import struct, sys

path = sys.argv[1]
target_platform = int(sys.argv[2])

with open(path, 'rb') as f:
    data = bytearray(f.read())

def patch_macho(offset, size):
    slice_data = data[offset:offset+size]
    if len(slice_data) < 32:
        return False
    magic = struct.unpack('<I', slice_data[0:4])[0]
    if magic != 0xFEEDFACF:
        return False
    ncmds = struct.unpack('<I', slice_data[16:20])[0]
    cmd_offset = 32
    patched = False
    for _ in range(ncmds):
        if cmd_offset + 8 > len(slice_data):
            break
        cmd = struct.unpack('<I', slice_data[cmd_offset:cmd_offset+4])[0]
        cmdsize = struct.unpack('<I', slice_data[cmd_offset+4:cmd_offset+8])[0]
        if cmd == 0x32 and cmd_offset + 12 <= len(slice_data):
            pl_off = cmd_offset + 8
            current_platform = struct.unpack('<I', slice_data[pl_off:pl_off+4])[0]
            if current_platform != target_platform:
                slice_data[pl_off:pl_off+4] = struct.pack('<I', target_platform)
                patched = True
        if cmdsize <= 0:
            break
        cmd_offset += cmdsize
    if patched:
        data[offset:offset+size] = slice_data
    return patched

magic_be = struct.unpack('>I', data[0:4])[0]
magic_le = struct.unpack('<I', data[0:4])[0]
patched_any = False

if magic_be == 0xCAFEBABE:
    nfat = struct.unpack('>I', data[4:8])[0]
    idx = 8
    for _ in range(nfat):
        arch_offset = struct.unpack('>I', data[idx+8:idx+12])[0]
        arch_size = struct.unpack('>I', data[idx+12:idx+16])[0]
        patched_any = patch_macho(arch_offset, arch_size) or patched_any
        idx += 20
elif magic_le == 0xFEEDFACF:
    patched_any = patch_macho(0, len(data))

if patched_any:
    with open(path, 'wb') as f:
        f.write(data)
    print("Patched successfully")
else:
    print("No patch needed")
PYEOF
  echo "Patch complete"
else
  echo "objective_c.framework already targets $TARGET_PLATFORM_NAME, no patch needed"
fi
