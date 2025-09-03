import 'package:workmanager/workmanager.dart';
import 'package:sensor_guard/services/notification_service.dart';

class BackgroundService {
  static void callbackDispatcher() {
    Workmanager().executeTask((task, inputData) async {
      try {
        // In a real implementation, you would get the current data from Firebase
        // For this example, we'll simulate data
        final notificationService = NotificationService();

        // Simulate temperature alert
        final randomTemp =
            25 + (DateTime.now().second % 20); // Random temp between 25-45
        if (randomTemp > 30) {
          await notificationService.showAlertNotification(
            'Temperature Alert',
            'Temperature is ${randomTemp.toStringAsFixed(1)}°C, which exceeds the threshold of 30°C',
          );
        }

        // Simulate humidity alert
        final randomHumidity =
            50 + (DateTime.now().second % 40); // Random humidity between 50-90
        if (randomHumidity > 70) {
          await notificationService.showAlertNotification(
            'Humidity Alert',
            'Humidity is ${randomHumidity.toStringAsFixed(1)}%, which exceeds the threshold of 70%',
          );
        }

        return Future.value(true);
      } catch (e) {
        return Future.value(false);
      }
    });
  }

  Future<void> initialize() async {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
    await Workmanager().registerPeriodicTask(
      'sensor-check',
      'sensorCheckTask',
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }
}
