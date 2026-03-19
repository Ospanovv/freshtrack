import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../widgets/mvp_widgets.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _sending = false;
  String? _message;

  Future<void> _resendEmail() async {
    setState(() {
      _sending = true;
      _message = null;
    });

    try {
      await context.read<AuthService>().sendEmailVerification();
      setState(() {
        _message = 'Verification email sent. Check your inbox.';
      });
    } catch (_) {
      setState(() {
        _message = 'Unable to send verification email right now.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _sending = false;
        });
      }
    }
  }

  Future<void> _refreshStatus() async {
    await context.read<AuthService>().reloadCurrentUser();
    setState(() {});
  }

  Future<void> _signOut() async {
    await context.read<AuthService>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final User? user = context.watch<User?>();

    return Scaffold(
      appBar: AppBar(title: const Text('Verify Email')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - (AppSpacing.md * 2),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        MvpCard(
                          margin: EdgeInsets.zero,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const SectionTitle(
                                title: 'Email Verification Required',
                                subtitle:
                                    'We sent a verification link to your email address.',
                                icon: Icons.mark_email_read_outlined,
                              ),
                              Text(
                                user?.email ?? 'No email found',
                                style: Theme.of(context).textTheme.titleSmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'Verify your email to continue into the FreshTrack AI workspace.',
                                style: Theme.of(context).textTheme.bodyMedium,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (_message != null) ...<Widget>[
                                const SizedBox(height: AppSpacing.sm),
                                ErrorBanner(message: _message!),
                              ],
                              const SizedBox(height: AppSpacing.md),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: _sending ? null : _resendEmail,
                                  icon: const Icon(Icons.send_outlined),
                                  label: Text(
                                    _sending
                                        ? 'Sending...'
                                        : 'Resend Verification Email',
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _refreshStatus,
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('I Verified, Refresh'),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              SizedBox(
                                width: double.infinity,
                                child: TextButton.icon(
                                  onPressed: _signOut,
                                  icon: const Icon(Icons.logout_rounded),
                                  label: const Text('Sign Out'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
