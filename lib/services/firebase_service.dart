import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SensorData {
  final double temperature;
  final double humidity;
  final DateTime timestamp;

  SensorData({
    required this.temperature,
    required this.humidity,
    required this.timestamp,
  });

  factory SensorData.fromMap(Map<dynamic, dynamic> map) {
    return SensorData(
      temperature: map['temperature']?.toDouble() ?? 0.0,
      humidity: map['humidity']?.toDouble() ?? 0.0,
      timestamp: DateTime.fromMillisecondsSinceEpoch(
          map['timestamp'] ?? DateTime.now().millisecondsSinceEpoch),
    );
  }
}

class AlertEvent {
  final String type;
  final double value;
  final double threshold;
  final DateTime timestamp;

  AlertEvent({
    required this.type,
    required this.value,
    required this.threshold,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'value': value,
      'threshold': threshold,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  factory AlertEvent.fromMap(Map<String, dynamic> map) {
    return AlertEvent(
      type: map['type'] ?? '',
      value: map['value']?.toDouble() ?? 0.0,
      threshold: map['threshold']?.toDouble() ?? 0.0,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
    );
  }
}

class FirebaseService with ChangeNotifier {
  final DatabaseReference _databaseRef =
      FirebaseDatabase.instance.ref('sensor_data');
  final CollectionReference _alertEventsRef =
      FirebaseFirestore.instance.collection('alert_events');

  SensorData? _currentData;
  double _tempThreshold = 30.0;
  double _humidityThreshold = 70.0;

  SensorData? get currentData => _currentData;
  double get tempThreshold => _tempThreshold;
  double get humidityThreshold => _humidityThreshold;

  FirebaseService() {
    _setupRealtimeListener();
    _loadThresholds();
  }

  void _setupRealtimeListener() {
    _databaseRef.onValue.listen((DatabaseEvent event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null) {
        _currentData = SensorData.fromMap(data);
        notifyListeners();
      }
    });
  }

  Future<void> _loadThresholds() async {
    final prefs = await SharedPreferences.getInstance();
    _tempThreshold = prefs.getDouble('tempThreshold') ?? 30.0;
    _humidityThreshold = prefs.getDouble('humidityThreshold') ?? 70.0;
    notifyListeners();
  }

  Future<void> saveThresholds(double temp, double humidity) async {
    _tempThreshold = temp;
    _humidityThreshold = humidity;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('tempThreshold', temp);
    await prefs.setDouble('humidityThreshold', humidity);

    notifyListeners();
  }

  Future<void> logAlertEvent(
      String type, double value, double threshold) async {
    final event = AlertEvent(
      type: type,
      value: value,
      threshold: threshold,
      timestamp: DateTime.now(),
    );

    await _alertEventsRef.add(event.toMap());
  }

  Stream<QuerySnapshot> getAlertEvents(DateTime start, DateTime end) {
    return _alertEventsRef
        .where('timestamp',
            isGreaterThanOrEqualTo: start.millisecondsSinceEpoch)
        .where('timestamp', isLessThanOrEqualTo: end.millisecondsSinceEpoch)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<List<AlertEvent>> getAlertEventsForDateRange(
      DateTime start, DateTime end) async {
    final querySnapshot = await _alertEventsRef
        .where('timestamp',
            isGreaterThanOrEqualTo: start.millisecondsSinceEpoch)
        .where('timestamp', isLessThanOrEqualTo: end.millisecondsSinceEpoch)
        .orderBy('timestamp', descending: true)
        .get();

    return querySnapshot.docs.map((doc) {
      return AlertEvent.fromMap(doc.data() as Map<String, dynamic>);
    }).toList();
  }
}
