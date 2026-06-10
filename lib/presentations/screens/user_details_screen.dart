import 'dart:ui';
import 'package:feedback_app/presentations/bloc/auth_bloc/auth_bloc.dart';
import 'package:feedback_app/presentations/bloc/auth_bloc/auth_event.dart';
import 'package:feedback_app/presentations/bloc/feedback_bloc/feedback_bloc.dart';
import 'package:feedback_app/presentations/bloc/feedback_bloc/feedback_event.dart';
import 'package:feedback_app/presentations/bloc/feedback_bloc/feedback_state.dart';
import 'package:feedback_app/presentations/bloc/user_steps_bloc/user_step_bloc.dart';
import 'package:feedback_app/presentations/bloc/user_steps_bloc/user_step_event.dart';
import 'package:feedback_app/presentations/bloc/user_steps_bloc/user_step_state.dart';
import 'package:feedback_app/presentations/screens/login_screen.dart';
import 'package:feedback_app/presentations/screens/thank_you_screen.dart';
import 'package:feedback_app/presentations/screens/bug_description.dart';
import 'package:feedback_app/presentations/screens/media_screen.dart';
import 'package:feedback_app/utils/ui/colors.dart';
import 'package:feedback_app/utils/ui/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_filex/open_filex.dart';

class UserDetailsScreen extends StatefulWidget {
  static const String route = "/user_details";
  const UserDetailsScreen({super.key});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  late final PageController _pageController;

  // Step 1 Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();

    final initialState = context.read<UserStepBloc>().state;
    _pageController = PageController(initialPage: initialState.currentStep - 1);

    _nameController.text = initialState.name;
    _emailController.text = initialState.email;
    _phoneController.text = initialState.phone;

