import 'package:flutter/material.dart';
import 'package:pahing_app/widgets/pahing_logo.dart';

// This is a helper screen to screenshot the icon
// Run the app, navigate to this screen, and take a screenshot
class IconGeneratorScreen extends StatelessWidget {
  const IconGeneratorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Container(
          width: 1024,
          height: 1024,
          color: Colors.white,
          child: const PahingAppLogo(size: 1024),
        ),
      ),
    );
  }
}
