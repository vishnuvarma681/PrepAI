import 'package:flutter/material.dart';

import '../../config/app_config.dart';
import '../../config/theme.dart';
import '../../services/auth_service.dart';
import '../../utils/sign_out.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _sendingReset = false;

  Future<void> _sendPasswordReset() async {
    final email = AuthService.instance.currentUser?.email;
    if (email == null || email.isEmpty) return;

    setState(() => _sendingReset = true);
    String message;
    try {
      await AuthService.instance.sendPasswordReset(email);
      message = 'Password reset email sent to $email';
    } on AuthException catch (e) {
      message = e.message;
    } catch (_) {
      message = 'Could not send the email. Please try again.';
    }
    if (!mounted) return;
    setState(() => _sendingReset = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final email = AuthService.instance.currentUser?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const _SectionLabel('Account'),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: const Text('Signed in as'),
                        subtitle: Text(email),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: _sendingReset
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.lock_reset),
                        title: const Text('Send password reset email'),
                        onTap: _sendingReset ? null : _sendPasswordReset,
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading:
                            const Icon(Icons.logout, color: AppColors.error),
                        title: const Text(
                          'Sign out',
                          style: TextStyle(color: AppColors.error),
                        ),
                        onTap: () => confirmAndSignOut(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const _SectionLabel('About'),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('About PrepAI'),
                    subtitle: const Text('Version ${AppConfig.appVersion}'),
                    onTap: () => showAboutDialog(
                      context: context,
                      applicationName: AppConfig.appName,
                      applicationVersion: AppConfig.appVersion,
                      children: const [
                        Text(
                          'AI-powered resume analysis and voice interview '
                          'practice for students and job seekers.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
