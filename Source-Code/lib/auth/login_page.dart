import 'package:material_ui/material_ui.dart';

import 'auth_service.dart';

const _loginInk = Color(0xFF172B25);
const _loginGreen = Color(0xFF27745B);
const _loginMuted = Color(0xFF75817B);

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.onAuthenticated,
    this.authServiceFactory,
  });

  final void Function(BuildContext context, String accessToken, String email)
  onAuthenticated;
  final AuthService Function()? authServiceFactory;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  late final AuthService _authService;

  bool _createAccount = false;
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _authService = widget.authServiceFactory?.call() ?? AuthService();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _authService.close();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      final result = await _authService.authenticate(
        email: _emailController.text,
        password: _passwordController.text,
        createAccount: _createAccount,
      );
      if (!mounted) return;
      widget.onAuthenticated(context, result.accessToken, result.email);
    } on AuthApiException catch (exception) {
      if (!mounted) return;
      setState(() => _error = exception.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _toggleMode() {
    setState(() {
      _createAccount = !_createAccount;
      _error = null;
    });
    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 30),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F0E8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.shopping_basket_outlined,
                        color: _loginGreen,
                        size: 30,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Shopping Price Per Unit',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _loginInk,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 36),
                  Text(
                    _createAccount ? 'Create your account' : 'Welcome back',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _loginInk,
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.9,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    _createAccount
                        ? 'Sign up to get started with smarter comparisons.'
                        : 'Sign in to continue comparing value with confidence.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _loginMuted,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D172B25),
                          blurRadius: 24,
                          offset: Offset(0, 9),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _FieldLabel('EMAIL'),
                          const SizedBox(height: 7),
                          TextFormField(
                            key: const Key('login-email'),
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            decoration: _decoration(
                              hint: 'you@example.com',
                              prefixIcon: Icons.mail_outline_rounded,
                            ),
                            validator: _validateEmail,
                          ),
                          const SizedBox(height: 18),
                          const _FieldLabel('PASSWORD'),
                          const SizedBox(height: 7),
                          TextFormField(
                            key: const Key('login-password'),
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: _createAccount
                                ? TextInputAction.next
                                : TextInputAction.done,
                            autofillHints: [
                              _createAccount
                                  ? AutofillHints.newPassword
                                  : AutofillHints.password,
                            ],
                            onFieldSubmitted: (_) {
                              if (!_createAccount) _submit();
                            },
                            decoration:
                                _decoration(
                                  hint: 'Enter your password',
                                  prefixIcon: Icons.lock_outline_rounded,
                                ).copyWith(
                                  suffixIcon: IconButton(
                                    tooltip: _obscurePassword
                                        ? 'Show password'
                                        : 'Hide password',
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: _loginMuted,
                                      size: 20,
                                    ),
                                  ),
                                ),
                            validator: _validatePassword,
                          ),
                          if (_createAccount) ...[
                            const SizedBox(height: 18),
                            const _FieldLabel('CONFIRM PASSWORD'),
                            const SizedBox(height: 7),
                            TextFormField(
                              key: const Key('login-confirm-password'),
                              controller: _confirmPasswordController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              decoration: _decoration(
                                hint: 'Enter your password again',
                                prefixIcon: Icons.lock_outline_rounded,
                              ),
                              validator: (value) {
                                if (value != _passwordController.text) {
                                  return 'Passwords do not match.';
                                }
                                return null;
                              },
                            ),
                          ],
                          if (_error != null) ...[
                            const SizedBox(height: 16),
                            Text(
                              _error!,
                              key: const Key('login-error'),
                              style: const TextStyle(
                                color: Color(0xFFB3261E),
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                          const SizedBox(height: 22),
                          SizedBox(
                            height: 54,
                            child: FilledButton(
                              key: const Key('login-submit'),
                              onPressed: _isSubmitting ? null : _submit,
                              style: FilledButton.styleFrom(
                                backgroundColor: _loginGreen,
                                disabledBackgroundColor: _loginGreen.withValues(
                                  alpha: 0.6,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              child: _isSubmitting
                                  ? const SizedBox(
                                      width: 21,
                                      height: 21,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      _createAccount
                                          ? 'Create account'
                                          : 'Sign in',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  _createAccount
                                      ? 'Already have an account?'
                                      : 'New to the app?',
                                  style: const TextStyle(
                                    color: _loginMuted,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _isSubmitting ? null : _toggleMode,
                                child: Text(
                                  _createAccount ? 'Sign in' : 'Create account',
                                  style: const TextStyle(
                                    color: _loginGreen,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Your password is securely hashed before it is stored.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _loginMuted,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email address.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Enter your password.';
    if (_createAccount && value.length < 8) {
      return 'Use at least 8 characters.';
    }
    return null;
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: _loginMuted,
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.7,
      ),
    );
  }
}

InputDecoration _decoration({
  required String hint,
  required IconData prefixIcon,
}) {
  return InputDecoration(
    hintText: hint,
    prefixIcon: Icon(prefixIcon, color: _loginMuted, size: 20),
    filled: true,
    fillColor: const Color(0xFFF7F8F6),
    contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFE5EAE5)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFE5EAE5)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: _loginGreen, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFB3261E)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFB3261E), width: 1.5),
    ),
  );
}
