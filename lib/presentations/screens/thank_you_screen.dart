import 'package:feedback_app/presentations/bloc/auth_bloc/auth_bloc.dart';
import 'package:feedback_app/presentations/bloc/auth_bloc/auth_event.dart';
import 'package:feedback_app/presentations/bloc/user_steps_bloc/user_step_bloc.dart';
import 'package:feedback_app/presentations/bloc/user_steps_bloc/user_step_event.dart';
import 'package:feedback_app/presentations/screens/user_details_screen.dart';
import 'package:feedback_app/presentations/screens/login_screen.dart';
import 'package:feedback_app/utils/ui/colors.dart';
import 'package:feedback_app/utils/ui/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThankYouScreen extends StatefulWidget {
  static const String route = '/thank_you';
  const ThankYouScreen({super.key});

  @override
  State<ThankYouScreen> createState() => _ThankYouScreenState();
}

class _ThankYouScreenState extends State<ThankYouScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _countdownController;

  @override
  void initState() {
    super.initState();
    _countdownController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _countdownController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _redirectToStart();
      }
    });

    _countdownController.forward();
  }

  @override
  void dispose() {
    _countdownController.dispose();
    super.dispose();
  }

  void _redirectToStart() {
    if (mounted) {
      context.read<UserStepBloc>().add(ResetWizardRequested());
      Navigator.of(context).pushReplacementNamed(UserDetailsScreen.route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: _redirectToStart,
        ),
        title: const Text(
          "Feedback",
          style: AppTextStyles.sectionTitle,
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _redirectToStart,
            child: Text(
              "SKIP",
              style: AppTextStyles.labelCaps.copyWith(color: AppColors.primary),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.textSecondary),
            onPressed: () {
              context.read<AuthBloc>().add(LogoutRequested());
              context.read<UserStepBloc>().add(ResetWizardRequested());
              Navigator.of(context).pushReplacementNamed(LoginScreen.route);
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: AppColors.border,
            height: 1.0,
          ),
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Atmospheric glows
            Positioned(
              bottom: 0,
              left: MediaQuery.of(context).size.width * 0.15,
              right: MediaQuery.of(context).size.width * 0.15,
              child: Container(
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.04),
                ),
              ),
            ),

            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Glowing Success Badge
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.success.withValues(alpha: 0.12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.success.withValues(alpha: 0.15),
                            blurRadius: 40,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: AppColors.success,
                        size: 48,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Typography
                    const Text(
                      "Thank You!",
                      style: AppTextStyles.heroDisplay,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Feedback submitted and saved.",
                      style: AppTextStyles.bodyMain,
                    ),
                    const SizedBox(height: 48),

                    // Action buttons
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _redirectToStart,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add),
                          SizedBox(width: 8),
                          Text("Collect Another Entry", style: AppTextStyles.bodyEmphasis),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Cyber Countdown Footer
            Positioned(
              bottom: 24,
              left: 24,
              right: 24,
              child: AnimatedBuilder(
                animation: _countdownController,
                builder: (context, child) {
                  final secondsLeft = (3 * (1.0 - _countdownController.value)).ceil();
                  final progress = 1.0 - _countdownController.value;

                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Redirecting in ${secondsLeft}s…",
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Progress Bar
                      Container(
                        width: 120,
                        height: 3,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(1.5),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: progress,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.5),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
