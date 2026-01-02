// ✅ parent_utils.dart
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:alphakidz/api_helper.dart';

class ParentUtils {
  static Future<int> getParentID(String username) async {
    final url = Uri.parse(ApiHelper.getUrl('getparentid.php'));
    final response = await http.post(url, body: {'username': username});

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result['success'] == true && result['parentID'] != null) {
        return result['parentID'];
      } else {
        throw Exception(result['error'] ?? 'Parent ID not found');
      }
    } else {
      throw Exception('Failed to fetch parent ID');
    }
  }
}
