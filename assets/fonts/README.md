# Inter Font Files Required

This directory should contain the Inter font family files:

## Required Files:
- `Inter-Regular.ttf`
- `Inter-Medium.ttf`
- `Inter-SemiBold.ttf`
- `Inter-Bold.ttf`

## Download Instructions:

### Option 1: Google Fonts (Recommended)
1. Visit: https://fonts.google.com/specimen/Inter
2. Click "Download family"
3. Extract the ZIP file
4. Copy the required TTF files to this directory

### Option 2: GitHub
1. Visit: https://github.com/rsms/inter/releases
2. Download the latest release
3. Extract and copy TTF files to this directory

### Option 3: Quick Fix (Temporary)
If you want to run the app immediately without fonts:
1. Open `pubspec.yaml`
2. Comment out the entire `fonts:` section
3. The app will use system default fonts

## File Structure:
```
assets/fonts/
├── Inter-Regular.ttf
├── Inter-Medium.ttf
├── Inter-SemiBold.ttf
└── Inter-Bold.ttf
```

After adding fonts, run:
```bash
flutter pub get
flutter run
```