    _nameController.addListener(_onContactChanged);
    _emailController.addListener(_onContactChanged);
    _phoneController.addListener(_onContactChanged);
  }

  void _onContactChanged() {
    context.read<UserStepBloc>().add(
      ContactInfoChanged(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
      ),
    );
  }

  @override
  void dispose() {
    _nameController.removeListener(_onContactChanged);
    _emailController.removeListener(_onContactChanged);
    _phoneController.removeListener(_onContactChanged);

    _pageController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _goBack() {
    context.read<UserStepBloc>().add(PreviousStepRequested());
  }

  void _logout() {
    context.read<AuthBloc>().add(LogoutRequested());
    Navigator.of(context).pushReplacementNamed(LoginScreen.route);
  }

  void _exportCsv() {
    context.read<FeedbackBloc>().add(const ExportCsvRequested());
  }

  void _showSnackBar(String message, {Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color ?? AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showError(String message) {
    _showSnackBar(message, color: AppColors.destructive);
  }

  void _onNextPressed() {
    context.read<UserStepBloc>().add(NextStepRequested());
  }

  void _submitFeedback() {
    context.read<UserStepBloc>().add(SubmitFeedbackRequested());
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // ── UserStepBloc listener ────────────────────────────────────────────
        BlocListener<UserStepBloc, UserStepState>(
          listenWhen: (previous, current) =>
              previous.currentStep != current.currentStep ||
              previous.errorMessage != current.errorMessage,
          listener: (context, state) {
            if (state.errorMessage != null) {
              _showError(state.errorMessage!);
            }
            if (state.currentStep == 4) {
              Navigator.of(context).pushReplacementNamed(ThankYouScreen.route);
              return;
            }
            final pageIndex = state.currentStep - 1;
            if (_pageController.hasClients &&
                _pageController.page?.round() != pageIndex) {
              _pageController.animateToPage(
                pageIndex,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }
          },
        ),
        // ── FeedbackBloc listener (CSV export) ───────────────────────────────
        BlocListener<FeedbackBloc, FeedbackState>(
          listener: (context, state) {
            if (state is FeedbackExportSuccess) {
              // Reset BLoC first so it doesn't re-trigger
              context.read<FeedbackBloc>().add(const FeedbackEventReset());

              // Show persistent snackbar with "Open File" action
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.check_circle_outline,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'CSV saved to Downloads',
                          style: AppTextStyles.caption.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: const Color(0xFF22C55E),
                  behavior: SnackBarBehavior.floating,
                  margin: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  // Keep it visible so user can tap Open
                  duration: const Duration(seconds: 8),
                  action: SnackBarAction(
                    label: 'Open File',
                    textColor: Colors.white,
                    onPressed: () {
                      // Triggers Android's native "Open with" chooser
                      OpenFilex.open(
                        state.filePath,
                        type: 'text/csv',
                      );
                    },
                  ),
                ),
              );
            } else if (state is FeedbackAuthDenied) {
              _showSnackBar(
                '🔒 Authentication required to export',
                color: AppColors.destructive,
              );
              context.read<FeedbackBloc>().add(const FeedbackEventReset());
            } else if (state is FeedbackExportFailure) {
              _showError(state.message);
              context.read<FeedbackBloc>().add(const FeedbackEventReset());
            }
          },
        ),
      ],
      child: BlocBuilder<UserStepBloc, UserStepState>(
        builder: (context, stepState) {
          return BlocBuilder<FeedbackBloc, FeedbackState>(
            builder: (context, exportState) {
              final isExporting = exportState is FeedbackExporting;
              return Scaffold(
                backgroundColor: AppColors.background,
                appBar: AppBar(
                  backgroundColor: AppColors.background,
                  elevation: 0,
                  leading: stepState.currentStep > 1
                      ? IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppColors.primary,
                          ),
                          onPressed: _goBack,
                        )
                      : null,
                  title: const Text("Feedback", style: AppTextStyles.sectionTitle),
                  centerTitle: true,
                  actions: [
                    // ── CSV Export Button ──────────────────────────────────
                    Tooltip(
                      message: 'Export all feedback as CSV',
                      child: isExporting
                          ? const Padding(
                              padding: EdgeInsets.all(14),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              ),
                            )
                          : IconButton(
                              icon: const Icon(
                                Icons.file_download_outlined,
                                color: AppColors.primary,
                              ),
                              onPressed: _exportCsv,
                            ),
                    ),
                    // ── Logout Button ─────────────────────────────────────
                    IconButton(
                      icon: const Icon(
                        Icons.logout,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: _logout,
                    ),
                  ],
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(1.0),
                    child: Container(color: AppColors.border, height: 1.0),
                  ),
                ),
                body: SafeArea(
                  child: Column(
                    children: [
                      // Step Indicator Row
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: List.generate(4, (index) {
                                final isCurrent = index + 1 == stepState.currentStep;
                                final isPassed = index + 1 < stepState.currentStep;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin: const EdgeInsets.only(right: 8),
                                  height: 6,
                                  width: isCurrent ? 28 : 8,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(3),
                                    color: isCurrent
                                        ? AppColors.primary
                                        : (isPassed
                                              ? AppColors.primary.withValues(alpha: 0.5)
                                              : AppColors.border),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "Step ${stepState.currentStep} of 4",
                              style: AppTextStyles.labelCaps.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Main steps PageView
                      Expanded(
                        child: PageView(
                          controller: _pageController,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            // Step 1: User Details
                            _buildStep1(),

                            // Step 2: Bug Description
                            const BugDescription(),

                            // Step 3: Attach Media
                            const MediaScreen(),
                          ],
                        ),
                      ),

                      // Persistent bottom navigation action area
                      _buildBottomNav(stepState),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // --- Step 1 View ---
  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Who is reporting?", style: AppTextStyles.sectionTitle),
          const SizedBox(height: 8),
          const Text(
            "Provide your details so we can follow up with you on the progress of this report.",
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 32),
          Form(
            key: const Key('step1_form'),
            child: Column(
              children: [
                FocusableInputField(
                  controller: _nameController,
                  hintText: "Full Name",
                  prefixIcon: Icons.person_outline,
                ),
                const SizedBox(height: 16),
                FocusableInputField(
                  controller: _emailController,
                  hintText: "Email Address",
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                FocusableInputField(
                  controller: _phoneController,
                  hintText: "Phone Number",
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Privacy Info Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.security,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Data Privacy",
                        style: AppTextStyles.bodyEmphasis.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Your information is encrypted and only used for internal triaging processes.",
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // --- Bottom Navigation Actions ---
  Widget _buildBottomNav(UserStepState state) {
    final padding = MediaQuery.of(context).padding;
    return Container(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 16 + padding.bottom),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.8),
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 1.0),
        ),
      ),
      child: state.currentStep < 3
          ? Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    foregroundColor: AppColors.primary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: _onNextPressed,
                  child: const Row(
                    children: [
                      Text("Next", style: AppTextStyles.bodyEmphasis),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 20),
                    ],
                  ),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    onPressed: _submitFeedback,
                    child: const Text(
                      "Submit Feedback",
                      style: AppTextStyles.bodyEmphasis,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: AppColors.border,
                        width: 1.0,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _submitFeedback,
                    child: Text(
                      "Skip — no media",
                      style: AppTextStyles.bodyEmphasis.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

// --- Custom focusable widgets ---

class FocusableInputField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final TextInputType keyboardType;

  const FocusableInputField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.keyboardType = TextInputType.text,
  });

  @override
  State<FocusableInputField> createState() => _FocusableInputFieldState();
}

class _FocusableInputFieldState extends State<FocusableInputField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) {
        setState(() {
          _isFocused = _focusNode.hasFocus;
        });
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: _isFocused
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ]
            : [],
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: _focusNode,
        keyboardType: widget.keyboardType,
        style: AppTextStyles.bodyMain.copyWith(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
          ),
          prefixIcon: Icon(
            widget.prefixIcon,
            color: _isFocused ? AppColors.primary : AppColors.textSecondary,
          ),
          filled: true,
          fillColor: AppColors.inputFill,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }

}
