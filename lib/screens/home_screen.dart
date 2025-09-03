import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sensor_guard/services/firebase_service.dart';
import 'package:sensor_guard/widgets/current_readings.dart';
import 'package:sensor_guard/widgets/threshold_slider.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('SensorGuard', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue[700],
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.history, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => HistoryScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.settings, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue[700]!, Colors.blue[500]!],
          ),
        ),
        child: Column(
          children: [
            Expanded(flex: 2, child: CurrentReadings()),
            Expanded(
              flex: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Threshold Settings',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    ThresholdSlider(
                      title: 'Temperature',
                      value: context.watch<FirebaseService>().tempThreshold,
                      min: 0,
                      max: 50,
                      unit: '°C',
                      onChanged: (value) {
                        context.read<FirebaseService>().saveThresholds(
                          value,
                          context.read<FirebaseService>().humidityThreshold,
                        );
                      },
                    ),
                    ThresholdSlider(
                      title: 'Humidity',
                      value: context.watch<FirebaseService>().humidityThreshold,
                      min: 0,
                      max: 100,
                      unit: '%',
                      onChanged: (value) {
                        context.read<FirebaseService>().saveThresholds(
                          context.read<FirebaseService>().tempThreshold,
                          value,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
