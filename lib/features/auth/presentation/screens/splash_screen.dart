import 'package:material_ui/material_ui.dart';

import '../../../../core/brand/brand_logo.dart';

/// Shown while the app looks for the session of the last run.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            spacing: 32,
            children: [BrandLockup(markSize: 96), CircularProgressIndicator()],
          ),
        ),
      ),
    ),
  );
}
