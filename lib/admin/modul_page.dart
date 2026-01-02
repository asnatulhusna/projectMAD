import 'dart:convert';
import 'dart:io';
import 'package:alphakidz/api_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

class ModulPage extends StatefulWidget {
  const ModulPage({Key? key}) : super(key: key);

  @override
  State<ModulPage> createState() => _ModulPageState();
}

class _ModulPageState extends State<ModulPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> modules = ['Colour', 'Number', 'Shapes', 'Alphabet'];

  final Map<String, PlatformFile?> alphabetFiles = {};
  final Map<String, PlatformFile?> shapeFiles = {};
  final Map<String, PlatformFile?> colourFiles = {};
  final Map<String, PlatformFile?> numberFiles = {};

  final Map<String, String?> existingAudioPaths = {};

  final List<String> typeOptions = ['Lesson', 'Quiz', 'Activities'];
  String selectedType = 'Lesson';

  final List<String> colours = [
    'red',
    'black',
    'pink',
    'white',
    'yellow',
    'orange',
    'brown',
    'blue',
    'green',
  ];
  final List<String> shapes = [
    'circle',
    'square',
    'triangle',
    'rectangle',
    'oval',
    'rhombus',
    'star',
    'hexagon',
    'pentagon',
    'heart',
  ];
  final List<String> numbers = List.generate(20, (i) => (i + 1).toString());

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: modules.length, vsync: this);

    for (var c in List.generate(26, (i) => String.fromCharCode(65 + i))) {
      alphabetFiles[c] = null;
    }
    for (var s in shapes) shapeFiles[s] = null;
    for (var c in colours) colourFiles[c] = null;
    for (var n in numbers) numberFiles[n] = null;

    _fetchAllAudiosIfLesson();
  }

  void _fetchAllAudiosIfLesson() {
    _fetchExistingAudio('Colour');
    _fetchExistingAudio('Number');
    _fetchExistingAudio('Shapes');
    _fetchExistingAudio('Alphabet');
  }

  Future<void> _fetchExistingAudio(String category) async {
    try {
      final uri = Uri.parse(ApiHelper.getUrl('up${category.toLowerCase()}.php'));
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          for (var item in data) {
            final String name = item['name'];
            final String? fileName = item['fileName'];
            if (fileName != null && fileName.isNotEmpty) {
              existingAudioPaths[name] = 'uploads/$fileName';
            }
          }
        });
      } else {
        debugPrint('Failed to load $category audio: Status ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching $category audio: $e');
    }
  }

  Future<void> pickFileWithAlert(Map<String, PlatformFile?> fileMap, String key) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Important'),
        content: Text(
          'Please rename your audio file exactly as "$key" before uploading.\n\n'
              'For example, if you selected "$key" from Shapes, rename your audio file to "$key.audio_extension" (e.g. rectangle.mp3).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'aac'],
      withData: kIsWeb,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        fileMap[key] = result.files.first;
      });
    }
  }

  Future<void> uploadFile(
      Map<String, PlatformFile?> fileMap,
      String key,
      String endpoint,
      String category,
      ) async {
    final file = fileMap[key];
    if (file == null) return;

    final uri = Uri.parse(ApiHelper.getUrl('$endpoint.php'));
    final request = http.MultipartRequest('POST', uri);
    request.fields['name'] = key;
    request.fields['type'] = selectedType;
    request.fields['category'] = category;

    if (kIsWeb) {
      final multipartFile = http.MultipartFile.fromBytes(
        'audio',
        file.bytes!,
        filename: file.name,
      );
      request.files.add(multipartFile);
    } else {
      request.files.add(await http.MultipartFile.fromPath(
        'audio',
        file.path!,
        filename: file.name,
      ));
    }

    try {
      final response = await request.send();
      final respStr = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(respStr);
        if (jsonResponse['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Uploaded $key')));
          setState(() {
            existingAudioPaths[key] = 'uploads/${file.name}';
            fileMap[key] = null;
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: ${jsonResponse['message']}')));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed with status ${response.statusCode}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> deleteFile(String key, String endpoint, String category) async {
    final uri = Uri.parse(ApiHelper.getUrl('$endpoint.php'));
    try {
      final response = await http.post(
        uri,
        body: {
          'name': key,
          'type': selectedType,
          'category': category,
          'action': 'delete',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Deleted $key')));
          setState(() {
            existingAudioPaths.remove(key);
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Delete failed: ${jsonResponse['message']}')));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Delete failed with status ${response.statusCode}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return const Center(
        child: Text(
          'This module is only available on the web.',
          style: TextStyle(fontSize: 18, color: Colors.redAccent),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            const Expanded(
              child: Text(
                'Module Management',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedType,
                  onChanged: (value) {
                    setState(() {
                      selectedType = value!;
                      existingAudioPaths.clear();
                      if (selectedType == 'Lesson') {
                        _fetchAllAudiosIfLesson();
                      }
                    });
                  },
                  items: typeOptions
                      .map(
                        (e) => DropdownMenuItem(
                      value: e,
                      child: Text(
                        e,
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ),
                  )
                      .toList(),
                  dropdownColor: Colors.white,
                  icon: const Icon(
                    Icons.arrow_drop_down,
                    color: Colors.black87,
                  ),
                  style: const TextStyle(color: Colors.black87),
                ),
              ),
            ),
          ],
        ),
        bottom: selectedType == 'Lesson'
            ? TabBar(
          controller: _tabController,
          tabs: modules.map((m) => Tab(text: m)).toList(),
        )
            : null,
      ),
      body: selectedType == 'Lesson'
          ? TabBarView(
        controller: _tabController,
        children: [
          buildAudioUploader('Colours', colourFiles, colours, 'upcolour', 'Colour'),
          buildAudioUploader('Numbers', numberFiles, numbers, 'upnumber', 'Number'),
          buildAudioUploader('Shapes', shapeFiles, shapes, 'upshapes', 'Shapes'),
          buildAudioUploader(
            'Alphabet',
            alphabetFiles,
            List.generate(26, (i) => String.fromCharCode(65 + i)),
            'upalphabet',
            'Alphabet',
          ),
        ],
      )
          : Center(
        child: Text(
          '$selectedType page is under construction.',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget buildAudioUploader(
      String title,
      Map<String, PlatformFile?> fileMap,
      List<String> items,
      String endpoint,
      String category,
      ) {
    return ListView(
      padding: const EdgeInsets.all(10),
      children: items.map((item) {
        final file = fileMap[item];
        final hasUploaded = existingAudioPaths.containsKey(item);
        final storedPath = existingAudioPaths[item];

        return Card(
          child: ListTile(
            title: Text(
              item,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (file != null) Text("Selected: ${file.name}"),
                if (storedPath != null)
                  Text(
                    "Stored: $storedPath",
                    style: const TextStyle(color: Colors.green),
                  ),
              ],
            ),
            trailing: Wrap(
              spacing: 8,
              children: [
                IconButton(
                  icon: const Icon(Icons.folder_open),
                  onPressed: hasUploaded
                      ? null
                      : () => pickFileWithAlert(
                    fileMap,
                    item,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.cloud_upload),
                  onPressed: (!hasUploaded && file != null)
                      ? () => uploadFile(fileMap, item, endpoint, category)
                      : null,
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: hasUploaded
                      ? () => showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Confirm Delete'),
                      content: Text('Are you sure you want to delete $item?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            deleteFile(item, endpoint, category);
                          },
                          child: const Text(
                            'Delete',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  )
                      : null,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}