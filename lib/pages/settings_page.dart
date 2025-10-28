import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _nameController =
      TextEditingController(text: 'John Doe');
  final TextEditingController _emailController =
      TextEditingController(text: 'john.doe@example.com');
  final TextEditingController _usernameController =
      TextEditingController(text: 'johndoe');
  final TextEditingController _passwordController = TextEditingController();

  double _notificationRadius = 5.0;
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  bool _locationSharing = true;
  bool _anonymousPosting = false;

  bool _isDark = false;
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    _isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: _isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        backgroundColor: _isDark ? Colors.grey[900] : Colors.white,
        elevation: 0,
        title: Text(
          'Settings',
          style: TextStyle(
            color: _isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: _isDark ? Colors.white : Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile Section
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: primaryColor, width: 2),
                        ),
                        child: CircleAvatar(
                          radius: 45,
                          backgroundColor: Colors.transparent,
                          backgroundImage: const NetworkImage(
                            'https://i.pravatar.cc/150?img=15',
                          ), // Dummy image
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () {},
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: primaryColor,
                              border: Border.all(
                                color: _isDark
                                    ? Colors.grey[900]!
                                    : Colors.white,
                                width: 2,
                              ),
                            ),
                            padding: const EdgeInsets.all(6),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _nameController.text,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: _isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  Text(
                    '@${_usernameController.text}',
                    style: TextStyle(
                      color: _isDark ? Colors.white70 : Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Account Information
            _buildCard(
              'Account Information',
              Column(
                children: [
                  _buildTextField('Display Name', _nameController),
                  const SizedBox(height: 12),
                  _buildTextField('Username', _usernameController),
                  const SizedBox(height: 12),
                  _buildTextField('Email', _emailController, enabled: false),
                  const SizedBox(height: 12),
                  _buildTextField('New Password', _passwordController,
                      isPassword: true),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Notification Settings
            _buildCard(
              'Notification Settings',
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSwitchTile(
                    'Email Notifications',
                    'Receive alerts via email',
                    _emailNotifications,
                    (v) => setState(() => _emailNotifications = v),
                  ),
                  _buildSwitchTile(
                    'Push Notifications',
                    'Receive alerts as push notifications',
                    _pushNotifications,
                    (v) => setState(() => _pushNotifications = v),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Notification Radius: ${_notificationRadius.toStringAsFixed(1)} km',
                    style: TextStyle(
                      color: _isDark ? Colors.white70 : Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Slider(
                    value: _notificationRadius,
                    min: 1.0,
                    max: 20.0,
                    divisions: 19,
                    label: '${_notificationRadius.toStringAsFixed(1)} km',
                    onChanged: (v) =>
                        setState(() => _notificationRadius = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Privacy Settings
            _buildCard(
              'Privacy Settings',
              Column(
                children: [
                  _buildSwitchTile(
                    'Location Sharing',
                    'Allow the app to access your location',
                    _locationSharing,
                    (v) => setState(() => _locationSharing = v),
                  ),
                  _buildSwitchTile(
                    'Anonymous Posting',
                    'Post anonymously by default',
                    _anonymousPosting,
                    (v) => setState(() => _anonymousPosting = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Save Button
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'SAVE CHANGES',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),

            // Help & About
            _buildCard(
              'Support',
              Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.help_outline),
                    title: const Text('Help & Support'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('About'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Logout
            SizedBox(
              height: 50,
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'LOG OUT',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String title, Widget child) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: _isDark ? Colors.grey[800] : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool isPassword = false,
    bool enabled = true,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            TextStyle(color: _isDark ? Colors.white70 : Colors.grey[700]),
        filled: true,
        fillColor: enabled
            ? (_isDark
                ? Colors.grey[700]?.withOpacity(0.2)
                : Colors.grey[100])
            : (_isDark ? Colors.grey[800] : Colors.grey[200]),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      style: TextStyle(
        color: enabled
            ? (_isDark ? Colors.white : Colors.black)
            : (_isDark ? Colors.white54 : Colors.grey[600]),
        fontSize: 15,
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
  ) {
    return SwitchListTile(
      title: Text(
        title,
        style: TextStyle(
          color: _isDark ? Colors.white : Colors.black,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: _isDark ? Colors.white70 : Colors.grey[600],
          fontSize: 12,
        ),
      ),
      value: value,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
    );
  }
}
