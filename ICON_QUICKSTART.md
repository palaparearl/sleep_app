# Quick Start: Set Up PahingApp Icon

## 🚀 Fast Setup (3 steps)

### 1. Generate Icon
```bash
open generate_icon.html
```
Wait for download, then:
```bash
mv ~/Downloads/app_icon.png assets/images/
```

### 2. Install & Generate
```bash
flutter pub get
flutter pub run flutter_launcher_icons
```

### 3. Run App
```bash
flutter run --dart-define-from-file=.env
```

Done! Your app now has a custom icon with a purple moon and stars design.

---

**Need help?** See `ICON_SETUP.md` for detailed instructions.
