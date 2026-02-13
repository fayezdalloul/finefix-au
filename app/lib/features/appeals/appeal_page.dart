import 'package:flutter/material.dart';
import '../../services/api_client.dart';

class AppealPage extends StatefulWidget {
  const AppealPage({super.key});
  @override
  State<AppealPage> createState() => _AppealPageState();
}

class _AppealPageState extends State<AppealPage> {
  String fineType = "parking";
  final reason = TextEditingController();
  final extra = TextEditingController();

  bool loading = false;
  String? letter;

  Future<void> generate() async {
    if (reason.text.trim().isEmpty) return;

    setState(() {
      loading = true;
      letter = null;
    });
    try {
      final out = await ApiClient.generateAppeal(
        fineType: fineType,
        reason: reason.text.trim(),
        extraDetails: extra.text.trim().isEmpty ? null : extra.text.trim(),
      );
      setState(() => letter = out);
    } catch (e) {
      setState(() => letter = "Error: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Appeal Generator")),
      body: SafeArea(
        minimum: const EdgeInsets.all(18),
        child: ListView(
          children: [
            const Text("Fine type",
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: DropdownButtonFormField<String>(
                  value: fineType,
                  items: const [
                    DropdownMenuItem(
                        value: "parking", child: Text("Parking fine")),
                    DropdownMenuItem(
                        value: "speed", child: Text("Speed / camera fine")),
                    DropdownMenuItem(value: "toll", child: Text("Toll notice")),
                    DropdownMenuItem(
                        value: "opal", child: Text("Public transport")),
                  ],
                  onChanged: (v) => setState(() => fineType = v ?? "parking"),
                  decoration: const InputDecoration(labelText: "Select type"),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text("Reason", style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            TextField(
              controller: reason,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Explain what happened (don’t exaggerate)",
              ),
            ),
            const SizedBox(height: 12),
            const Text("Extra details (optional)",
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            TextField(
              controller: extra,
              maxLines: 3,
              decoration:
                  const InputDecoration(labelText: "Anything else that helps"),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: loading ? null : generate,
                child: Text(loading ? "Generating..." : "Generate letter"),
              ),
            ),
            const SizedBox(height: 16),
            if (letter != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: SelectableText(letter!,
                      style: const TextStyle(height: 1.35)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
