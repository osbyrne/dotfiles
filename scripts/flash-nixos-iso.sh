set -euo pipefail

# Flash a local NixOS installer ISO to a removable USB drive on macOS or Linux.
# Usage:
#   flash-nixos-iso <target-disk> [iso-path]
# Example (macOS):
#   nix run .#flash-nixos-iso -- /dev/disk4
# Example (Linux):
#   nix run .#flash-nixos-iso -- /dev/sdb /path/to/nixos.iso

if [ "${1:-}" = "" ] || [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  echo "Usage: flash-nixos-iso <target-disk> [iso-path]"
  echo ""
  echo "If [iso-path] is omitted, the newest ~/Downloads/nixos-*.iso is selected."
  if [ "$(uname -s)" = "Darwin" ]; then
    echo ""
    echo "External disks currently attached:"
    diskutil list external || true
  fi
  exit 1
fi

TARGET_DISK="$1"
ISO_PATH="${2:-}"

if [ -z "$ISO_PATH" ]; then
  ISO_PATH="$(find "$HOME/Downloads" -maxdepth 1 -type f -name 'nixos-*.iso' -print0 2>/dev/null | xargs -0 ls -t 2>/dev/null | head -n 1 || true)"
fi

if [ -z "$ISO_PATH" ] || [ ! -f "$ISO_PATH" ]; then
  echo "Error: NixOS ISO not found. Pass an explicit path or place nixos-*.iso in ~/Downloads." >&2
  exit 1
fi

echo "ISO:    $ISO_PATH"
echo "Target: $TARGET_DISK"
echo ""

OS="$(uname -s)"
if [ "$OS" = "Darwin" ]; then
  diskutil info "$TARGET_DISK"
  echo ""
  read -r -p "ALL DATA on $TARGET_DISK will be erased. Type 'YES' to continue: " CONFIRM
  if [ "$CONFIRM" != "YES" ]; then
    echo "Aborted."
    exit 1
  fi

  RAW_DISK="${TARGET_DISK/\/dev\/disk/\/dev\/rdisk}"
  diskutil unmountDisk "$TARGET_DISK"
  sudo dd if="$ISO_PATH" of="$RAW_DISK" bs=4m status=progress
  sync
  diskutil eject "$TARGET_DISK"
  echo "Done! You can now unplug the USB drive and boot the Linux laptop from it."
else
  lsblk -o NAME,SIZE,MODEL,TRAN,MOUNTPOINTS "$TARGET_DISK"
  echo ""
  read -r -p "ALL DATA on $TARGET_DISK will be erased. Type 'YES' to continue: " CONFIRM
  if [ "$CONFIRM" != "YES" ]; then
    echo "Aborted."
    exit 1
  fi

  sudo dd if="$ISO_PATH" of="$TARGET_DISK" bs=4M status=progress oflag=sync
  sync
  echo "Done! You can now unplug the USB drive and boot the Linux laptop from it."
fi
