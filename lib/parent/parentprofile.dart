import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:alphakidz/api_helper.dart';

class ParentProfileTab extends StatefulWidget {
  final String type;
  final String parentID;
  const ParentProfileTab({Key? key, required this.type, required this.parentID}) : super(key: key);

  @override
  State<ParentProfileTab> createState() => _ParentProfileTabState();
}

class _ParentProfileTabState extends State<ParentProfileTab> {
  final _formKey = GlobalKey<FormState>();

  // Parent controllers
  late TextEditingController nameController;
  late TextEditingController usernameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController passwordController;
  late TextEditingController confirmPasswordController;

  String? passwordError;
  String? confirmPasswordError;

  // Children
  List<dynamic> children = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    usernameController = TextEditingController();
    emailController = TextEditingController();
    phoneController = TextEditingController();
    passwordController = TextEditingController();
    confirmPasswordController = TextEditingController();

    fetchProfileAndChildren();
  }

  @override
  void dispose() {
    nameController.dispose();
    usernameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> fetchProfileAndChildren() async {
    final url = Uri.parse(ApiHelper.getUrl('updateprofilePC.php'));
    final response = await http.post(url, body: {
      "action": "get",
      "parentID": widget.parentID,
    });

    if (response.statusCode == 200) {
      final res = json.decode(response.body);
      if (res['success']) {
        setState(() {
          nameController.text = res['data']['name'] ?? '';
          usernameController.text = res['data']['username'] ?? '';
          emailController.text = res['data']['email'] ?? '';
          phoneController.text = res['data']['phoneNumber'] ?? '';
          children = res['children'] ?? [];
          isLoading = false;
        });
      }
    }
  }

  Future<void> updateChild(Map childData) async {
    final nameController = TextEditingController(text: childData['name']);
    final ageController = TextEditingController(text: childData['age'].toString());

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Child Info'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Child Name'),
              ),
              TextFormField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Age'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final url = Uri.parse(ApiHelper.getUrl('updateprofilePC.php'));
                final response = await http.post(url, body: {
                  'action': 'update_child',
                  'childID': childData['childID'].toString(),
                  'name': nameController.text,
                  'age': ageController.text,
                });

                final res = json.decode(response.body);
                if (res['success']) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✅ Child info updated')),
                  );
                  fetchProfileAndChildren();
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(res['error'] ?? '❌ Failed to update child')),
                  );
                }
              },
              child: const Text('Save'),
            ),


          ],
        );
      },
    );
  }

  Future<void> updateParentProfile() async {
    final url = Uri.parse(ApiHelper.getUrl('updateprofilePC.php'));
    final response = await http.post(url, body: {
      'action': 'update_parent',
      'parentID': widget.parentID,
      'name': nameController.text,
      'username': usernameController.text,
      'email': emailController.text,
      'phoneNumber': phoneController.text,
      'password': passwordController.text.isEmpty ? '' : passwordController.text,
    });

    final res = json.decode(response.body);
    if (res['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Profile updated successfully')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['error'] ?? '❌ Failed to update profile')),
      );
    }
  }

  Widget buildFormField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    bool obscure = false,
    void Function(String)? onChanged,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        onChanged: onChanged,
        validator: validator ?? (value) => value == null || value.isEmpty ? 'Please enter $label' : null,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.deepPurple),
          labelText: label,
          filled: true,
          fillColor: Colors.deepPurple.shade50,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  Widget buildParentForm() {
    return Form(
      key: _formKey,
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.deepPurple.shade50,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Parent Information",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
            const SizedBox(height: 16),
            buildFormField(label: "Name", icon: Icons.person, controller: nameController),
            buildFormField(label: "Username", icon: Icons.account_circle, controller: usernameController),
            buildFormField(label: "Email", icon: Icons.email, controller: emailController),
            buildFormField(label: "Phone", icon: Icons.phone, controller: phoneController),
            buildFormField(
              label: "New Password",
              icon: Icons.lock,
              controller: passwordController,
              obscure: true,
              onChanged: (val) {
                setState(() {
                  passwordError = validatePassword(val)
                      ? null
                      : 'Min 8 chars with A-Z, a-z, 0-9, symbol';
                });
              },
            ),
            if (passwordError != null)
              Text(passwordError!, style: const TextStyle(color: Colors.red, fontSize: 12)),
            buildFormField(
              label: "Confirm Password",
              icon: Icons.lock_outline,
              controller: confirmPasswordController,
              obscure: true,
              onChanged: (val) {
                setState(() {
                  confirmPasswordError =
                  (passwordController.text == val) ? null : 'Passwords do not match';
                });
              },
            ),
            if (confirmPasswordError != null)
              Text(confirmPasswordError!, style: const TextStyle(color: Colors.red, fontSize: 12)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  if (_formKey.currentState!.validate() &&
                      passwordError == null &&
                      confirmPasswordError == null) {
                    updateParentProfile();
                  }
                },
                icon: const Icon(Icons.save),
                label: const Text("Save"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget buildChildList() {
    return ListView.builder(
      itemCount: children.length,
      itemBuilder: (context, index) {
        final child = children[index];
        return GestureDetector(
          onTap: () => updateChild(child),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.deepPurpleAccent, width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundImage: AssetImage('assets/avatars/${child['avatar'] ?? 'default.png'}'),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        child['name'] ?? 'Unnamed',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                      ),
                      const SizedBox(height: 4),
                      Text("Age: ${child['age']}", style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.type == 'parent'
        ? SingleChildScrollView(child: buildParentForm())
        : isLoading
        ? const Center(child: CircularProgressIndicator())
        : children.isEmpty
        ? const Center(child: Text("No children found."))
        : buildChildList();
  }

  bool validatePassword(String password) {
    final hasUpper = RegExp(r'[A-Z]');
    final hasLower = RegExp(r'[a-z]');
    final hasDigit = RegExp(r'\d');
    final hasSymbol = RegExp(r'[!@#\\$&*~%^()_\\-+=]');
    final hasMinLength = password.length >= 8;
    return hasUpper.hasMatch(password) &&
        hasLower.hasMatch(password) &&
        hasDigit.hasMatch(password) &&
        hasSymbol.hasMatch(password) &&
        hasMinLength;
  }
}
