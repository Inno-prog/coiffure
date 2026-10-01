import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'models/models.dart';
import 'models/local_models.dart';
import 'providers/app_provider.dart';
import 'services/local_database_service.dart';
import 'screens/home_screen.dart';
import 'screens/client/client_dashboard.dart';
import 'screens/barber/barber_dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local storage
  final appDocDir = await getApplicationDocumentsDirectory();
  await Hive.initFlutter(appDocDir.path);
  
  // Register Hive adapters
  Hive.registerAdapter(LocalUserAdapter());
  Hive.registerAdapter(LocalHaircutStyleAdapter());
  Hive.registerAdapter(LocalTimeSlotAdapter());
  Hive.registerAdapter(LocalAppointmentAdapter());
  Hive.registerAdapter(LocalNotificationAdapter());

  // Initialize local database
  await LocalDatabaseService().initialize();

  // Initialize Supabase (will work when online)
  try {
    await Supabase.initialize(
      url: 'https://hhxhgbmgnplawylxjira.supabase.co',
      publishableKey: 'sb_publishable_BhXXQXw1nPueWu5xVKw-Iw_x6XVGuc0',
    );
  } catch (e) {
    print('Supabase initialization failed (offline mode): $e');
  }

  // Pas d'API de paiement mobile pour le moment : la réservation se fait
  // sans paiement et le règlement se fait en espèces sur place.

  await initializeDateFormatting('fr_FR', null);

  runApp(const CoiffProApp());
}

class CoiffProApp extends StatelessWidget {
  const CoiffProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AppProvider(),
      child: MaterialApp(
        title: 'QCut',
        debugShowCheckedModeBanner: false,
        locale: const Locale('fr', 'FR'),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('fr', 'FR'),
          Locale('en', 'US'),
        ],
        theme: ThemeData(
          primaryColor: kPrimaryColor,
          scaffoldBackgroundColor: kBgColor,
          colorScheme: ColorScheme.fromSeed(
            seedColor: kPrimaryColor,
            brightness: Brightness.light,
          ).copyWith(
            surface: kCardColor,
            onSurface: kTextPrimaryColor,
            primary: kPrimaryColor,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: kPrimaryColor,
            foregroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
          ),
          dialogTheme: const DialogThemeData(
            backgroundColor: kCardColor,
            surfaceTintColor: Colors.transparent,
          ),
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: kPrimaryColor,
            selectedItemColor: Colors.white,
            unselectedItemColor: Color(0x99FFFFFF),
          ),
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        home: const RootNavigator(),
      ),
    );
  }
}

class RootNavigator extends StatefulWidget {
  const RootNavigator({super.key});

  @override
  State<RootNavigator> createState() => _RootNavigatorState();
}

class _RootNavigatorState extends State<RootNavigator> {
  bool _didInit = false;
  String? _initError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInit) return;

    _didInit = true;
    // Initialise Supabase/chargement user au démarrage.
    Future.microtask(() async {
      if (!mounted) return;
      try {
        await context.read<AppProvider>().initialize();
      } catch (e, stack) {
        print('AppProvider.initialize() error: $e');
        print('Stack trace: $stack');
        if (mounted) {
          setState(() {
            _initError = e.toString();
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_initError != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Erreur d\'initialisation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(_initError!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _initError = null;
                    _didInit = false;
                  });
                  didChangeDependencies();
                },
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        if (!provider.isAuthenticated) {
          return const HomeScreen();
        }

        if (provider.isBarber) {
          return const BarberDashboard();
        } else {
          return const ClientDashboard();
        }
      },
    );
  }
}
