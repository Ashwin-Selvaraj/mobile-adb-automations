rm ~/Desktop/cashbook_export.sh
python3 << 'EOF'
script = """#!/bin/bash
SAVE_DIR="$HOME/Desktop/CashBook_Exports"
DELAY=2
LONG_DELAY=6
TOTAL_BOOKS=76
mkdir -p "$SAVE_DIR"

DEVICE=$(adb devices | grep -v List | grep device | awk '{print $1}')
if [ -z "$DEVICE" ]; then echo "ERROR: No device"; exit 1; fi
echo "Device connected: $DEVICE"

tap() { adb shell input tap $1 $2; sleep $DELAY; }
back() { adb shell input keyevent 4; sleep 2; }

pull_latest_pdf() {
  local book_dir="$SAVE_DIR/book_$1"
  mkdir -p "$book_dir"
  echo "  Pulling latest PDF..."
  latest=$(adb shell ls -t /sdcard/Download/*.pdf 2>/dev/null | head -1 | tr -d '\\r')
  if [ -n "$latest" ]; then
    filename=$(basename "$latest")
    adb pull "$latest" "$book_dir/${1}_${filename}" 2>/dev/null
    echo "  Saved: ${1}_${filename}"
  else
    echo "  WARNING: No PDF found for book $1"
  fi
}

BOOK_Y=(0 618 775 932 1089 1246)
VISIBLE_BOOKS=5

open_and_select_book() {
  local target=$1
  echo "  Opening dropdown..."
  tap 350 140

  if [ $target -le $VISIBLE_BOOKS ]; then
    echo "  Tapping book $target at Y=${BOOK_Y[$target]}..."
    tap 540 ${BOOK_Y[$target]}
  else
    SCROLLS=$(( ($target - 1) / $VISIBLE_BOOKS ))
    echo "  Scrolling $SCROLLS time(s)..."
    for s in $(seq 1 $SCROLLS); do
      adb shell input swipe 540 1200 540 500 400
      sleep 1
    done
    SLOT=$(( (($target - 1) % $VISIBLE_BOOKS) + 1 ))
    echo "  Tapping slot $SLOT at Y=${BOOK_Y[$SLOT]}..."
    tap 540 ${BOOK_Y[$SLOT]}
  fi
  sleep 1
}

for i in $(seq 1 $TOTAL_BOOKS); do
  echo ""
  echo "========== Book $i of $TOTAL_BOOKS =========="

  # Step 1: Select book
  open_and_select_book $i

  # Step 2: Tap Reports tab
  echo "  [2] Tapping Reports tab..."
  tap 834 397
  sleep 2

  # Step 3: Tap Calendar icon
  echo "  [3] Tapping Calendar icon..."
  tap 111 580
  sleep 1

  # Step 4: Tap All
  echo "  [4] Selecting All..."
  tap 95 1145
  sleep 1

  # Step 5: Tap Download Report — PDF downloads immediately
  echo "  [5] Tapping Download Report..."
  tap 540 2150
  sleep $LONG_DELAY

  # Step 6: Dismiss open-with popup with back key
  echo "  [6] Dismissing popup..."
  back

  # Step 7: Pull PDF to Mac
  pull_latest_pdf $i

  echo "  Book $i complete!"
  sleep 1
done

echo ""
echo "ALL DONE! Files at: $SAVE_DIR"
"""
import os
path = os.path.expanduser("~/Desktop/cashbook_export.sh")
with open(path, "w") as f:
    f.write(script)
os.chmod(path, 0o755)
print("Script created!")
EOF
