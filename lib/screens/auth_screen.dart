import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/color_constants.dart';
import '../utils/text_styles.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _budgetController = TextEditingController();

  final _nameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _budgetFocusNode = FocusNode();

  bool _isLoginMode = true;
  bool _obscurePassword = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _focusPrimaryField();
  }

  void _focusPrimaryField() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_isLoginMode) {
        _emailFocusNode.requestFocus();
      } else {
        _nameFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _budgetController.dispose();
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _budgetFocusNode.dispose();
    super.dispose();
  }

  String? _validateName(String? val) {
    if (_isLoginMode) return null;
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter your full name';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? _validateEmail(String? val) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter your email address';
    }
    final emailRegex = RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,}$');
    if (!emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? val) {
    final password = val ?? '';
    if (password.isEmpty) {
      return 'Enter your password';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (!_isLoginMode) {
      final hasLetter = RegExp(r'[A-Za-z]').hasMatch(password);
      final hasDigit = RegExp(r'\d').hasMatch(password);
      if (!hasLetter || !hasDigit) {
        return 'Include at least 1 letter and 1 number';
      }
    }
    return null;
  }

  // Budget is now REQUIRED when signing up.
  String? _validateBudget(String? val) {
    if (_isLoginMode) return null;
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter your monthly budget';
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed.isNaN || parsed.isInfinite || parsed <= 0) {
      return 'Enter a valid budget greater than 0';
    }
    return null;
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required IconData prefixIcon,
    required Color onSurfaceColor,
    required Color fieldFillColor,
    String? helperText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      helperText: helperText,
      helperMaxLines: 2,
      helperStyle: TextStyle(
        color: onSurfaceColor.withValues(alpha: 0.65),
        fontSize: 12,
      ),
      labelStyle: TextStyle(
        color: onSurfaceColor.withValues(alpha: 0.75),
        fontWeight: FontWeight.w500,
      ),
      floatingLabelStyle: const TextStyle(
        color: Colors.teal,
        fontWeight: FontWeight.w600,
      ),
      filled: true,
      fillColor: fieldFillColor,
      prefixIcon: Icon(
        prefixIcon,
        color: Colors.teal,
      ),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: onSurfaceColor.withValues(alpha: 0.25),
          width: 1.2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.teal,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.5,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 2,
        ),
      ),
      errorStyle: const TextStyle(
        color: Colors.redAccent,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    final auth = context.read<AuthProvider>();
    String? error;

    if (_isLoginMode) {
      error = await auth.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    } else {
      final budgetText = _budgetController.text.trim();
      final parsedBudget =
          budgetText.isEmpty ? null : double.tryParse(budgetText);
      error = await auth.signUp(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        monthlyBudget:
            (parsedBudget != null && parsedBudget > 0) ? parsedBudget : null,
      );
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkSurface =
        ThemeData.estimateBrightnessForColor(AppColors.surface) ==
            Brightness.dark;
    final onSurfaceColor = isDarkSurface ? Colors.white : Colors.black87;
    final fieldFillColor = isDarkSurface
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.05);

    const inputTextStyle = TextStyle(
      color: Colors.teal,
      fontSize: 16,
      fontWeight: FontWeight.w500,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 56,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  _isLoginMode ? 'Welcome Back' : 'Create Account',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.heading.copyWith(color: onSurfaceColor),
                ),
                const SizedBox(height: 8),
                Text(
                  _isLoginMode
                      ? 'Sign in to manage your expenses and insights.'
                      : 'Set up your profile to start tracking spending.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: onSurfaceColor.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      children: [
                        if (!_isLoginMode) ...[
                          TextFormField(
                            controller: _nameController,
                            focusNode: _nameFocusNode,
                            style: inputTextStyle,
                            cursorColor: Colors.teal,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            onFieldSubmitted: (_) =>
                                _emailFocusNode.requestFocus(),
                            decoration: _buildInputDecoration(
                              label: 'Full Name',
                              prefixIcon: Icons.person_outline,
                              onSurfaceColor: onSurfaceColor,
                              fieldFillColor: fieldFillColor,
                            ),
                            validator: _validateName,
                          ),
                          const SizedBox(height: 16),
                        ],
                        TextFormField(
                          controller: _emailController,
                          focusNode: _emailFocusNode,
                          style: inputTextStyle,
                          cursorColor: Colors.teal,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) =>
                              _passwordFocusNode.requestFocus(),
                          decoration: _buildInputDecoration(
                            label: 'Email',
                            prefixIcon: Icons.email_outlined,
                            onSurfaceColor: onSurfaceColor,
                            fieldFillColor: fieldFillColor,
                          ),
                          validator: _validateEmail,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          focusNode: _passwordFocusNode,
                          style: inputTextStyle,
                          cursorColor: Colors.teal,
                          obscureText: _obscurePassword,
                          textInputAction: _isLoginMode
                              ? TextInputAction.done
                              : TextInputAction.next,
                          onFieldSubmitted: (_) {
                            if (_isLoginMode) {
                              _submit();
                            } else {
                              _budgetFocusNode.requestFocus();
                            }
                          },
                          decoration: _buildInputDecoration(
                            label: 'Password',
                            helperText: _isLoginMode
                                ? null
                                : 'At least 6 characters with 1 letter and 1 number',
                            prefixIcon: Icons.lock_outline,
                            onSurfaceColor: onSurfaceColor,
                            fieldFillColor: fieldFillColor,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: Colors.teal,
                              ),
                              onPressed: () {
                                setState(
                                  () => _obscurePassword = !_obscurePassword,
                                );
                              },
                            ),
                          ),
                          validator: _validatePassword,
                        ),
                        if (!_isLoginMode) ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _budgetController,
                            focusNode: _budgetFocusNode,
                            style: inputTextStyle,
                            cursorColor: Colors.teal,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submit(),
                            decoration: _buildInputDecoration(
                              label: 'Monthly Budget',
                              helperText: 'Enter an amount above 0',
                              prefixIcon: Icons.savings_outlined,
                              onSurfaceColor: onSurfaceColor,
                              fieldFillColor: fieldFillColor,
                            ),
                            validator: _validateBudget,
                          ),
                        ],
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isSubmitting ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              _isLoginMode ? 'Login' : 'Sign Up',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isLoginMode = !_isLoginMode;
                      _formKey.currentState?.reset();
                    });
                    _focusPrimaryField();
                  },
                  child: Text(
                    _isLoginMode
                        ? "Don't have an account? Sign Up"
                        : 'Already have an account? Login',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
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