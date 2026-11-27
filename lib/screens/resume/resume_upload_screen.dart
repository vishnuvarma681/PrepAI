import 'package:flutter/material.dart';

import '../../config/theme.dart';
import '../../services/resume_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/primary_button.dart';

/// Lets the user choose a PDF or DOCX resume. The file is validated on the
/// device and kept in memory; it is sent to the backend in Phase 4.
class ResumeUploadScreen extends StatefulWidget {
  const ResumeUploadScreen({super.key});

  @override
  State<ResumeUploadScreen> createState() => _ResumeUploadScreenState();
}

class _ResumeUploadScreenState extends State<ResumeUploadScreen> {
  bool _picking = false;
  String? _error;

  Future<void> _pick() async {
    setState(() {
      _picking = true;
      _error = null;
    });

    try {
      final resume = await ResumeService.instance.pickResume();
      if (!mounted) return;
      setState(() => _picking = false);
      if (resume != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Selected ${resume.fileName}')),
        );
      }
    } on ResumeException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _picking = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Something went wrong while selecting the file.';
        _picking = false;
      });
    }
  }

  void _remove() {
    ResumeService.instance.clear();
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Resume')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListenableBuilder(
              listenable: ResumeService.instance,
              builder: (context, _) {
                final resume = ResumeService.instance.selected;

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (_error != null) ...[
                      ErrorBanner(message: _error!),
                      const SizedBox(height: 16),
                    ],
                    if (resume == null)
                      _EmptyPicker(picking: _picking, onPick: _pick)
                    else
                      _SelectedFileCard(
                        resume: resume,
                        picking: _picking,
                        onReplace: _pick,
                        onRemove: _remove,
                      ),
                    const SizedBox(height: 20),
                    const _InfoCard(),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyPicker extends StatelessWidget {
  const _EmptyPicker({required this.picking, required this.onPick});

  final bool picking;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_upload_outlined,
              size: 56,
              color: AppColors.primaryLight,
            ),
            const SizedBox(height: 16),
            const Text(
              'Choose your resume',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'PDF or DOCX, up to 5 MB',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Choose file',
              icon: Icons.folder_open,
              isLoading: picking,
              onPressed: onPick,
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedFileCard extends StatelessWidget {
  const _SelectedFileCard({
    required this.resume,
    required this.picking,
    required this.onReplace,
    required this.onRemove,
  });

  final ResumeFile resume;
  final bool picking;
  final VoidCallback onReplace;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    resume.isPdf
                        ? Icons.picture_as_pdf_outlined
                        : Icons.description_outlined,
                    color: AppColors.primaryLight,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        resume.fileName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${resume.extension.toUpperCase()} - '
                        '${formatBytes(resume.sizeBytes)}',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.check_circle, color: AppColors.success),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: picking ? null : onReplace,
                    icon: const Icon(Icons.swap_horiz),
                    label: const Text('Replace'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
                    onPressed: picking ? null : onRemove,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good to know',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 10),
            _Bullet('Your resume stays on this device until you run an '
                'analysis. Analysis is added in the next phases.'),
            _Bullet('Use a text-based PDF or DOCX. Scanned images of a '
                'resume cannot be read.'),
            _Bullet('The file is checked here first: type, size (max 5 MB) '
                'and that it is not empty.'),
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.circle, size: 6, color: AppColors.primaryLight),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
