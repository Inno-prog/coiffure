import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:om_sdk/om_sdk.dart';
import 'models/models.dart';
import 'providers/app_provider.dart';
import 'screens/home_screen.dart';
import 'screens/client/client_dashboard.dart';
import 'screens/barber/barber_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  OMConfig.init(
    clientIdParam: '',
    clientSecretParam: '',
    merchantKeyParam: '',
    callbackUrlParam: '',
    sandbox: true,
  );
  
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
        title: 'CoiffPro',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: kPrimaryColor,
          colorScheme: ColorScheme.fromSeed(
            seedColor: kGoldColor,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        home: const RootNavigator(),
      ),
    );
  }
}

class RootNavigator extends StatelessWidget {
  const RootNavigator({super.key});

  @override
  Widget build(BuildContext context) {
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