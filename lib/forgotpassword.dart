import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:alphakidz/api_helper.dart';
import 'home.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  final FocusNode _usernameFocus = FocusNode();
  final FocusNode _contactFocus = FocusNode();
  final FocusNode _newPassFocus = FocusNode();
  final FocusNode _confirmPassFocus = FocusNode();
  final FocusNode _keyboardFocus = FocusNode();

  bool _isVerified = false;
  bool _isLoading = false;
  String? _userRole;

  Future<void> _verifyUser() async {
    final username = _usernameController.text.trim();
    final contact = _contactController.text.trim();

    if (username.isEmpty || contact.isEmpty) {
      await _showMessage("Please enter both username and email/phone number");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final url = Uri.parse(ApiHelper.getUrl('forgotpass.php'));
      final response = await http.post(
        url,
        body: {'username': username, 'contact': contact},
      );

      final data = json.decode(response.body);

      if (data['success']) {
        setState(() {
          _isVerified = true;
          _userRole = data['role'];
        });
        await _showMessage("User verified. Please enter your new password.");
      } else {
        await _showMessage(data['message']);
      }
    } catch (e) {
      await _showMessage("Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      await _showMessage("Please enter and confirm your new password");
      return;
    }

    if (newPassword != confirmPassword) {
      await _showMessage("Passwords do not match");
      return;
    }

    if (_userRole == null) {
      await _showMessage("User role is not set. Please verify first.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final url = Uri.parse(ApiHelper.getUrl('resetpass.php'));
      final response = await http.post(
        url,
        body: {
          'username': _usernameController.text.trim(),
          'contact': _contactController.text.trim(),
          'new_password': newPassword,
          'role': _userRole!,
        },
      );

      final data = json.decode(response.body);

      if (data['success']) {
        await _showMessage("Password reset successful. You can now log in.");
        Navigator.pop(context);
      } else {
        await _showMessage(data['message']);
      }
    } catch (e) {
      await _showMessage("Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _showMessage(String message) {
    return showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Notice"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required FocusNode focusNode,
    void Function(String)? onSubmitted,
    IconData? icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onSubmitted: onSubmitted,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        prefixIcon: icon != null ? Icon(icon, color: Colors.deepPurple) : null,
        labelText: label,
        filled: true,
        fillColor: Colors.grey[200],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.deepPurple),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _contactController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();

    _usernameFocus.dispose();
    _contactFocus.dispose();
    _newPassFocus.dispose();
    _confirmPassFocus.dispose();
    _keyboardFocus.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false, // ❌ No back arrow
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Image.asset(
            'assets/background.jpg',
            fit: BoxFit.cover,
            height: double.infinity,
            width: double.infinity,
          ),
          Center(
            child: Container(
              width: 350,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: RawKeyboardListener(
                focusNode: _keyboardFocus,
                autofocus: true,
                onKey: (event) {
                  if (event.runtimeType.toString() == 'RawKeyDownEvent' &&
                      event.logicalKey == LogicalKeyboardKey.enter &&
                      !_isLoading) {
                    if (_isVerified) {
                      _resetPassword();
                    } else {
                      _verifyUser();
                    }
                  }
                },
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(Icons.lock_reset, size: 80, color: Colors.deepPurple),
                      const SizedBox(height: 16),
                      Text(
                        _isVerified
                            ? 'Please enter your new password.'
                            : 'Enter your username and registered email or phone number.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 24),

                      if (!_isVerified) ...[
                        _buildTextField(
                          controller: _usernameController,
                          label: 'Username',
                          icon: Icons.person,
                          focusNode: _usernameFocus,
                          onSubmitted: (_) => FocusScope.of(context).requestFocus(_contactFocus),
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _contactController,
                          label: 'Email or Phone',
                          icon: Icons.contact_phone,
                          focusNode: _contactFocus,
                          keyboardType: TextInputType.emailAddress,
                          onSubmitted: (_) => _verifyUser(),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _verifyUser,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text('Verify',
                              style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white, // ✅ Force white text
                            ),
                          ),
                        ),
                      ],

                      if (_isVerified) ...[
                        _buildTextField(
                          controller: _newPasswordController,
                          label: 'New Password',
                          icon: Icons.lock,
                          obscureText: true,
                          focusNode: _newPassFocus,
                          onSubmitted: (_) => FocusScope.of(context).requestFocus(_confirmPassFocus),
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _confirmPasswordController,
                          label: 'Confirm Password',
                          icon: Icons.lock_outline,
                          obscureText: true,
                          focusNode: _confirmPassFocus,
                          onSubmitted: (_) => _resetPassword(),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _resetPassword,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text('Reset Password',
                              style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white, // ✅ Force white text
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const HomePage()),
                          );
                        },
                        icon: const Icon(Icons.home, color: Colors.deepPurple),
                        label: const Text(
                          "Back to Home",
                          style: TextStyle(color: Colors.deepPurple),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
