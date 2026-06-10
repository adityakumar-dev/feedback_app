import 'package:feedback_app/presentations/bloc/auth_bloc/auth_bloc.dart';
import 'package:feedback_app/presentations/bloc/auth_bloc/auth_event.dart';
import 'package:feedback_app/presentations/bloc/auth_bloc/auth_state.dart';
import 'package:feedback_app/presentations/screens/user_details_screen.dart';
import 'package:feedback_app/utils/constants/app_strings.dart';
import 'package:feedback_app/utils/ui/colors.dart';
import 'package:feedback_app/utils/ui/text_styles.dart';
import 'package:feedback_app/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LoginScreen extends StatefulWidget {
  static const String route = "/login";
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  bool _isPressed = false;

  // Staggered entrance animations
  late final AnimationController _entranceController;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoSlide;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _taglineOpacity;
  late final Animation<double> _buttonOpacity;
  late final Animation<Offset> _buttonSlide;
  late final Animation<double> _disclaimerOpacity;

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    // --- Entrance animation (1400ms total) ---
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // Logo: fade + slide down from top (0ms → 500ms)
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.36, curve: Curves.easeOut),
      ),
    );
    _logoSlide = Tween<double>(begin: -50.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.36, curve: Curves.easeOutCubic),
      ),
    );

    // Title: fade + slide up (200ms → 700ms)
    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.14, 0.50, curve: Curves.easeOut),
      ),
    );
    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.14, 0.50, curve: Curves.easeOutCubic),
          ),
        );

    // Tagline: fade in (350ms → 800ms)
    _taglineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.25, 0.57, curve: Curves.easeOut),
      ),
    );

    // Button: fade + slide up from bottom (500ms → 1100ms)
    _buttonOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.36, 0.79, curve: Curves.easeOut),
      ),
    );
    _buttonSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.36, 0.79, curve: Curves.easeOutCubic),
          ),
        );

    // Disclaimer: fade in (800ms → 1400ms)
    _disclaimerOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.57, 1.0, curve: Curves.easeOut),
      ),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();

    super.dispose();
  }

  void _handleGoogleSignIn() {
    setState(() => _isPressed = true);
    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      setState(() => _isPressed = false);
      context.read<AuthBloc>().add(LoginRequested());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          Navigator.of(context).pushReplacementNamed(UserDetailsScreen.route);
        } else if (state is AuthFailure) {
          setState(() => _isPressed = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.destructive,
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
          // Background glow — emanating from bottom center
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.0, 1.2),
                  radius: 1.4,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.7],
                ),
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),

                  // Animated Logo (centered, slides down)
                  AnimatedBuilder(
                    animation: _entranceController,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _logoOpacity.value,
                        child: Transform.translate(
                          offset: Offset(0, _logoSlide.value),
                          child: Center(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusXl,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.12),
                                    blurRadius: 28,
                                    spreadRadius: 6,
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusXl,
                                ),
                                child: SvgPicture.asset(
                                  AssetsString.appIcon,
                                  width: 160,
                                  height: 160,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const Spacer(flex: 1),

                  // Hero Typography — slide + fade
                  SlideTransition(
                    position: _titleSlide,
                    child: FadeTransition(
                      opacity: _titleOpacity,
                      child: Text(
                        textAlign: TextAlign.center,
                        AppStrings.appTitle,
                        style: AppTextStyles.heroDisplay,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Tagline — fade
                  FadeTransition(
                    opacity: _taglineOpacity,
                    child: Text(
                      AppStrings.appTagline,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMain.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),

                  const Spacer(flex: 3),

                  // Google Sign-In Button — slide up + fade
                  SlideTransition(
                    position: _buttonSlide,
                    child: FadeTransition(
                      opacity: _buttonOpacity,
                      // BlocBuilder so the button reacts to AuthLoading
                      child: BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, authState) {
                          final isLoading = authState is AuthLoading;
                          return GestureDetector(
                            onTapDown: isLoading
                                ? null
                                : (_) => setState(() => _isPressed = true),
                            onTapUp: isLoading
                                ? null
                                : (_) => _handleGoogleSignIn(),
                            onTapCancel: isLoading
                                ? null
                                : () => setState(() => _isPressed = false),
                            child: AnimatedScale(
                              scale: _isPressed && !isLoading ? 0.97 : 1.0,
                              duration: const Duration(milliseconds: 100),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                height: 52,
                                decoration: BoxDecoration(
                                  color: isLoading
                                      ? Colors.white.withAlpha(200)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.border.withValues(alpha: 0.3),
                                    width: 0.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withValues(alpha: isLoading ? 0.05 : 0.12),
                                      blurRadius: 20,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 250),
                                  child: isLoading
                                      // ── Loading state ──────────────────────
                                      ? Row(
                                          key: const ValueKey('loading'),
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.2,
                                                color: AppColors.primary
                                                    .withAlpha(200),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Text(
                                              'Signing in…',
                                              style: AppTextStyles.bodyEmphasis
                                                  .copyWith(
                                                color: const Color(0xFF6B7280),
                                              ),
                                            ),
                                          ],
                                        )
                                      // ── Idle state ─────────────────────────
                                      : Row(
                                          key: const ValueKey('idle'),
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            SvgPicture.asset(
                                              AssetsString.googleIcon,
                                              width: 20,
                                              height: 20,
                                            ),
                                            const SizedBox(width: 12),
                                            Text(
                                              AppStrings.continueWithGoogle,
                                              style: AppTextStyles.bodyEmphasis
                                                  .copyWith(
                                                color: const Color(0xFF1F2937),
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
                  ),

                  const SizedBox(height: 24),

                  // Bottom Disclaimer — fade in
                  FadeTransition(
                    opacity: _disclaimerOpacity,
                    child: Text(
                      AppStrings.deviceOwnerDisclaimer,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
}
