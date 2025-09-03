import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sensor_guard/services/firebase_service.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatefulWidget {
  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime _selectedDate = DateTime.now();
  String _selectedRange = 'Today';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('History')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildDateSelector(),
            SizedBox(height: 20),
            Expanded(child: _buildHistoryChart()),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        DropdownButton<String>(
          value: _selectedRange,
          items: ['Today', 'Yesterday', 'Custom'].map((String value) {
            return DropdownMenuItem<String>(value: value, child: Text(value));
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              _selectedRange = newValue!;
              if (_selectedRange == 'Today') {
                _selectedDate = DateTime.now();
              } else if (_selectedRange == 'Yesterday') {
                _selectedDate = DateTime.now().subtract(Duration(days: 1));
              }
            });
          },
        ),
        if (_selectedRange == 'Custom')
          ElevatedButton(
            onPressed: () => _selectDate(context),
            child: Text(DateFormat('yyyy-MM-dd').format(_selectedDate)),
          ),
      ],
    );
  }

  Widget _buildHistoryChart() {
    DateTime startDate, endDate;

    if (_selectedRange == 'Today' || _selectedRange == 'Custom') {
      startDate = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
      );
      endDate = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        23,
        59,
        59,
      );
    } else {
      startDate = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
      );
      endDate = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        23,
        59,
        59,
      );
    }

    return FutureBuilder<List<AlertEvent>>(
      future: Provider.of<FirebaseService>(
        context,
        listen: false,
      ).getAlertEventsForDateRange(startDate, endDate),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text('No data available'));
        }

        final events = snapshot.data!;
        final tempEvents = events
            .where((e) => e.type == 'temperature')
            .toList();
        final humidityEvents = events
            .where((e) => e.type == 'humidity')
            .toList();

        return SfCartesianChart(
          title: ChartTitle(text: 'Sensor Events History'),
          legend: Legend(isVisible: true),
          primaryXAxis: DateTimeAxis(title: AxisTitle(text: 'Time')),
          primaryYAxis: NumericAxis(title: AxisTitle(text: 'Value')),
          series: <CartesianSeries>[
            LineSeries<AlertEvent, DateTime>(
              dataSource: tempEvents,
              xValueMapper: (AlertEvent event, _) => event.timestamp,
              yValueMapper: (AlertEvent event, _) => event.value,
              name: 'Temperature',
              color: Colors.red,
            ),
            LineSeries<AlertEvent, DateTime>(
              dataSource: humidityEvents,
              xValueMapper: (AlertEvent event, _) => event.timestamp,
              yValueMapper: (AlertEvent event, _) => event.value,
              name: 'Humidity',
              color: Colors.blue,
            ),
          ],
        );
      },
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }
}
