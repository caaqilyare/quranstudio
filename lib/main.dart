import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'studio_controller.dart';
import 'studio_screen.dart';
import 'widgets/studio_controls.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: StudioPalette.bg,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const QuranStudioApp());
}

class QuranStudioApp extends StatelessWidget {
  const QuranStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quran Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: StudioPalette.bg,
        colorScheme: const ColorScheme.dark(
          primary: StudioPalette.accentBright,
          secondary: StudioPalette.gold,
          surface: StudioPalette.panel,
        ),
        fontFamily: 'Lato',
        splashFactory: InkSparkle.splashFactory,
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: StudioPalette.accentBright,
          selectionColor: Color(0x55E11D48),
          selectionHandleColor: StudioPalette.accentBright,
        ),
      ),
      home: const StudioBootstrap(),
    );
  }
}

class StudioBootstrap extends StatefulWidget {
  const StudioBootstrap({super.key});

  @override
  State<StudioBootstrap> createState() => _StudioBootstrapState();
}

class _StudioBootstrapState extends State<StudioBootstrap> {
  final StudioController _controller = StudioController();

  @override
  Widget build(BuildContext context) {
    return StudioScreen(controller: _controller);
  }
}
