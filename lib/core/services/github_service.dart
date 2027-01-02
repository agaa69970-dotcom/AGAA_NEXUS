import 'dart:convert';
import 'package:http/http.dart' as http;

class GitHubService {
  /// يرفع أو يحدّث ملف داخل مستودع GitHub عبر API
  Future<({bool ok, String message})> pushFile({
    required String token,
    required String repo, // مثال: agaa69970-dotcom/my_app
    required String path, // مثال: lib/main.dart
    required String content,
    String branch = 'main',
    String commitMessage = 'Update from AGAA NEXUS Studio',
  }) async {
    final uri = Uri.parse('https://api.github.com/repos/$repo/contents/$path');
    final headers = {
      'Authorization': 'Bearer $token',
      'Accept': 'application/vnd.github+json',
      'X-GitHub-Api-Version': '2022-11-28',
    };

    try {
      String? sha;
      final getRes = await http.get(uri, headers: headers);
      if (getRes.statusCode == 200) {
        final data = jsonDecode(getRes.body);
        if (data is Map && data['sha'] is String) {
          sha = data['sha'] as String;
        }
      } else if (getRes.statusCode != 404) {
        return (
          ok: false,
          message: 'خطأ قراءة الملف (${getRes.statusCode}): تأكد من الاسم والتوكن'
        );
      }

      final body = <String, dynamic>{
        'message': commitMessage,
        'content': base64Encode(utf8.encode(content)),
        'branch': branch,
        if (sha != null) 'sha': sha,
      };

      final putRes = await http.put(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );

      if (putRes.statusCode == 200 || putRes.statusCode == 201) {
        return (ok: true, message: 'تم رفع $path بنجاح');
      }
      return (
        ok: false,
        message: 'فشل الرفع (${putRes.statusCode}): ${putRes.body}'
      );
    } catch (e) {
      return (ok: false, message: 'تعذّر الاتصال بـ GitHub: $e');
    }
  }
}
