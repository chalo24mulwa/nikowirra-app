import 'package:flutter/material.dart';
import '../dashboard/role_router.dart';
import 'auth_controller.dart';
import 'auth_exception.dart';
import 'auth_repository.dart';
import 'google_auth_service.dart';

/// "Continue with Google" — hides itself where unsupported (see
/// GoogleAuthService.isSupported). [role] only matters if this creates a
/// brand-new account (CUSTOMER on the login screen, since login has no role
/// selector; whatever the user picked on the register screen).
class ContinueWithGoogleButton extends StatefulWidget {
  final String role;
  const ContinueWithGoogleButton({super.key, this.role = 'CUSTOMER'});

  @override
  State<ContinueWithGoogleButton> createState() => _ContinueWithGoogleButtonState();
}

class _ContinueWithGoogleButtonState extends State<ContinueWithGoogleButton> {
  bool _loading = false;

  Future<void> _continue() async {
    setState(() => _loading = true);
    try {
      final idToken = await GoogleAuthService.instance.signIn();
      if (idToken == null) return; // user dismissed the account picker
      final result = await AuthRepository.instance.continueWithGoogle(role: widget.role, idToken: idToken);
      var user = result.user;
      if (result.requiresProfileCompletion && mounted) {
        final phone = await _askForPhone(context);
        if (phone != null) {
          user = await AuthRepository.instance.completeGooglePhone(userId: user.id, phone: phone);
        }
      }
      if (!mounted) return;
      AuthController.instance.setAuthenticated(user);
      goToDashboard(context);
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Google sign-in failed.')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<String?> _askForPhone(BuildContext context) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('One more thing'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Phone number (07xx xxx xxx)'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              final phone = controller.text.trim();
              if (phone.length >= 7) Navigator.of(context).pop(phone);
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!GoogleAuthService.instance.isSupported) return const SizedBox.shrink();
    return OutlinedButton.icon(
      onPressed: _loading ? null : _continue,
      icon: _loading
          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.g_mobiledata, size: 24),
      label: const Text('Continue with Google'),
    );
  }
}
