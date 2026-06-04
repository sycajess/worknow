import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../../auth/presentation/controllers/auth_action_controller.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/admin_repository.dart';
import '../providers/admin_providers.dart';

class AdminDashboardPage extends ConsumerStatefulWidget {
  const AdminDashboardPage({super.key});

  static const String routeName = 'admin-dashboard';
  static const String routePath = '/admin';

  @override
  ConsumerState<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends ConsumerState<AdminDashboardPage> {
  int _selected = 0;
  bool _busy = false;
  bool _isSigningIn = false;
  String? _adminLoginError;

  final _adminEmailCtrl = TextEditingController();
  final _adminPasswordCtrl = TextEditingController();

  final _userUidCtrl = TextEditingController();
  final _jobIdCtrl = TextEditingController();
  final _employerUidCtrl = TextEditingController();
  final _conversationCtrl = TextEditingController();
  final _messageIdCtrl = TextEditingController();
  final _reportIdCtrl = TextEditingController();
  final _reportNoteCtrl = TextEditingController();
  final _ratingIdCtrl = TextEditingController();
  final _shiftIdCtrl = TextEditingController();

  @override
  void dispose() {
    _adminEmailCtrl.dispose();
    _adminPasswordCtrl.dispose();
    _userUidCtrl.dispose();
    _jobIdCtrl.dispose();
    _employerUidCtrl.dispose();
    _conversationCtrl.dispose();
    _messageIdCtrl.dispose();
    _reportIdCtrl.dispose();
    _reportNoteCtrl.dispose();
    _ratingIdCtrl.dispose();
    _shiftIdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authRepositoryProvider).getCurrentUser();
    final repo = ref.watch(adminRepositoryProvider);
    if (user == null) {
      return _buildAdminLoginGate();
    }
    final sections = <_AdminSectionItem>[
      const _AdminSectionItem('Dashboard', Icons.dashboard_rounded),
      const _AdminSectionItem('Users', Icons.group_rounded),
      const _AdminSectionItem('Jobs', Icons.work_outline_rounded),
      const _AdminSectionItem('Chats & Safety', Icons.shield_rounded),
      const _AdminSectionItem('Reports', Icons.report_problem_rounded),
      const _AdminSectionItem('Ratings & Trust', Icons.star_border_rounded),
      const _AdminSectionItem('Payroll', Icons.payments_rounded),
      const _AdminSectionItem('Analytics', Icons.analytics_rounded),
      const _AdminSectionItem('Security', Icons.lock_rounded),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Control Center'),
        actions: [
          TextButton.icon(
            onPressed: () async => ref
                .read(authActionControllerProvider.notifier)
                .signOut(),
            icon: const Icon(Icons.logout, size: 16),
            label: const Text('Sign out'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selected,
            onDestinationSelected: (index) => setState(() => _selected = index),
            labelType: NavigationRailLabelType.all,
            minWidth: 88,
            destinations: sections
                .map(
                  (item) => NavigationRailDestination(
                    icon: Icon(item.icon),
                    label: Text(item.label),
                  ),
                )
                .toList(growable: false),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: AbsorbPointer(
              absorbing: _busy,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_busy) const LinearProgressIndicator(),
                  if (_selected == 0) _buildOverview(repo),
                  if (_selected == 1) _buildUsers(repo, user.uid),
                  if (_selected == 2) _buildJobs(repo, user.uid),
                  if (_selected == 3) _buildChatsSafety(repo, user.uid),
                  if (_selected == 4) _buildReports(repo, user.uid),
                  if (_selected == 5) _buildRatings(repo, user.uid),
                  if (_selected == 6) _buildPayroll(repo, user.uid),
                  if (_selected == 7) _buildAnalytics(repo),
                  if (_selected == 8) _buildSecurity(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminLoginGate() {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Login')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Sign in to continue to /admin',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _adminEmailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Admin email'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _adminPasswordCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  if (_adminLoginError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _adminLoginError!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _isSigningIn ? null : _handleAdminSignIn,
                    child: _isSigningIn
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverview(AdminRepository repo) {
    return FutureBuilder<AdminOverview>(
      future: repo.fetchOverview(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _InfoCard('Loading platform snapshot...');
        }
        if (snapshot.hasError || !snapshot.hasData) {
          final fallback = userSafeErrorMessage(
            fallbackMessage: 'Could not load overview right now.',
            context: 'admin_overview_load',
            error: snapshot.error,
            stackTrace: snapshot.stackTrace,
          );
          return _InfoCard(fallback);
        }
        final data = snapshot.data!;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _MetricCard('Total users', '${data.totalUsers}'),
            _MetricCard('Workers', '${data.totalWorkers}'),
            _MetricCard('Employers', '${data.totalEmployers}'),
            _MetricCard('Active jobs', '${data.activeJobs}'),
            _MetricCard('Active matches', '${data.activeMatches}'),
            _MetricCard('Ongoing chats', '${data.ongoingChats}'),
            _MetricCard('Open reports', '${data.reportsOpen}'),
            _MetricCard('Payments pending', '${data.paymentsPending}'),
            _MetricCard('Payments processing', '${data.paymentsProcessing}'),
            _MetricCard('Payments paid', '${data.paymentsPaid}'),
          ],
        );
      },
    );
  }

  Widget _buildUsers(AdminRepository repo, String adminUid) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('User management'),
        const SizedBox(height: 8),
        FutureBuilder<List<AdminUserRow>>(
          future: repo.fetchUsers(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const _InfoCard('Loading users...');
            final rows = snapshot.data!;
            if (rows.isEmpty) return const _InfoCard('No users found.');
            return _SimpleTable(
              headers: const [
                'UID',
                'Role',
                'Email',
                'Status',
                'Verified',
                'Rating',
                'Ready',
              ],
              rows: rows
                  .take(40)
                  .map(
                    (u) => [
                      u.uid,
                      u.role,
                      u.email,
                      u.accountStatus,
                      '${u.verified}',
                      u.ratingAverage.toStringAsFixed(1),
                      u.isReadyNow ? 'yes' : 'no',
                    ],
                  )
                  .toList(growable: false),
            );
          },
        ),
        const SizedBox(height: 14),
        _idField(_userUidCtrl, 'User UID'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => _run(
                () => repo.setUserAccountStatus(
                  adminUid: adminUid,
                  userUid: _userUidCtrl.text.trim(),
                  status: 'suspended',
                ),
              ),
              child: const Text('Suspend'),
            ),
            OutlinedButton(
              onPressed: () => _run(
                () => repo.setUserAccountStatus(
                  adminUid: adminUid,
                  userUid: _userUidCtrl.text.trim(),
                  status: 'banned',
                ),
              ),
              child: const Text('Ban'),
            ),
            OutlinedButton(
              onPressed: () => _run(
                () => repo.setUserAccountStatus(
                  adminUid: adminUid,
                  userUid: _userUidCtrl.text.trim(),
                  status: 'active',
                ),
              ),
              child: const Text('Reset status'),
            ),
            FilledButton(
              onPressed: () => _run(
                () => repo.setUserVerification(
                  adminUid: adminUid,
                  userUid: _userUidCtrl.text.trim(),
                  verified: true,
                ),
              ),
              child: const Text('Verify user'),
            ),
            TextButton(
              onPressed: () => _run(
                () => repo.removeFakeProfile(
                  adminUid: adminUid,
                  userUid: _userUidCtrl.text.trim(),
                  role: 'worker',
                ),
              ),
              child: const Text('Remove fake worker profile'),
            ),
            TextButton(
              onPressed: () => _run(
                () => repo.removeFakeProfile(
                  adminUid: adminUid,
                  userUid: _userUidCtrl.text.trim(),
                  role: 'employer',
                ),
              ),
              child: const Text('Remove fake employer profile'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildJobs(AdminRepository repo, String adminUid) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Job moderation'),
        FutureBuilder<List<AdminJobRow>>(
          future: repo.fetchJobs(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const _InfoCard('Loading jobs...');
            final rows = snapshot.data!;
            if (rows.isEmpty) return const _InfoCard('No jobs found.');
            return _SimpleTable(
              headers: const [
                'Job ID',
                'Title',
                'Employer',
                'Pay',
                'Status',
                'Moderation',
              ],
              rows: rows
                  .take(40)
                  .map(
                    (j) => [
                      j.id,
                      j.title,
                      j.employerUid,
                      j.pay,
                      j.status,
                      j.moderationStatus,
                    ],
                  )
                  .toList(growable: false),
            );
          },
        ),
        const SizedBox(height: 12),
        _idField(_jobIdCtrl, 'Job ID'),
        _idField(_employerUidCtrl, 'Employer UID (for flagging)'),
        Wrap(
          spacing: 8,
          children: [
            FilledButton(
              onPressed: () => _run(
                () => repo.removeJob(
                  adminUid: adminUid,
                  jobId: _jobIdCtrl.text.trim(),
                ),
              ),
              child: const Text('Remove suspicious job'),
            ),
            OutlinedButton(
              onPressed: () => _run(
                () => repo.flagEmployer(
                  adminUid: adminUid,
                  employerUid: _employerUidCtrl.text.trim(),
                ),
              ),
              child: const Text('Flag repeated bad employer'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChatsSafety(AdminRepository repo, String adminUid) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Chat metadata & safety'),
        const _InfoCard(
          'Shows metadata only by default; content moderation requires explicit IDs.',
        ),
        FutureBuilder<List<AdminChatMetaRow>>(
          future: repo.fetchChatMetadata(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const _InfoCard('Loading chat metadata...');
            }
            final rows = snapshot.data!;
            if (rows.isEmpty) return const _InfoCard('No conversations found.');
            return _SimpleTable(
              headers: const [
                'Conversation',
                'Match',
                'Type',
                'Preview',
                'Locked',
                'Flagged',
                'Users',
              ],
              rows: rows
                  .take(40)
                  .map(
                    (c) => [
                      c.id,
                      c.matchId,
                      c.lastMessageType,
                      c.lastMessageText,
                      '${c.isLocked}',
                      '${c.isFlagged}',
                      '${c.participantCount}',
                    ],
                  )
                  .toList(growable: false),
            );
          },
        ),
        const SizedBox(height: 12),
        _idField(_conversationCtrl, 'Conversation ID'),
        _idField(_messageIdCtrl, 'Message ID (if removing abusive content)'),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => _run(
                () => repo.lockConversation(
                  adminUid: adminUid,
                  conversationId: _conversationCtrl.text.trim(),
                  isLocked: true,
                ),
              ),
              child: const Text('Lock conversation'),
            ),
            OutlinedButton(
              onPressed: () => _run(
                () => repo.lockConversation(
                  adminUid: adminUid,
                  conversationId: _conversationCtrl.text.trim(),
                  isLocked: false,
                ),
              ),
              child: const Text('Unlock conversation'),
            ),
            FilledButton(
              onPressed: () => _run(
                () => repo.removeAbusiveMessage(
                  adminUid: adminUid,
                  conversationId: _conversationCtrl.text.trim(),
                  messageId: _messageIdCtrl.text.trim(),
                ),
              ),
              child: const Text('Remove abusive content'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReports(AdminRepository repo, String adminUid) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Reporting system'),
        const _InfoCard('Moderation queue (read-only, reports-first triage).'),
        FutureBuilder<List<AdminReportRow>>(
          future: repo.fetchModerationQueue(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const _InfoCard('Loading moderation queue...');
            }
            final queueRows = snapshot.data!;
            if (queueRows.isEmpty) {
              return const _InfoCard('No open/pending reports in queue.');
            }
            return _SimpleTable(
              headers: const [
                'Queue report',
                'Type',
                'Status',
                'Reporter',
                'Target user',
                'Job',
                'Chat',
              ],
              rows: queueRows
                  .take(25)
                  .map(
                    (r) => [
                      r.id,
                      r.type,
                      r.status,
                      r.reporterUid,
                      r.targetUid,
                      r.targetJobId,
                      r.targetConversationId,
                    ],
                  )
                  .toList(growable: false),
            );
          },
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<AdminReportRow>>(
          future: repo.fetchReports(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const _InfoCard('Loading reports...');
            final rows = snapshot.data!;
            if (rows.isEmpty) {
              return const _InfoCard(
                'No reports yet. Create reports in moderation_reports.',
              );
            }
            return _SimpleTable(
              headers: const [
                'Report',
                'Type',
                'Status',
                'Reporter',
                'Target user',
                'Job',
                'Chat',
              ],
              rows: rows
                  .take(50)
                  .map(
                    (r) => [
                      r.id,
                      r.type,
                      r.status,
                      r.reporterUid,
                      r.targetUid,
                      r.targetJobId,
                      r.targetConversationId,
                    ],
                  )
                  .toList(growable: false),
            );
          },
        ),
        const SizedBox(height: 12),
        _idField(_reportIdCtrl, 'Report ID'),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextField(
            controller: _reportNoteCtrl,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Resolution note'),
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => _run(
                () => repo.resolveReport(
                  adminUid: adminUid,
                  reportId: _reportIdCtrl.text.trim(),
                  status: 'resolved_warned',
                  actionTaken: 'warn',
                  note: _reportNoteCtrl.text.trim(),
                ),
              ),
              child: const Text('Warn user'),
            ),
            OutlinedButton(
              onPressed: () => _run(
                () => repo.resolveReport(
                  adminUid: adminUid,
                  reportId: _reportIdCtrl.text.trim(),
                  status: 'resolved_suspended',
                  actionTaken: 'suspend',
                  note: _reportNoteCtrl.text.trim(),
                ),
              ),
              child: const Text('Suspend'),
            ),
            FilledButton(
              onPressed: () => _run(
                () => repo.resolveReport(
                  adminUid: adminUid,
                  reportId: _reportIdCtrl.text.trim(),
                  status: 'resolved_banned',
                  actionTaken: 'ban',
                  note: _reportNoteCtrl.text.trim(),
                ),
              ),
              child: const Text('Ban'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRatings(AdminRepository repo, String adminUid) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Rating & trust moderation'),
        FutureBuilder<List<AdminRatingRow>>(
          future: repo.fetchRatings(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const _InfoCard('Loading ratings...');
            final rows = snapshot.data!;
            if (rows.isEmpty) return const _InfoCard('No ratings found.');
            return _SimpleTable(
              headers: const ['Rating ID', 'Rater', 'Ratee', 'Stars', 'Review'],
              rows: rows
                  .take(50)
                  .map(
                    (r) => [
                      r.id,
                      r.raterUid,
                      r.rateeUid,
                      '${r.rating}',
                      r.review,
                    ],
                  )
                  .toList(growable: false),
            );
          },
        ),
        const SizedBox(height: 12),
        _idField(_ratingIdCtrl, 'Rating ID'),
        FilledButton(
          onPressed: () => _run(
            () => repo.deleteRating(
              adminUid: adminUid,
              ratingId: _ratingIdCtrl.text.trim(),
            ),
          ),
          child: const Text('Delete false/abusive review'),
        ),
      ],
    );
  }

  Widget _buildPayroll(AdminRepository repo, String adminUid) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Payroll/payment oversight'),
        FutureBuilder<List<AdminPayrollRow>>(
          future: repo.fetchPayroll(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const _InfoCard('Loading payroll logs...');
            }
            final rows = snapshot.data!;
            if (rows.isEmpty) return const _InfoCard('No payroll logs found.');
            return _SimpleTable(
              headers: const [
                'Shift',
                'Employer',
                'Worker',
                'Shift status',
                'Payment',
                'Hours',
                'Total pay',
              ],
              rows: rows
                  .take(50)
                  .map(
                    (p) => [
                      p.id,
                      p.employerUid,
                      p.workerUid,
                      p.shiftStatus,
                      p.paymentStatus,
                      p.hoursWorked.toStringAsFixed(2),
                      '\$${p.totalPay.toStringAsFixed(2)}',
                    ],
                  )
                  .toList(growable: false),
            );
          },
        ),
        const SizedBox(height: 12),
        _idField(_employerUidCtrl, 'Employer UID'),
        _idField(_shiftIdCtrl, 'Shift ID (dispute reference)'),
        OutlinedButton(
          onPressed: () => _run(
            () => repo.flagUnpaidEmployer(
              adminUid: adminUid,
              employerUid: _employerUidCtrl.text.trim(),
              shiftId: _shiftIdCtrl.text.trim(),
            ),
          ),
          child: const Text('Flag unpaid employer'),
        ),
      ],
    );
  }

  Widget _buildAnalytics(AdminRepository repo) {
    return FutureBuilder<List<AdminAnalyticsRow>>(
      future: repo.fetchAnalytics(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const _InfoCard('Loading analytics...');
        final rows = snapshot.data!;
        if (rows.isEmpty) {
          return const _InfoCard('No analytics metrics available.');
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionTitle('Analytics & system health'),
            ...rows.map(
              (item) => Card(
                child: ListTile(
                  title: Text(item.label),
                  trailing: Text(
                    item.value,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSecurity() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle('Security & access control'),
        _InfoCard('Admin UI is route-isolated at /admin and web-only.'),
        _InfoCard(
          'Role-based access enforced by route guard (admin role required).',
        ),
        _InfoCard('All admin actions write audit logs in admin_audit_logs.'),
      ],
    );
  }

  Widget _idField(TextEditingController ctrl, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      context.showWorkNowSnackBar(
        'Action completed.',
        variant: WorkNowSnackBarVariant.success,
      );
    } catch (error, stackTrace) {
      if (!mounted) return;
      userSafeErrorMessage(
        fallbackMessage: 'Admin action failed.',
        context: 'admin_action',
        error: error,
        stackTrace: stackTrace,
      );
      context.showWorkNowSnackBar(
        'Action failed.',
        variant: WorkNowSnackBarVariant.error,
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _handleAdminSignIn() async {
    final authRepo = ref.read(authRepositoryProvider);
    final email = _adminEmailCtrl.text.trim();
    final password = _adminPasswordCtrl.text.trim();
    if (email.isEmpty || password.isEmpty) {
      setState(() => _adminLoginError = 'Enter email and password.');
      return;
    }
    setState(() {
      _isSigningIn = true;
      _adminLoginError = null;
    });
    try {
      final authUser = await authRepo.signIn(email: email, password: password);
      final profile = await authRepo.getUserProfile(authUser.uid);
      if (profile == null || profile.role.value != 'admin') {
        await authRepo.signOut();
        if (mounted) {
          setState(() {
            _adminLoginError = 'This account is not an admin.';
          });
        }
        return;
      }
    } catch (error, stackTrace) {
      if (mounted) {
        setState(
          () => _adminLoginError = userSafeErrorMessage(
            fallbackMessage: 'Login failed. Please check credentials.',
            context: 'admin_login',
            error: error,
            stackTrace: stackTrace,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSigningIn = false);
      }
    }
  }
}

class _AdminSectionItem {
  const _AdminSectionItem(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
    ),
  );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(padding: const EdgeInsets.all(12), child: Text(text)),
  );
}

class _SimpleTable extends StatelessWidget {
  const _SimpleTable({required this.headers, required this.rows});

  final List<String> headers;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: headers
              .map((h) => DataColumn(label: Text(h)))
              .toList(growable: false),
          rows: rows
              .map(
                (row) => DataRow(
                  cells: row
                      .map((cell) => DataCell(SelectableText(cell)))
                      .toList(growable: false),
                ),
              )
              .toList(growable: false),
        ),
      ),
    );
  }
}
