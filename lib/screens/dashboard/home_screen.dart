import 'package:flutter/material.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../models/activity_item.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/resume_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/activity_tile.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/shortcut_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<ActivityItem>> _activityFuture;

  @override
  void initState() {
    super.initState();

    final user = AuthService.instance.currentUser;

    if (user != null) {
      FirestoreService.instance
          .ensureUserProfile(user)
          .catchError((Object e) {
        debugPrint('ensureUserProfile failed: $e');
      });
    }

    _activityFuture = _loadActivity();
  }

  Future<List<ActivityItem>> _loadActivity() {
    final user = AuthService.instance.currentUser;
    if (user == null) return Future.value(<ActivityItem>[]);
    return FirestoreService.instance.getRecentActivity(user.uid);
  }

  Future<void> _refresh() async {
    final future = _loadActivity();

    setState(() {
      _activityFuture = future;
    });

    await future;
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;

    if (user == null) {
      return Scaffold(
        body: Center(
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(180, 48),
            ),
            onPressed: () {
              Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.login,
                    (r) => false,
              );
            },
            child: const Text('Sign in'),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('PrepAI'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.profile);
            },
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.settings);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: StreamBuilder<UserProfile?>(
              stream: FirestoreService.instance.watchProfile(user.uid),
              builder: (context, snapshot) {
                final profile = snapshot.data;

                final name = (profile?.name.isNotEmpty ?? false)
                    ? profile!.name
                    : (user.displayName ?? 'there');

                final email = profile?.email ?? user.email ?? '';

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView(
                    physics:
                    const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        'Welcome back,',
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        name,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 20),

                      if (snapshot.hasError) ...[
                        const ErrorBanner(
                          message:
                          'Could not load your profile. Check your connection and Firestore rules.',
                        ),
                        const SizedBox(height: 16),
                      ],

                      _ProfileCard(
                        name: name,
                        email: email,
                        memberSince: profile?.createdAt,
                      ),

                      const _SectionHeader('Quick actions'),

                      _buildShortcuts(context),

                      const _SectionHeader('Your resume'),

                      const _ResumeCard(),

                      const _SectionHeader('Recent activity'),

                      _buildActivity(),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShortcuts(BuildContext context) {
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate:
      const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260,
        mainAxisExtent: 160,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      children: [
        ShortcutCard(
          icon: Icons.description_outlined,
          title: 'Resume Analysis',
          subtitle: 'Upload your resume',
          onTap: () {
            Navigator.of(context).pushNamed(AppRoutes.resumeUpload);
          },
        ),
        ShortcutCard(
          icon: Icons.speed,
          title: 'ATS Scoring',
          subtitle: 'Score it against a job description',
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.ats),
        ),
        const ShortcutCard(
          icon: Icons.auto_fix_high,
          title: 'Improve Resume',
          subtitle: 'Fix weak points and optimize bullets',
        ),
        const ShortcutCard(
          icon: Icons.mic_none,
          title: 'Start Interview',
          subtitle: 'Practice with an AI voice interviewer',
        ),
      ],
    );
  }

  Widget _buildActivity() {
    return FutureBuilder<List<ActivityItem>>(
      future: _activityFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return const ErrorBanner(
            message:
            'Could not load your activity. Pull down to try again.',
          );
        }

        final items = snapshot.data ?? const <ActivityItem>[];

        if (items.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.history,
                    size: 40,
                    color: AppColors.primaryLight,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'No activity yet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Your resume scores and interviews will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Card(
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                ActivityTile(item: items[i]),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    required this.email,
    required this.memberSince,
  });

  final String name;
  final String email;
  final DateTime? memberSince;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context).pushNamed(AppRoutes.profile);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.primary,
                child: Text(
                  initialsOf(name),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (memberSince != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Member since ${formatDate(memberSince!)}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResumeCard extends StatelessWidget {
  const _ResumeCard();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ResumeService.instance,
      builder: (context, _) {
        final resume = ResumeService.instance.selected;

        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 6,
            ),
            leading: Icon(
              resume == null
                  ? Icons.upload_file
                  : (resume.isPdf
                  ? Icons.picture_as_pdf_outlined
                  : Icons.description_outlined),
              color: AppColors.primaryLight,
            ),
            title: Text(
              resume?.fileName ?? 'No resume selected',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              resume == null
                  ? 'Upload a PDF or DOCX to get started'
                  : '${resume.extension.toUpperCase()} - '
                  '${formatBytes(resume.sizeBytes)}',
              style: const TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
            trailing: TextButton(
              onPressed: () {
                Navigator.of(context).pushNamed(AppRoutes.resumeUpload);
              },
              child: Text(resume == null ? 'Upload' : 'Change'),
            ),
          ),
        );
      },
    );
  }
}
