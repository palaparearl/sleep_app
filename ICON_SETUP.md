# PahingApp Icon Setup Guide

## Step 1: Generate the Icon Image

Open `generate_icon.html` in your web browser:
```bash
open generate_icon.html
```

The icon will automatically download as `app_icon.png`. Move it to the assets folder:
```bash
mv ~/Downloads/app_icon.png assets/images/app_icon.png
```

## Step 2: Install Dependencies

```bash
flutter pub get
```

## Step 3: Generate App Icons

Run the flutter_launcher_icons package:
```bash
flutter pub run flutter_launcher_icons
```

This will automatically generate icons for:
- ✅ Android (all densities)
- ✅ iOS (all sizes)
- ✅ Web

## Step 4: Verify Icons

### Android
Check: `android/app/src/main/res/mipmap-*/ic_launcher.png`

### iOS  
Check: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

### Web
Check: `web/icons/Icon-*.png`

## Step 5: Rebuild Your App

```bash
# For Android
flutter build apk --release --dart-define-from-file=.env

# For iOS
flutter build ios --release --dart-define-from-file=.env

# For development
flutter run --dart-define-from-file=.env
```

## Icon Design

The PahingApp icon features:
- **Purple background** (#5E35B1) - Calm, restful sleep
- **White crescent moon** - Primary sleep symbol
- **Golden stars** (#FFD54F) - Night sky
- **"Zzz" symbols** - Sleep indicator with fade effect

## Troubleshooting

### Icon not showing on Android
1. Uninstall the app completely
2. Rebuild and reinstall
3. Clear app cache

### Icon not showing on iOS
1. Clean build folder: `flutter clean`
2. Delete derived data in Xcode
3. Rebuild

### Need different icon sizes?
Edit `pubspec.yaml` and adjust the `flutter_launcher_icons` configuration.

## Manual Icon Generation (Alternative)

If the HTML method doesn't work, you can:

1. Use an online tool like https://www.canva.com or https://www.figma.com
2. Create a 1024x1024 image with the design:
   - Purple circle background (#5E35B1)
   - White crescent moon
   - Yellow stars (#FFD54F)
   - "Zzz" text in light purple
3. Save as `app_icon.png` in `assets/images/`
4. Run `flutter pub run flutter_launcher_icons`
