import 'package:flutter/material.dart';
import '../../services/notification_service.dart';

class ParkingPage extends StatefulWidget {
  const ParkingPage({super.key});
  @override
  State<ParkingPage> createState() => _ParkingPageState();
}

class _ParkingPageState extends State<ParkingPage> {
  int minutes = 60;

  Future<void> start() async {
    final now = DateTime.now();
    final end = now.add(Duration(minutes: minutes));
    final warn = end.subtract(const Duration(minutes: 5));

    final base = DateTime.now().millisecondsSinceEpoch % 100000;

    if (warn.isAfter(now)) {
      await NotificationService.scheduleAt(
        id: base + 1,
        title: "Parking: 5 minutes left",
        body: "Move your car to avoid an overstay fine.",
        when: warn,
      );
    }

    await NotificationService.scheduleAt(
      id: base + 2,
      title: "Parking time is up",
      body: "Your parking limit has ended.",
      when: end,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Timer started: $minutes mins ✅")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Parking Timer")),
      body: SafeArea(
        minimum: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Choose your parking limit",
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text("$minutes minutes",
                style: TextStyle(color: Colors.black.withOpacity(.65))),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Slider(
                  value: minutes.toDouble(),
                  min: 15,
                  max: 240,
                  divisions: 15,
                  label: "$minutes",
                  onChanged: (v) => setState(() => minutes = v.round()),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: start,
                child: const Text("Start timer"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
