import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/login_page.dart';
import '../reminders/reminders_page.dart';
import '../parking/parking_page.dart';
import '../appeals/appeal_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _logout(BuildContext context) async {
    await Supabase.instance.client.auth.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("FineFix AU"),
        actions: [
          IconButton(
            tooltip: "Logout",
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: SafeArea(
        minimum: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Hi ${user?.email ?? ""}",
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text("Your protection dashboard.",
                style: TextStyle(color: Colors.black.withOpacity(.65))),
            const SizedBox(height: 18),
            _FeatureCard(
              icon: Icons.event_available_rounded,
              title: "Rego & Licence Reminders",
              subtitle: "30/14/7 day alerts so you never miss an expiry.",
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const RemindersPage())),
            ),
            const SizedBox(height: 12),
            _FeatureCard(
              icon: Icons.local_parking_rounded,
              title: "Parking Protection Timer",
              subtitle: "Warn you before a 1P/2P overstay fine.",
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ParkingPage())),
            ),
            const SizedBox(height: 12),
            _FeatureCard(
              icon: Icons.article_rounded,
              title: "Appeal Letter Generator",
              subtitle: "Create a clean review request in seconds.",
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AppealPage())),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: Theme.of(context).colorScheme.primary.withOpacity(.08),
                ),
                child: Icon(icon, color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: TextStyle(
                            color: Colors.black.withOpacity(.65),
                            height: 1.25)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.chevron_right_rounded,
                  color: Colors.black.withOpacity(.45)),
            ],
          ),
        ),
      ),
    );
  }
}
