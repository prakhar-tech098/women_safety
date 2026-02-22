import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'safety_home_screen.dart';

class PermissionSetupScreen extends StatefulWidget {
  const PermissionSetupScreen({super.key});

  @override
  State<PermissionSetupScreen> createState() => _PermissionSetupScreenState();
}

class _PermissionSetupScreenState extends State<PermissionSetupScreen> {
  bool _micGranted = false;
  bool _phoneGranted = false;
  final bool _sensorGranted = true;

  bool get _allGranted => _micGranted && _phoneGranted && _sensorGranted;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final mic = await Permission.microphone.status;
    final phone = await Permission.phone.status;
    setState(() {
      _micGranted = mic.isGranted;
      _phoneGranted = phone.isGranted;
    });
  }

  Future<void> _requestMicrophone() async {
    final status = await Permission.microphone.request();
    setState(() => _micGranted = status.isGranted);
  }

  Future<void> _requestPhone() async {
    final status = await Permission.phone.request();
    setState(() => _phoneGranted = status.isGranted);
  }

  void _proceed() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const SafetyHomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFFDF2F8),
      // FIX 1: SingleChildScrollView prevents Column overflow on small/test screens.
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Icon(Icons.shield_rounded, size: 56, color: theme.colorScheme.primary),
              const SizedBox(height: 20),
              Text(
                'Permissions Required',
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'The app needs the following permissions to keep you safe.',
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 36),
              _PermissionTile(
                icon: Icons.mic_rounded,
                title: 'Microphone',
                subtitle: 'Record audio evidence during an SOS event.',
                granted: _micGranted,
                onRequest: _requestMicrophone,
              ),
              const SizedBox(height: 16),
              _PermissionTile(
                icon: Icons.phone_rounded,
                title: 'Phone',
                subtitle: 'Auto-dial emergency contacts.',
                granted: _phoneGranted,
                onRequest: _requestPhone,
              ),
              const SizedBox(height: 16),
              _PermissionTile(
                icon: Icons.sensors_rounded,
                title: 'Motion Sensor',
                subtitle: 'Detect shake gestures (no grant needed).',
                granted: _sensorGranted,
                onRequest: null,
              ),
              // FIX 2: Spacer() cannot be used inside a scrollable Column — use SizedBox.
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _allGranted ? _proceed : null,
                  child: const Text('Continue to App', style: TextStyle(fontSize: 16)),
                ),
              ),
              if (!_allGranted) ...[
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'Please grant all permissions to continue.',
                    style: theme.textTheme.bodySmall?.copyWith(color: Colors.black45),
                  ),
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool granted;
  final VoidCallback? onRequest;

  const _PermissionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.granted,
    required this.onRequest,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: granted
                ? Colors.green.shade50
                : theme.colorScheme.primary.withOpacity(0.1),
            child: Icon(
              icon,
              color: granted ? Colors.green.shade600 : theme.colorScheme.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (granted)
            const Icon(Icons.check_circle_rounded, color: Colors.green, size: 28)
          else if (onRequest != null)
            TextButton(onPressed: onRequest, child: const Text('Grant')),
        ],
      ),
    );
  }
}
