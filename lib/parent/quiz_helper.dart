import 'package:http/http.dart' as http;

Future<void> updateQuizProgress(int childID) async {
  try {
    final response = await http.post(
      Uri.parse('http://192.168.0.73/kidzlearn/update_progress.php'),
      body: {'childID': childID.toString()},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update progress');
    }
  } catch (e) {
    print('Error updating progress: $e');
  }
}
