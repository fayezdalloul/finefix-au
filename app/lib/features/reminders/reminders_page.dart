import 'package:flutter/material.dart';
import '../../services/notification_service.dart';

class RemindersPage extends StatefulWidget {
  const RemindersPage({super.key});
  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  DateTime? rego;
  DateTime? licence;

  Future<void> _pick(bool isRego) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 3650)),
      initialDate: now.add(const Duration(days: 30)),
    );
    if (picked == null) return;
    setState(() {
      if (isRego)
        rego = picked;
      else
        licence = picked;
    });
  }

  DateTime _at9(DateTime d) => DateTime(d.year, d.month, d.day, 9);

  Future<void> _schedule(String label, DateTime date, int baseId) async {
    final candidates = [
      (baseId + 30, date.subtract(const Duration(days: 30))),
      (baseId + 14, date.subtract(const Duration(days: 14))),
      (baseId + 7, date.subtract(const Duration(days: 7))),
    ];

    for (final (id, atTime) in candidates) {
      if (atTime.isAfter(DateTime.now())) {
        await NotificationService.scheduleAt(
          id: id,
          title: "$label reminder",
          body: "$label expires on ${date.day}/${date.month}/${date.year}.",
          when: _at9(atTime),
        );
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("$label reminders scheduled ✅")),
    );
  }

  @override
  Widget build(BuildContext context) {
    String fmt(DateTime? d) =>
        d == null ? "Not set" : "${d.day}/${d.month}/${d.year}";

    return Scaffold(
      appBar: AppBar(title: const Text("Reminders")),
      body: SafeArea(
        minimum: const EdgeInsets.all(18),
        child: Column(
          children: [
            _RowTile(
              title: "Rego expiry date",
              value: fmt(rego),
              onTap: () => _pick(true),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              width: double.infinity,
              child: FilledButton(
                onPressed:
                    rego == null ? null : () => _schedule("Rego", rego!, 1000),
                child: const Text("Schedule rego reminders"),
              ),
            ),
            const SizedBox(height: 20),
            _RowTile(
              title: "Licence expiry date",
              value: fmt(licence),
              onTap: () => _pick(false),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              width: double.infinity,
              child: FilledButton(
                onPressed: licence == null
                    ? null
                    : () => _schedule("Licence", licence!, 2000),
                child: const Text("Schedule licence reminders"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RowTile extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback onTap;

  const _RowTile(
      {required this.title, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.date_range_rounded),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(value,
                        style: TextStyle(color: Colors.black.withOpacity(.65))),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: Colors.black.withOpacity(.45)),
            ],
          ),
        ),
      ),
    );
  }
}
