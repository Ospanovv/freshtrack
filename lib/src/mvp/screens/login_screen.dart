import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../repositories/user_repository.dart';
import '../services/auth_service.dart';
import '../widgets/mvp_widgets.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signInWithEmail() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final AuthService auth = context.read<AuthService>();
    final UserRepository users = context.read<UserRepository>();

    try {
      final credential = await auth.signInWithEmail(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (credential.user != null) {
        await _upsertProfileSafely(users, credential.user!);
      }
    } catch (error) {
      setState(() {
        _errorMessage = _buildSignInErrorMessage(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final AuthService auth = context.read<AuthService>();
    final UserRepository users = context.read<UserRepository>();

    try {
      final credential = await auth.signInWithGoogle();
      if (credential.user != null) {
        await _upsertProfileSafely(users, credential.user!);
      }
    } catch (error) {
      setState(() {
        _errorMessage = _buildGoogleErrorMessage(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _openRegister() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const RegisterScreen()));
  }

  Future<void> _upsertProfileSafely(UserRepository users, User user) async {
    try {
      await users.upsertProfile(user);
    } on FirebaseException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Signed in, but profile sync failed (${error.code}).',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Signed in, but profile sync failed. You can continue using the app.',
          ),
        ),
      );
    }
  }

  String _buildSignInErrorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Email format is not valid.';
        case 'invalid-credential':
        case 'user-not-found':
        case 'wrong-password':
          return 'Incorrect email or password.';
        case 'too-many-requests':
          return 'Too many attempts. Try again in a few minutes.';
        default:
          return 'Sign-in failed: ${error.message ?? error.code}';
      }
    }
    return 'Sign-in failed. Please try again.';
  }

  String _buildGoogleErrorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'operation-not-allowed':
          return 'Enable Google sign-in in Firebase Auth settings.';
        case 'unauthorized-domain':
          return 'Add localhost to Firebase Auth Authorized domains.';
        case 'popup-blocked':
          return 'Popup was blocked. Allow popups and try again.';
        case 'popup-closed-by-user':
          return 'Google sign-in was canceled.';
        case 'account-exists-with-different-credential':
          return 'Account already exists with another sign-in method.';
        case 'network-request-failed':
          return 'Network issue. Check internet and try again.';
        case 'google-auth-unsupported':
          return 'Google sign-in is not supported on this platform.';
        case 'missing-google-id-token':
          return 'Google ID token missing. Check OAuth/Firebase setup.';
        case 'missing-google-server-client-id':
          return 'Google Sign-In Android setup incomplete. Add GOOGLE_SERVER_CLIENT_ID and restart app.';
        default:
          return 'Google sign-in failed: ${error.message ?? error.code}';
      }
    }

    final String raw = error.toString();
    if (raw.contains('serverClientId must be provided')) {
      return 'Google Sign-In Android setup incomplete. Add GOOGLE_SERVER_CLIENT_ID and restart app.';
    }
    if (raw.contains('unauthorized-domain')) {
      return 'Add localhost to Firebase Auth Authorized domains.';
    }
    if (raw.contains('canceled') || raw.contains('cancelled')) {
      return 'Google sign-in canceled.';
    }
    return 'Google sign-in failed: $raw';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                              Row(
                                children: <Widget>[
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppPalette.accentLime,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.auto_graph_rounded,
                                      size: 24,
                                      color: AppPalette.primary,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  const StatusBadge(
                                    label: 'AI Copilot',
                                    color: AppPalette.infoBlue,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'FreshTrack AI',
                                style: Theme.of(context).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Predict demand. Automate orders. Reduce waste.',
                                style: Theme.of(context).textTheme.bodyMedium,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.section),
                        MvpCard(
                          margin: EdgeInsets.zero,
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const SectionTitle(
                                  title: 'Sign In',
                                  subtitle: 'Access your cafe workspace',
                                  icon: Icons.login_rounded,
                                ),
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: const InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: Icon(
                                      Icons.mail_outline_rounded,
                                    ),
                                  ),
                                  validator: (String? value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Email is required';
                                    }
                                    if (!value.contains('@')) {
                                      return 'Enter a valid email';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: Icon(
                                      Icons.lock_outline_rounded,
                                    ),
                                  ),
                                  validator: (String? value) {
                                    if (value == null || value.length < 6) {
                                      return 'Password must be at least 6 characters';
                                    }
                                    return null;
                                  },
                                ),
                                if (_errorMessage != null) ...<Widget>[
                                  const SizedBox(height: AppSpacing.sm),
                                  ErrorBanner(message: _errorMessage!),
                                ],
                                const SizedBox(height: AppSpacing.md),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: _isLoading
                                        ? null
                                        : _signInWithEmail,
                                    icon: _isLoading
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(Icons.email_outlined),
                                    label: Text(
                                      _isLoading ? 'Signing in...' : 'Sign In',
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton(
                                    onPressed: _isLoading
                                        ? null
                                        : _signInWithGoogle,
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: Color(0xFFD9E0EA),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.md,
                                        vertical: 12,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        const GoogleBrandIcon(size: 20),
                                        const SizedBox(width: AppSpacing.xs),
                                        Text(
                                          'Sign In with Google',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge
                                              ?.copyWith(
                                                color: AppPalette.neutral700,
                                              ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Align(
                                  alignment: Alignment.center,
                                  child: TextButton(
                                    onPressed: _isLoading
                                        ? null
                                        : _openRegister,
                                    child: const Text(
                                      'New here? Create account',
                                    ),
                                  ),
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
          },
        ),
      ),
    );
  }
}
