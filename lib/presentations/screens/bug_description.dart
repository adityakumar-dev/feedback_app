import 'package:feedback_app/presentations/bloc/user_steps_bloc/user_step_bloc.dart';
import 'package:feedback_app/presentations/bloc/user_steps_bloc/user_step_event.dart';
import 'package:feedback_app/presentations/bloc/user_steps_bloc/user_step_state.dart';
import 'package:feedback_app/utils/ui/colors.dart';
import 'package:feedback_app/utils/ui/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BugDescription extends StatefulWidget {
  const BugDescription({super.key});

  @override
  State<BugDescription> createState() => _BugDescriptionState();
}

class _BugDescriptionState extends State<BugDescription> {
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    final initialState = context.read<UserStepBloc>().state;
    _descriptionController = TextEditingController(text: initialState.bugDescription);
    _descriptionController.addListener(_onDescriptionChanged);
  }

  void _onDescriptionChanged() {
    context.read<UserStepBloc>().add(BugDescriptionChanged(_descriptionController.text));
  }

  @override
  void dispose() {
    _descriptionController.removeListener(_onDescriptionChanged);
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserStepBloc, UserStepState>(
      buildWhen: (previous, current) => previous.bugDescription != current.bugDescription,
      builder: (context, state) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Describe the issue",
                style: AppTextStyles.sectionTitle,
              ),
              const SizedBox(height: 8),
              const Text(
                "Provide as much detail as possible to help our team reproduce and fix the bug quickly.",
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 32),
              FocusableTextarea(
                controller: _descriptionController,
                hintText: "Describe the bug in detail...",
                charCount: state.bugDescription.length,
              ),
              const SizedBox(height: 32),
              // Pro Tip Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border.withValues(alpha: 0.5), width: 1),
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
                        Icons.lightbulb_outline,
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
                            "Pro Tip",
                            style: AppTextStyles.bodyEmphasis.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Mentioning the specific page URL or browser version helps us triage 40% faster.",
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
      },
    );
  }
}

class FocusableTextarea extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final int charCount;

  const FocusableTextarea({
    super.key,
    required this.controller,
    required this.hintText,
    required this.charCount,
  });

  @override
  State<FocusableTextarea> createState() => _FocusableTextareaState();
}

class _FocusableTextareaState extends State<FocusableTextarea> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isFocused
              ? AppColors.primary
              : AppColors.border.withValues(alpha: 0.5),
          width: _isFocused ? 1.5 : 1.0,
        ),
        boxShadow: _isFocused
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              maxLines: 8,
              minLines: 5,
              style: AppTextStyles.bodyMain.copyWith(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary.withValues(alpha: 0.7),
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Divider(
            height: 1,
            color: AppColors.border.withValues(alpha: 0.5),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  "${widget.charCount} characters",
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
