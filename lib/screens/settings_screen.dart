import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sensor_guard/widgets/threshold_slider.dart';
import 'package:sensor_guard/services/firebase_service.dart';

class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notification Settings',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Consumer<FirebaseService>(
              builder: (context, firebaseService, child) {
                return Column(
                  children: [
                    ThresholdSlider(
                      title: 'Temperature Threshold (°C)',
                      value: firebaseService.tempThreshold,
                      min: 0,
                      max: 50,
                      unit: '°C',
                      onChanged: (value) {
                        firebaseService.saveThresholds(
                          value,
                          firebaseService.humidityThreshold,
                        );
                      },
                    ),
                    ThresholdSlider(
                      title: 'Humidity Threshold (%)',
                      value: firebaseService.humidityThreshold,
                      min: 0,
                      max: 100,
                      unit: '%',
                      onChanged: (value) {
                        firebaseService.saveThresholds(
                          firebaseService.tempThreshold,
                          value,
                        );
                      },
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: 30),
            Text(
              'App Information',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            ListTile(title: Text('Version'), subtitle: Text('1.0.0')),
            ListTile(
              title: Text('Developed by'),
              subtitle: Text('SensorGuard Team'),
            ),
          ],
        ),
      ),
    );
  }
}
