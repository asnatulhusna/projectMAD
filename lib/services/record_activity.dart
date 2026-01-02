import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alphakidz/api_helper.dart';

Future<void> recordActivity({
  required String action,
  required String page,
  String? childID,
  String? sessionID,
}) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final parentID = prefs.getString('parentID');

    if (parentID == null || parentID.isEmpty) {
      print("❌ ParentID not found in SharedPreferences.");
      return;
    }

    final url = Uri.parse(ApiHelper.getUrl("recordPC_logs.php"));
    print("📡 Recording activity to $url");
    print("Payload: parentID=$parentID, childID=$childID, action=$action, page=$page, sessionID=$sessionID");

    final response = await http.post(url, body: {
      'parentID': parentID,
      'childID': (childID == null || childID.isEmpty) ? 'XXXX' : childID,
      'action': action,
      'page': page,
      'session_id': sessionID ?? '',
    });

    print("Response status: ${response.statusCode}");
    print("Response body: ${response.body}");

    if (response.statusCode == 200) {
      final body = response.body;
      if (body.contains('"success":false')) {
        print("❌ Server returned failure: $body");
      } else {
        print("✅ Activity recorded successfully.");
      }
    } else {
      print("❌ Server error: Status ${response.statusCode}");
    }
  } catch (e) {
    print("❌ Exception while recording activity: $e");
  }
}
