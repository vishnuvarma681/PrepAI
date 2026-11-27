import 'package:flutter/material.dart';

import '../../config/theme.dart';
import '../../models/ats_result.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/resume_service.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/score_ring.dart';

class AtsScreen extends StatefulWidget {
  const AtsScreen({super.key});

  @override
  State<AtsScreen> createState() => _AtsScreenState();
}

class _AtsScreenState extends State<AtsScreen> {
  final _jobDescription = TextEditingController();
  bool _picking = false;
  bool _loading = false;
  String? _error;
  AtsResult? _result;

  @override
  void dispose() {
    _jobDescription.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    setState(() {
      _picking = true;
      _error = null;
    });
    String? error;
    try {
      await ResumeService.instance.pickResume();
    } on ResumeException catch (e) {
      error = e.message;
    }
    if (!mounted) return;
    setState(() {
      _picking = false;
      _error = error;
    });
  }

  Future<void> _analyze() async {
    final resume = ResumeService.instance.selected;
    final jd = _jobDescription.text.trim();

    if (resume == null) {
      setState(() => _error = 'Choose your resume first.');
      return;
    }
    if (jd.length < 30) {
      setState(
        () => _error = 'Paste a longer job description (at least 30 characters).',
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });

    try {
      final result = await ApiService.instance.scoreAts(
        resume: resume,
        jobDescription: jd,
      );
      if (!mounted) return;
      setState(() {
        _result = result;
        _loading = false;
      });
      await _save(resume.fileName, jd, result);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _save(String fileName, String jd, AtsResult result) async {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await FirestoreService.instance.saveAnalysis(
        uid: uid,
        fileName: fileName,
        jobDescription: jd,
        result: result,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Result could not be saved to history.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ATS Score')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListenableBuilder(
              listenable: ResumeService.instance,
              builder: (context, _) {
                final resume = ResumeService.instance.selected;
                final busy = _picking || _loading;

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (_error != null) ...[
                      ErrorBanner(message: _error!),
                      const SizedBox(height: 16),
                    ],
                    OutlinedButton.icon(
                      onPressed: busy ? null : _pick,
                      icon: const Icon(Icons.upload_file),
                      label: Text(
                        resume?.fileName ?? 'Choose resume (PDF or DOCX)',
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _jobDescription,
                      enabled: !_loading,
                      minLines: 5,
                      maxLines: 8,
                      maxLength: 8000,
                      decoration: const InputDecoration(
                        labelText: 'Job description',
                        hintText: 'Paste the job description here',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(
                      label: 'Analyze',
                      icon: Icons.speed,
                      isLoading: _loading,
                      onPressed: _picking ? null : _analyze,
                    ),
                    if (_loading) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'Analyzing... this can take up to a minute.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                    if (_result != null) ...[
                      const SizedBox(height: 28),
                      _ResultView(result: _result!),
                    ],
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

class _ResultView extends StatelessWidget {
  const _ResultView({required this.result});

  final AtsResult result;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(child: ScoreRing(score: result.atsScore)),
        const SizedBox(height: 16),
        if (result.summary.isNotEmpty)
          Text(result.summary, style: const TextStyle(height: 1.4)),
        _Chips(
          title: 'Matched keywords',
          items: result.matchedKeywords,
          color: AppColors.success,
        ),
        _Chips(
          title: 'Missing keywords',
          items: result.missingKeywords,
          color: AppColors.error,
        ),
        _Bullets(title: 'Strengths', items: result.strengths),
        _Bullets(title: 'Weaknesses', items: result.weaknesses),
        _Bullets(title: 'Recommendations', items: result.recommendations),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 10),
        child: Text(
          text,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      );
}

class _Chips extends StatelessWidget {
  const _Chips({required this.title, required this.items, required this.color});

  final String title;
  final List<String> items;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in items)
              Chip(
                label: Text(item),
                backgroundColor: color.withValues(alpha: 0.15),
                side: BorderSide(color: color.withValues(alpha: 0.5)),
              ),
          ],
        ),
      ],
    );
  }
}

class _Bullets extends StatelessWidget {
  const _Bullets({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 6, right: 10),
                  child: Icon(Icons.circle, size: 6, color: AppColors.primaryLight),
                ),
                Expanded(child: Text(item, style: const TextStyle(height: 1.4))),
              ],
            ),
          ),
      ],
    );
  }
}
