// ============================================================
// FILE: lib/screens/login_screen.dart
// PROJECT: E-Kitaab – AI-Powered Online Book Store
// SCREEN 2 OF 7: Login / Signup Screen
// DESCRIPTION: Modern UI with email/password validation,
//              toggle between Login and Signup modes,
//              and social login buttons (Google, Facebook).
// NAVIGATION: GoRouter → navigates to '/home' on success
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  // ── Form Key for validation ──────────────────────────────
  final _formKey = GlobalKey<FormState>();

  // ── Text Controllers ─────────────────────────────────────
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController     = TextEditingController(); // Signup only

  // ── State Variables ──────────────────────────────────────
  bool _isLoginMode    = true;  // Toggle: Login ↔ Signup
  bool _obscurePassword = true;  // Show/hide password
  bool _isLoading      = false;  // Loading spinner on button

  // ── Animation controller for mode switch ─────────────────
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeIn),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    // Dispose all controllers to free memory
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _animController.dispose();
    super.dispose();
  }

  // ── Toggle between Login and Signup mode ─────────────────
  void _toggleMode() {
    setState(() {
      _isLoginMode = !_isLoginMode;
      _formKey.currentState?.reset();
    });
    // Re-run fade animation on toggle
    _animController.reset();
    _animController.forward();
  }

  // ── Handle Login / Signup button press ───────────────────
  Future<void> _handleSubmit() async {
    // Validate form fields first
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Simulate a network call (replace with real auth later)
    await Future.delayed(const Duration(seconds: 2));

    setState(() => _isLoading = false);

    // Navigate to Home Screen using GoRouter
    if (mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ── Background gradient ────────────────────────────
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF003333), // Very dark teal
              Color(0xFF1A1A2E), // Dark navy
              Color(0xFF16213E), // Darker navy
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),

                  // ── Logo & App Name ────────────────────
                  _buildLogoSection(),

                  const SizedBox(height: 36),

                  // ── Login / Signup Card ────────────────
                  _buildFormCard(),

                  const SizedBox(height: 24),

                  // ── Divider with "OR" ──────────────────
                  _buildDivider(),

                  const SizedBox(height: 20),

                  // ── Social Login Buttons ───────────────
                  _buildSocialButtons(),

                  const SizedBox(height: 28),

                  // ── Toggle Login ↔ Signup ──────────────
                  _buildToggleText(),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Widget: Logo at top ──────────────────────────────────
  Widget _buildLogoSection() {
    return Column(
      children: [
        // Small book icon circle
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF004D40),
            border: Border.all(color: const Color(0xFFFFD700), width: 2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFD700).withOpacity(0.25),
                blurRadius: 20,
                spreadRadius: 4,
              ),
            ],
          ),
          child: const Icon(
            Icons.menu_book_rounded,
            color: Color(0xFFFFD700),
            size: 36,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'E-Kitaab',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Color(0xFFFFD700),
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _isLoginMode ? 'Welcome Back! 👋' : 'Create Account 📚',
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 14,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  // ── Widget: Form Card (Login / Signup fields) ─────────────
  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        // Semi-transparent card background
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Tab indicator: Login / Signup ──────────
            _buildTabIndicator(),

            const SizedBox(height: 24),

            // ── Name field (Signup only) ───────────────
            if (!_isLoginMode) ...[
              _buildTextField(
                controller: _nameController,
                label: 'Full Name',
                icon: Icons.person_outline,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Name required';
                  if (val.length < 3) return 'Name too short';
                  return null;
                },
              ),
              const SizedBox(height: 16),
            ],

            // ── Email field ────────────────────────────
            _buildTextField(
              controller: _emailController,
              label: 'Email Address',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (val) {
                if (val == null || val.isEmpty) return 'Email required';
                // Basic email regex validation
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$')
                    .hasMatch(val)) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // ── Password field ─────────────────────────
            _buildTextField(
              controller: _passwordController,
              label: 'Password',
              icon: Icons.lock_outline,
              isPassword: true,
              validator: (val) {
                if (val == null || val.isEmpty) return 'Password required';
                if (val.length < 6) return 'Min 6 characters required';
                return null;
              },
            ),

            // ── Forgot Password (Login mode only) ──────
            if (_isLoginMode) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    // TODO: Implement forgot password
                  },
                  child: const Text(
                    'Forgot Password?',
                    style: TextStyle(
                      color: Color(0xFFFFD700),
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ] else
              const SizedBox(height: 20),

            // ── Submit Button ──────────────────────────
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  // ── Widget: Login / Signup Tab Indicator ─────────────────
  Widget _buildTabIndicator() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _tabButton('Login', _isLoginMode),
          _tabButton('Sign Up', !_isLoginMode),
        ],
      ),
    );
  }

  // ── Helper: Single tab button ─────────────────────────────
  Widget _tabButton(String label, bool isActive) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if ((label == 'Login') != _isLoginMode) _toggleMode();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive
                ? const Color(0xFFFFD700)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive ? Colors.black : Colors.white54,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  // ── Widget: Reusable Text Field ───────────────────────────
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? _obscurePassword : false,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: const Color(0xFFFFD700), size: 20),

        // Show/hide password toggle
        suffixIcon: isPassword
            ? IconButton(
          icon: Icon(
            _obscurePassword
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: Colors.white38,
            size: 20,
          ),
          onPressed: () =>
              setState(() => _obscurePassword = !_obscurePassword),
        )
            : null,

        // Field border styling
        filled: true,
        fillColor: Colors.white.withOpacity(0.07),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
          const BorderSide(color: Color(0xFFFFD700), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        errorStyle: const TextStyle(color: Colors.redAccent),
      ),
    );
  }

  // ── Widget: Submit Button (Login / Sign Up) ───────────────
  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleSubmit,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFD700),
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 6,
          shadowColor: const Color(0xFFFFD700).withOpacity(0.4),
        ),
        child: _isLoading
            ? const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: Colors.black54,
          ),
        )
            : Text(
          _isLoginMode ? 'Login' : 'Create Account',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  // ── Widget: OR Divider ────────────────────────────────────
  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(
          child: Divider(color: Colors.white.withOpacity(0.15), thickness: 1),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'OR',
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Divider(color: Colors.white.withOpacity(0.15), thickness: 1),
        ),
      ],
    );
  }

  // ── Widget: Social Login Buttons ──────────────────────────
  Widget _buildSocialButtons() {
    return Row(
      children: [
        // Google button
        Expanded(
          child: _socialButton(
            label: 'Google',
            icon: Icons.g_mobiledata_rounded,
            iconColor: Colors.redAccent,
            onTap: () {
              // TODO: Implement Google Sign-In
            },
          ),
        ),
        const SizedBox(width: 14),
        // Facebook button
        Expanded(
          child: _socialButton(
            label: 'Facebook',
            icon: Icons.facebook_rounded,
            iconColor: const Color(0xFF1877F2),
            onTap: () {
              // TODO: Implement Facebook Sign-In
            },
          ),
        ),
      ],
    );
  }

  // ── Helper: Single social button ─────────────────────────
  Widget _socialButton({
    required String label,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Widget: Toggle Login ↔ Signup text ────────────────────
  Widget _buildToggleText() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _isLoginMode
              ? "Don't have an account? "
              : "Already have an account? ",
          style: const TextStyle(color: Colors.white38, fontSize: 13),
        ),
        GestureDetector(
          onTap: _toggleMode,
          child: Text(
            _isLoginMode ? 'Sign Up' : 'Login',
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}