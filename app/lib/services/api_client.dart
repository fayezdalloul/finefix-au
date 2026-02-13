import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/env.dart';

class ApiClient {
  static Future<String> generateAppeal({
    required String fineType,
    required String reason,
    String? extraDetails,
    String state = "NSW",
  }) async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) throw Exception("Not logged in");

    final url = Uri.parse("${Env.apiBaseUrl}/ai/generate-appeal");
    final res = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer ${session.accessToken}",
      },
      body: jsonEncode({
        "fine_type": fineType,
        "reason": reason,
        "extra_details": extraDetails,
        "state": state,
      }),
    );

    if (res.statusCode >= 400) {
      throw Exception("API error ${res.statusCode}: ${res.body}");
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return (data["letter"] ?? "").toString();
  }
}
