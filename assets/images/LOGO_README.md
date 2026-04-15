# PahingApp Logo

## Design Concept
The PahingApp logo features:
- **Purple background circle** (#5E35B1) - Represents calm and restful sleep
- **White crescent moon** - Primary sleep symbol
- **Golden stars** (#FFD54F) - Night sky elements
- **"Zzz" symbols** - Universal sleep indicator with fading opacity

## Usage in Flutter

### Basic Usage
```dart
import 'package:pahing_app/widgets/widgets.dart';

// Simple logo
PahingAppLogo(size: 120)

// Logo with text
PahingAppLogo(
  size: 120,
  showText: true,
)
```

### Examples

#### In AppBar
```dart
AppBar(
  title: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      PahingAppLogo(size: 32),
      const SizedBox(width: 8),
      const Text('PahingApp'),
    ],
  ),
)
```

#### As Splash Screen
```dart
Center(
  child: PahingAppLogo(
    size: 200,
    showText: true,
  ),
)
```

#### In Drawer Header
```dart
DrawerHeader(
  decoration: BoxDecoration(
    color: Color(0xFF5E35B1),
  ),
  child: PahingAppLogo(
    size: 80,
    showText: true,
  ),
)
```

## Color Palette
- **Primary Purple**: `#5E35B1` (Deep Purple 700)
- **Light Purple**: `#B39DDB` (Deep Purple 200)
- **Star Gold**: `#FFD54F` (Amber 300)
- **Moon White**: `#FFFFFF`

## Files
- `lib/widgets/pahing_logo.dart` - Flutter widget implementation
- `assets/images/logo.svg` - SVG version for web/design

## Generating PNG Icons

To generate PNG icons for Android/iOS, you can:

1. **Use an online converter**: Upload `assets/images/logo.svg` to https://cloudconvert.com/svg-to-png

2. **Use Flutter launcher icons package**:
   ```yaml
   dev_dependencies:
     flutter_launcher_icons: ^0.13.1
   
   flutter_launcher_icons:
     android: true
     ios: true
     image_path: "assets/images/logo.png"
   ```
   
   Then run: `flutter pub run flutter_launcher_icons`

3. **Manual sizes needed**:
   - Android: 192x192, 512x512
   - iOS: 1024x1024
   - Web: 192x192, 512x512

## License
This logo is part of the PahingApp project.
