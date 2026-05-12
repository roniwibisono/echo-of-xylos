/// LoginScreen — email/password auth via Nakama
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xylos_mmorpg/core/constant/app_colors.dart';
import 'package:xylos_mmorpg/core/constant/app_spacing.dart';
import 'package:xylos_mmorpg/core/constant/app_typography.dart';
import 'package:xylos_mmorpg/core/services/nakama_service.dart';
import 'package:xylos_mmorpg/core/di/providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final VoidCallback? onLoginSuccess;
  const LoginScreen({super.key, this.onLoginSuccess});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  bool _isLoading = false;
  String? _error;
  bool _isRegistering = false;
  bool _obscurePass = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _usernameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      await NakamaService.instance.authenticateEmail(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        username: _isRegistering ? _usernameCtrl.text.trim() : null,
        create: _isRegistering,
      );
      await NakamaService.instance.openSocket();
      ref.read(isAuthenticatedProvider.notifier).state = true;
      widget.onLoginSuccess?.call();
    } catch (e) {
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background grid
          CustomPaint(painter: _GridPainter()),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.info.withValues(alpha: 0.15),
                          border: Border.all(color: AppColors.info.withValues(alpha: 0.5), width: 2),
                          boxShadow: [BoxShadow(color: AppColors.info.withValues(alpha: 0.3), blurRadius: 20)],
                        ),
                        child: const Center(
                          child: Text('X', style: TextStyle(fontFamily: 'Orbitron', fontSize: 40,
                              fontWeight: FontWeight.bold, color: AppColors.info)),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text('XYLOS MMORPG', style: AppTypography.titleXL.copyWith(letterSpacing: 4)),
                      const SizedBox(height: AppSpacing.sm),
                      Text('Enter the world of Xylos', style: AppTypography.bodySecondary),
                      const SizedBox(height: AppSpacing.xxl),

                      // Panel
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundSecondary,
                          borderRadius: BorderRadius.circular(AppSpacing.panelRadius),
                          border: Border.all(color: AppColors.panelStroke),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Toggle tabs
                            Row(children: [
                              _Tab('LOGIN', !_isRegistering, () => setState(() => _isRegistering = false)),
                              const SizedBox(width: AppSpacing.sm),
                              _Tab('REGISTER', _isRegistering, () => setState(() => _isRegistering = true)),
                            ]),
                            const SizedBox(height: AppSpacing.xl),

                            if (_isRegistering) ...[
                              _Field('Username', _usernameCtrl, Icons.person),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            _Field('Email', _emailCtrl, Icons.email,
                                keyboardType: TextInputType.emailAddress),
                            const SizedBox(height: AppSpacing.md),
                            _Field('Password', _passwordCtrl, Icons.lock,
                                obscure: _obscurePass,
                                suffix: IconButton(
                                  icon: Icon(_obscurePass ? Icons.visibility : Icons.visibility_off,
                                      color: AppColors.textMuted, size: 20),
                                  onPressed: () => setState(() => _obscurePass = !_obscurePass),
                                )),
                            const SizedBox(height: AppSpacing.lg),

                            if (_error != null) ...[
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: AppColors.danger.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                                  border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
                                ),
                                child: Text(_error!, style: AppTypography.bodySmall.copyWith(color: AppColors.danger)),
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],

                            _SubmitButton(
                              label: _isRegistering ? 'CREATE ACCOUNT' : 'ENTER XYLOS',
                              isLoading: _isLoading,
                              onTap: _submit,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xl),
                      Text('v0.1.0 Alpha — Echo of Xylos', style: AppTypography.caption),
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

class _Tab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _Tab(this.label, this.active, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: active ? AppColors.info.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(
              color: active ? AppColors.info.withValues(alpha: 0.5) : AppColors.panelStroke,
            ),
          ),
          child: Text(label, textAlign: TextAlign.center,
              style: AppTypography.button.copyWith(
                color: active ? AppColors.info : AppColors.textMuted,
                fontSize: 12,
              )),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final IconData icon;
  final bool obscure;
  final TextInputType keyboardType;
  final Widget? suffix;

  const _Field(this.hint, this.controller, this.icon, {
    this.obscure = false, this.keyboardType = TextInputType.text, this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: AppTypography.bodyPrimary,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTypography.bodySecondary,
        prefixIcon: Icon(icon, color: AppColors.textMuted, size: 18),
        suffixIcon: suffix,
        filled: true,
        fillColor: AppColors.backgroundPrimary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          borderSide: const BorderSide(color: AppColors.panelStroke),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          borderSide: const BorderSide(color: AppColors.panelStroke),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          borderSide: const BorderSide(color: AppColors.info, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback onTap;
  const _SubmitButton({required this.label, required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.info.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: AppColors.info.withValues(alpha: 0.6)),
        ),
        child: isLoading
            ? const Center(child: SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.info)))
            : Text(label, textAlign: TextAlign.center, style: AppTypography.button.copyWith(color: AppColors.info)),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x0A4DA3FF)..strokeWidth = 1;
    const step = 40.0;
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }
  @override
  bool shouldRepaint(_) => false;
}
