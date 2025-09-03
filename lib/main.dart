import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:sensor_guard/screens/home_screen.dart';
import 'package:sensor_guard/services/firebase_service.dart';
import 'package:sensor_guard/services/notification_service.dart';
import 'package:sensor_guard/services/background_service.dart';
import 'package:sensor_guard/services/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService().init();
  await BackgroundService().initialize();

  runApp(SensorGuardApp());
}

class SensorGuardApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FirebaseService()),
        Provider(create: (_) => NotificationService()),
      ],
      child: MaterialApp(
        title: 'SensorGuard',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          fontFamily: 'Roboto',
        ),
        home: HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
