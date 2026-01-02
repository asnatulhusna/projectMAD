// api_helper.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiHelper {
  // ### IMPORTANT ###
  // Change this IP address to your computer's local IP address.
  // Your computer and test phone must be on the same Wi-Fi network.
  static const String _baseUrl = "http://172.20.10.4/kidzlearn_api/";


  static String getUrl(String endpoint) {
    // This function ensures a consistent URL format.
    // Example: getUrl("login.php") will return "http://<your_ip>/kidzlearn_api/login.php"
    return _baseUrl + endpoint;
  }

  static Future<int> fetchParentID(String username) async {
    final url = Uri.parse(getUrl('getparentid.php'));
    final response = await http.post(url, body: {'username': username});
    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return result['parentID'];
    } else {
      throw Exception('Failed to fetch parent ID');
    }
  }
}
