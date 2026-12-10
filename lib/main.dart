import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'screens/language_selection_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lock_screen.dart';
import 'services/localization_service.dart';

import 'widgets/bismillah_splash.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const ZakatCalculatorApp());
}

class ZakatCalculatorApp extends StatefulWidget {
  const ZakatCalculatorApp({super.key});

  @override
  State<ZakatCalculatorApp> createState() => _ZakatCalculatorAppState();
}

class _ZakatCalculatorAppState extends State<ZakatCalculatorApp>
    with WidgetsBindingObserver {
  late final AppProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = AppProvider();
    _provider.initialize();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _provider.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // On the web a hidden tab is a normal way to browse; locking there would
    // interrupt the user constantly. Phones still lock when backgrounded.
    if (kIsWeb) return;
    // Lock only when the app is truly backgrounded. Brief interruptions such
    // as the keyboard, a permission prompt or the notification shade must not
    // throw the user back to the PIN screen.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _provider.lock();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppProvider>.value(
      value: _provider,
      child: Consumer<AppProvider>(
        builder: (context, provider, child) {
          return MaterialApp(
            title: 'Zakat Calculator',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                  seedColor: Colors.teal, brightness: Brightness.light),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                  seedColor: Colors.teal, brightness: Brightness.dark),
            ),
            themeMode: provider.themeModePreference == 'dark'
                ? ThemeMode.dark
                : provider.themeModePreference == 'light'
                    ? ThemeMode.light
                    : ThemeMode.system,
            locale: provider.locale,
            supportedLocales: const [
              Locale('en'),
              Locale('ur'),
              Locale('ar'),
              Locale('hi'),
            ],
            localizationsDelegates: const [
              LocalizationService.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              final media = MediaQuery.of(context);
              final app = MediaQuery(
                data: media.copyWith(
                  textScaler: TextScaler.linear(provider.fontScale),
                ),
                child: child ?? const SizedBox.shrink(),
              );

              // The lock is drawn above the whole navigator so that a screen
              // the user opened before backgrounding cannot be seen or
              // interacted with while the app is locked.
              if (provider.hasPin && !provider.isUnlocked) {
                return Stack(
                  children: [
                    ExcludeSemantics(child: app),
                    const Positioned.fill(child: LockScreen()),
                  ],
                );
              }
              return app;
            },
            home: const AppStartupGateway(),
          );
        },
      ),
    );
  }
}

class AppStartupGateway extends StatefulWidget {
  const AppStartupGateway({super.key});

  @override
  State<AppStartupGateway> createState() => _AppStartupGatewayState();
}

class _AppStartupGatewayState extends State<AppStartupGateway> {
  bool _timerFinished = false;

  @override
  void initState() {
    super.initState();
    _startSplashTimer();
  }

  void _startSplashTimer() async {
    // Force a 2.5 second delay for the Bismillah screen
    await Future.delayed(const Duration(milliseconds: 2500));
    if (mounted) {
      setState(() {
        _timerFinished = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    // Only transition when BOTH the timer is done AND the provider is initialized
    if (_timerFinished && provider.isInitialized) {
      return provider.isFirstLaunchValue ?? true
          ? const LanguageSelectionScreen()
          : const HomeScreen();
    }

    // Otherwise, always show the Bismillah Splash
    return const BismillahSplash();
  }
}
