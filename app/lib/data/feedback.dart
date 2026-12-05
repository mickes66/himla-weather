import 'package:http/http.dart' as http;

import 'api.dart';
import 'app_info.dart';
import 'links.dart' show feedbackVersion;

/// Skickar [text] med appens version och bygge (feedbackVersion) till
/// appens server (api.dart), som mejlar den till den som gör appen; sant om
/// det gick fram.
Future<bool> sendFeedback(String text) async {
  final installed = await appVersion();
  final version = installed == null ? null : feedbackVersion(installed);
  try {
    final response = await http
        .post(
          Uri.https(apiHost, '/v1/feedback'),
          headers: {
            'Content-Type': 'text/plain; charset=utf-8',
            'X-Version': ?version,
          },
          body: text,
        )
        .timeout(const Duration(seconds: 15));
    return response.statusCode == 200;
  } catch (_) {
    return false;
  }
}
