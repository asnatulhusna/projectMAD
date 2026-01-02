import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:alphakidz/api_helper.dart';
import 'package:alphakidz/services/record_activity.dart';

class RegChildForm extends StatefulWidget {
  final String username;
  final String parentID;

  const RegChildForm({
    super.key,
    required this.username,
    required this.parentID,
  });

  @override
  State<RegChildForm> createState() => _RegChildFormState();
}

class _RegChildFormState extends State<RegChildForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  String _selectedGender = 'Male';
  String _selectedAvatar = 'avatar1.jpg';

  final List<String> _avatars = [
    'avatar1.jpg',
    'avatar2.jpg',
    'avatar3.jpg',
    'avatar4.png',
  ];

  @override
  void initState() {
    super.initState();
    recordActivity(
      action: 'access',
      page: 'childregistrationpage',
      childID: 'XXXX',
    );
  }

  @override
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'childregistrationpage',
      childID: 'XXXX',
    );
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _clearForm() {
    _nameController.clear();
    _ageController.clear();
    setState(() {
      _selectedGender = 'Male';
      _selectedAvatar = 'avatar1.jpg';
    });
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        final url = Uri.parse(ApiHelper.getUrl('regchild.php'));
        final Map<String, String> postData = {
          "name": _nameController.text.trim(),
          "age": _ageController.text.trim(),
          "gender": _selectedGender,
          "avatar": _selectedAvatar,
          "learningLevel": "1",
          "status": "active",
          "parentID": widget.parentID, // Make sure it's passed correctly
        };

        print("📤 Sending data to regchild.php: $postData");

        final response = await http.post(url, body: postData);
        final result = jsonDecode(response.body);
        print("📥 Server response: $result");

        final message = result["success"] ?? result["error"] ?? "Unknown error";

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor:
            result["success"] != null ? Colors.green : Colors.red,
          ),
        );

        if (result["success"] != null) {
          _clearForm();
          recordActivity(
            action: 'Registered new child',
            page: 'RegChildForm',
            childID: 'XXXX',
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    'Register New Child',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.deepPurple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameController,
                  decoration: _inputDecoration('Name'),
                  validator: (value) =>
                  value == null || value.isEmpty ? 'Please enter name' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _ageController,
                  decoration: _inputDecoration('Age'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Please enter age';
                    final age = int.tryParse(value);
                    if (age == null || age <= 0) return 'Enter a valid age';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedGender,
                  decoration: _inputDecoration('Gender'),
                  items: ['Male', 'Female', 'Other']
                      .map((gender) => DropdownMenuItem(
                    value: gender,
                    child: Text(gender),
                  ))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedGender = val!),
                ),
                const SizedBox(height: 24),
                Text(
                  'Select Avatar',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 90,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _avatars.length,
                    itemBuilder: (context, index) {
                      final avatar = _avatars[index];
                      final isSelected = avatar == _selectedAvatar;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedAvatar = avatar),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            border: isSelected
                                ? Border.all(color: Colors.deepPurple, width: 3)
                                : Border.all(color: Colors.grey.shade300),
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 32,
                            backgroundColor: Colors.white,
                            backgroundImage:
                            AssetImage('assets/avatars/$avatar'),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.refresh),
                      onPressed: _clearForm,
                      label: const Text('Clear'),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: _submitForm,
                      icon: const Icon(Icons.check),
                      label: const Text('Add Child'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.grey[100],
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
      ),
    );
  }
}
