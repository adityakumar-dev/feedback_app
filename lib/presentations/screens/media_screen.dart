import 'dart:io';
import 'dart:ui';
import 'package:feedback_app/presentations/bloc/user_steps_bloc/user_step_bloc.dart';
import 'package:feedback_app/presentations/bloc/user_steps_bloc/user_step_event.dart';
import 'package:feedback_app/presentations/bloc/user_steps_bloc/user_step_state.dart';
import 'package:feedback_app/utils/ui/colors.dart';
import 'package:feedback_app/utils/ui/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class MediaScreen extends StatefulWidget {
  const MediaScreen({super.key});

  @override
  State<MediaScreen> createState() => _MediaScreenState();
}

class _MediaScreenState extends State<MediaScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isPicking = false;

  // ─── Pick from gallery (images only) ────────────────────────────────────────
  Future<void> _pickImage() async {
    if (_isPicking) return;
    setState(() => _isPicking = true);
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        context.read<UserStepBloc>().add(AttachmentAdded(file.path));
      }
    } catch (e) {
      if (mounted) _showError('Could not pick image: $e');
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  // ─── Pick from gallery (videos only) ────────────────────────────────────────
  Future<void> _pickVideo() async {
    if (_isPicking) return;
    setState(() => _isPicking = true);
    try {
      final XFile? file = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 5),
      );
      if (file != null && mounted) {
        context.read<UserStepBloc>().add(AttachmentAdded(file.path));
      }
    } catch (e) {
      if (mounted) _showError('Could not pick video: $e');
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  // ─── Capture photo using camera ──────────────────────────────────────────────
  Future<void> _capturePhoto() async {
    if (_isPicking) return;
    setState(() => _isPicking = true);
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        context.read<UserStepBloc>().add(AttachmentAdded(file.path));
      }
    } catch (e) {
      if (mounted) _showError('Could not capture photo: $e');
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  // ─── Capture video using camera ──────────────────────────────────────────────
  Future<void> _captureVideo() async {
    if (_isPicking) return;
    setState(() => _isPicking = true);
    try {
      final XFile? file = await _picker.pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(minutes: 5),
      );
      if (file != null && mounted) {
        context.read<UserStepBloc>().add(AttachmentAdded(file.path));
      }
    } catch (e) {
      if (mounted) _showError('Could not record video: $e');
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.destructive,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  bool _isVideo(String path) {
    final ext = path.split('.').last.toLowerCase();
    return ['mp4', 'mov', 'avi', 'mkv', 'webm'].contains(ext);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserStepBloc, UserStepState>(
      buildWhen: (previous, current) => previous.mediaPath != current.mediaPath,
      builder: (context, state) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Add a screenshot or video",
                style: AppTextStyles.heroDisplay,
              ),
              const SizedBox(height: 8),
              const Text(
                "Visual details help our engineering team reproduce issues faster.",
                style: AppTextStyles.bodyMain,
              ),
              const SizedBox(height: 28),

              // ── Gallery row ────────────────────────────────────────────────
              Text(
                "FROM GALLERY",
                style: AppTextStyles.labelCaps.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MediaOptionButton(
                      title: "Image",
                      icon: Icons.photo_library_outlined,
                      onTap: _pickImage,
                      loading: _isPicking,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MediaOptionButton(
                      title: "Video",
                      icon: Icons.video_library_outlined,
                      onTap: _pickVideo,
                      loading: _isPicking,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ── Camera row ─────────────────────────────────────────────────
              Text(
                "FROM CAMERA",
                style: AppTextStyles.labelCaps.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MediaOptionButton(
                      title: "Take Photo",
                      icon: Icons.photo_camera_outlined,
                      onTap: _capturePhoto,
                      loading: _isPicking,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MediaOptionButton(
                      title: "Record",
                      icon: Icons.videocam_outlined,
                      onTap: _captureVideo,
                      loading: _isPicking,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // ── Attached files preview ─────────────────────────────────────
              if (state.mediaPath.isEmpty)
                _EmptyDropZone()
              else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Attached (${state.mediaPath.length})",
                      style: AppTextStyles.bodyEmphasis.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        for (var i = state.mediaPath.length - 1; i >= 0; i--) {
                          context
                              .read<UserStepBloc>()
                              .add(AttachmentRemoved(i));
                        }
                      },
                      child: Text(
                        "Clear all",
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.destructive,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.mediaPath.length,
                  itemBuilder: (context, index) {
                    final path = state.mediaPath[index];
                    final isVid = _isVideo(path);
                    final file = File(path);
                    final name = path.split('/').last;

                    return Card(
                      color: AppColors.surface,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(
                            color: AppColors.border, width: 0.5),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: isVid
                              ? Container(
                                  width: 48,
                                  height: 48,
                                  color: AppColors.primary.withAlpha(30),
                                  child: const Icon(
                                    Icons.play_circle_outline,
                                    color: AppColors.primary,
                                    size: 28,
                                  ),
                                )
                              : file.existsSync()
                                  ? Image.file(
                                      file,
                                      width: 48,
                                      height: 48,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(
                                        Icons.broken_image_outlined,
                                        color: AppColors.textSecondary,
                                        size: 28,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.photo_outlined,
                                      color: AppColors.primary,
                                      size: 28,
                                    ),
                        ),
                        title: Text(
                          name,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          isVid ? 'Video' : 'Image',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: AppColors.destructive,
                            size: 18,
                          ),
                          onPressed: () {
                            context
                                .read<UserStepBloc>()
                                .add(AttachmentRemoved(index));
                          },
                        ),
                      ),
                    );
                  },
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

// ── Media option button ────────────────────────────────────────────────────────
class _MediaOptionButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool loading;

  const _MediaOptionButton({
    required this.title,
    required this.icon,
    required this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: loading ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: loading
                    ? const Padding(
                        padding: EdgeInsets.all(10),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : Icon(icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(height: 8),
              Text(title, style: AppTextStyles.caption),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty drop zone ────────────────────────────────────────────────────────────
class _EmptyDropZone extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: DashedRectPainter(color: AppColors.border),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_upload_outlined,
              color: AppColors.textSecondary,
              size: 36,
            ),
            const SizedBox(height: 10),
            Text(
              "No files attached yet",
              style: AppTextStyles.bodyEmphasis.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Use the options above to add images or videos",
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Dashed border painter ──────────────────────────────────────────────────────
class DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;

  const DashedRectPainter({
    this.color = AppColors.border,
    this.strokeWidth = 1.0,
    this.gap = 6.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(12),
      ));

    final dashedPath = Path();
    double distance = 0.0;
    for (final PathMetric metric in path.computeMetrics()) {
      while (distance < metric.length) {
        dashedPath.addPath(
          metric.extractPath(distance, distance + gap),
          Offset.zero,
        );
        distance += gap * 2;
      }
    }
    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(DashedRectPainter old) =>
      color != old.color || strokeWidth != old.strokeWidth || gap != old.gap;
}
