import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dbzile/core/session/session.dart';
import 'features/splash/presentation/pages/splash_page.dart';
import 'package:dbzile/utils/onesignal_service.dart';
import 'package:dbzile/utils/translation_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await userSession.init();

  // Initialize OneSignal service
  await OneSignalService().init();

  // Initialize Translation service
  await TranslationService().init();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    TranslationService().languageNotifier.addListener(_onLanguageChanged);
  }

  @override
  void dispose() {
    TranslationService().languageNotifier.removeListener(_onLanguageChanged);
    super.dispose();
  }

  void _onLanguageChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _rebuildAllElements(context as Element);
      }
    });
  }

  void _rebuildAllElements(Element element) {
    try {
      element.markNeedsBuild();
    } catch (_) {}
    try {
      element.visitChildren(_rebuildAllElements);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: TranslationService().languageNotifier,
      builder: (context, langCode, child) {
        return MaterialApp(
          title: 'Dbzile',
          debugShowCheckedModeBanner: false,
          locale: Locale(langCode),
          supportedLocales: const [
            Locale('en'),
            Locale('ar'),
            Locale('hi'),
            Locale('es'),
            Locale('fr'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
            textTheme: GoogleFonts.plusJakartaSansTextTheme(),
            fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
            scaffoldBackgroundColor: const Color(0xFFF8F9FB),
          ),
          home: const SplashPage(),
        );
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
