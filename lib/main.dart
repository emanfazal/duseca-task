import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Framework and Architecture Core Imports
import 'core/deep_link/deeplink.dart';
import 'core/di/injection.dart';
import 'core/providers/app_providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/appcolors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from .env BEFORE anything tries to read them
  await dotenv.load(fileName: ".env");

  // Initialize Supabase using the loaded env values
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  // Register dependencies (synchronous) before anything resolves them
  // This must come AFTER Supabase.initialize() since the DI module reads
  // Supabase.instance.client — see core/supabase/supabase_client_provider.dart
  configureDependencies();

  getIt<DeepLinkService>().init();
  // Non-blocking async background tasks go here to ensure fast app launch
  // Example: unawaited(getIt<AppSettingsProvider>().loadSettings());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812), // Matching the design dimensions from image_0759a6.png
      minTextAdapt: true,
      splitScreenMode: true,
      ensureScreenSize: true, // Prevents 0-size initialization layout issues
      builder: (context, child) {
        return const ProviderApp();
      },
    );
  }
}

class ProviderApp extends StatefulWidget {
  const ProviderApp({super.key});

  @override
  State<ProviderApp> createState() => _ProviderAppState();
}

class _ProviderAppState extends State<ProviderApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    // Register observer to watch for app lifecycle state changes
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // When the app comes back to the foreground (e.g. from backgrounding or system overlays)
    if (state == AppLifecycleState.resumed) {
      // Small delay to allow the OS to report correct window dimensions
      Timer(const Duration(milliseconds: 200), () {
        if (mounted) {
          // Force ScreenUtil to re-calculate its scale factor based on the actual window metrics
          ScreenUtil.configure(
            data: MediaQueryData.fromView(View.of(context)),
            designSize: const Size(375, 812),
          );
          // Trigger a clean state rebuild to apply corrected sizes across layout structures
          setState(() {});
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: AppProviders.providers,
      child: MaterialApp.router(
        title: 'Ask Asap',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.light,
        theme: ThemeData(
          scaffoldBackgroundColor: AppColors.white,
          useMaterial3: true,
        ),
        routerConfig: AppRouter.router,
        // Globally prevent system font scaling from breaking responsive layouts
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.noScaling,
            ),
            child: child!,
          );
        },
      ),
    );
  }
}