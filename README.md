# mobile-adb-automations

A collection of ADB-based automation scripts for Android apps on Mac — tap scripting, bulk exports, and device workflows without root or app-level access.

---

## Scripts

| Script | Description |
|---|---|
| `cashbook_export.sh` | Bulk export all cashbooks from the CashBook Android app as PDFs |

---

## Prerequisites

### 1. Mac Setup

Install Homebrew (if not already installed):
```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Install ADB via Homebrew:
```bash
brew install android-platform-tools
```

Verify ADB is installed:
```bash
adb version
```

---

### 2. Android Phone Setup

**Enable Developer Options:**
1. Go to **Settings → About Phone**
2. Tap **Build Number** 7 times
3. You'll see _"You are now a developer"_

**Enable USB Debugging:**
1. Go to **Settings → Developer Options**
2. Toggle **USB Debugging** ON

**Connect via USB:**
1. Plug your phone into your Mac via USB cable
2. On your phone, tap **Allow** when prompted to allow USB debugging
3. Verify connection:
```bash
adb devices
```
You should see your device ID listed like:
```
List of devices attached
d2d8a455    device
```

---

## cashbook_export.sh

Automates bulk export of all cashbooks from the **CashBook** Android app as PDF reports. Loops through every cashbook, selects "All" time range, downloads a detailed PDF report, and saves it to your Mac.

### Tested On
- **Phone:** Android (1080x2400 resolution)
- **App:** CashBook — Money Manager
- **Mac OS:** macOS with ADB via Homebrew

### Folder Structure After Export
```
~/Desktop/CashBook_Exports/
├── book_1/
│   └── 1_Cashbook-Detailed-....pdf
├── book_2/
│   └── 2_Cashbook-Detailed-....pdf
├── book_3/
│   └── 3_Cashbook-Detailed-....pdf
└── ...
```

### Setup

**Step 1 — Download the script:**
```bash
curl -o ~/Desktop/cashbook_export.sh https://raw.githubusercontent.com/YOUR_USERNAME/mobile-adb-automations/main/cashbook_export.sh
```

Or create it directly:
```bash
python3 << 'EOF'
script = open('cashbook_export.sh').read()
import os
path = os.path.expanduser("~/Desktop/cashbook_export.sh")
with open(path, "w") as f:
    f.write(script)
os.chmod(path, 0o755)
print("Done!")
EOF
```

**Step 2 — Make it executable:**
```bash
chmod +x ~/Desktop/cashbook_export.sh
```

**Step 3 — Update the total number of cashbooks:**

Open the script and change `TOTAL_BOOKS` to match your actual count:
```bash
sed -i '' 's/TOTAL_BOOKS=76/TOTAL_BOOKS=YOUR_NUMBER/' ~/Desktop/cashbook_export.sh
```

### Running the Script

**Step 1 — Connect your phone via USB and verify:**
```bash
adb devices
```

**Step 2 — Open the CashBook app on your phone**
- Navigate to any cashbook home screen
- Keep the screen ON and unlocked

**Step 3 — Run the script:**
```bash
bash ~/Desktop/cashbook_export.sh
```

**Step 4 — Wait for completion**
- Each book takes ~15 seconds
- 76 books ≈ 20 minutes
- Do not touch your phone while it runs

**Step 5 — Open the exports folder:**
```bash
open ~/Desktop/CashBook_Exports/
```

---

## Screen Coordinates Reference

These coordinates are calibrated for a **1080x2400** screen resolution. If your phone has a different resolution, adjust accordingly.

| Element | X | Y |
|---|---|---|
| Account dropdown | 350 | 140 |
| Reports tab | 834 | 397 |
| Calendar icon | 111 | 580 |
| Select All | 95 | 1145 |
| Download Report button | 540 | 2150 |
| Book 1 in dropdown | 540 | 618 |
| Book 2 in dropdown | 540 | 775 |
| Book 3 in dropdown | 540 | 932 |
| Book 4 in dropdown | 540 | 1089 |
| Book 5 in dropdown | 540 | 1246 |

### Finding Coordinates for Your Screen

Take a screenshot from your phone via ADB:
```bash
adb shell screencap -p /sdcard/s.png && adb pull /sdcard/s.png ~/Desktop/screen.png && open ~/Desktop/screen.png
```

Check your screen resolution:
```bash
adb shell wm size
```

---

## Troubleshooting

| Issue | Fix |
|---|---|
| `adb devices` shows nothing | Re-plug USB, tap Allow on phone, check USB Debugging is ON |
| Script taps wrong spots | Your screen resolution differs — recalibrate coordinates using the screenshot method above |
| PDF not being saved | Check `/sdcard/Download/` on phone: `adb shell ls /sdcard/Download/` |
| App closes during script | A tap is hitting outside the app — take a screenshot at that step and recalibrate |
| Same book downloaded repeatedly | Dropdown scroll needs adjustment for books beyond position 5 |

---

## Adding New Scripts

To add a new automation:
1. Create a new `.sh` file in the repo
2. Follow the same structure — ADB tap coordinates at top, functions below
3. Update this README with the new script in the Scripts table

---

## Contributing

Pull requests welcome. Please test on your device and include:
- Phone model and Android version
- Screen resolution (`adb shell wm size`)
- App name and version

---

## License

MIT
