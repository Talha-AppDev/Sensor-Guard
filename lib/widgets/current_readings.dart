import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sensor_guard/services/firebase_service.dart';

class CurrentReadings extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final sensorData = context.watch<FirebaseService>().currentData;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Current Readings',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildReadingCard(
                'Temperature',
                sensorData?.temperature ?? 0.0,
                '°C',
                Icons.thermostat,
                Colors.red,
              ),
              _buildReadingCard(
                'Humidity',
                sensorData?.humidity ?? 0.0,
                '%',
                Icons.water_drop,
                Colors.blue,
              ),
            ],
          ),
          SizedBox(height: 20),
          Text(
            'Last updated: ${sensorData != null ? _formatTime(sensorData.timestamp) : 'N/A'}',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildReadingCard(
    String title,
    double value,
    String unit,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: 150,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 40),
          SizedBox(height: 10),
          Text(title, style: TextStyle(color: Colors.white, fontSize: 16)),
          SizedBox(height: 10),
          Text(
            '${value.toStringAsFixed(1)}$unit',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';
  }
}
