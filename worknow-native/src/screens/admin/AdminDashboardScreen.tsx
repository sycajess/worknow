import { signInWithEmailAndPassword, signOut } from 'firebase/auth';
import {
  AlertTriangle,
  BarChart3,
  Briefcase,
  CreditCard,
  LayoutDashboard,
  Lock,
  LogOut,
  Shield,
  Star,
  Users,
} from 'lucide-react-native';
import { useCallback, useEffect, useState, type ReactNode } from 'react';
import {
  ActivityIndicator,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  useWindowDimensions,
  View,
} from 'react-native';
import { auth } from '../../firebase/config';
import { useAuth } from '../../context/AuthContext';
import * as AdminRepo from '../../data/adminRepository';
import { getUserFirestoreRole } from '../../services/userProfileService';
import { AdminTable } from './AdminTable';

const SECTIONS = [
  { id: 0, label: 'Dashboard', Icon: LayoutDashboard },
  { id: 1, label: 'Users', Icon: Users },
  { id: 2, label: 'Jobs', Icon: Briefcase },
  { id: 3, label: 'Chats & Safety', Icon: Shield },
  { id: 4, label: 'Reports', Icon: AlertTriangle },
  { id: 5, label: 'Ratings & Trust', Icon: Star },
  { id: 6, label: 'Payroll', Icon: CreditCard },
  { id: 7, label: 'Analytics', Icon: BarChart3 },
  { id: 8, label: 'Security', Icon: Lock },
] as const;

function MetricCard({ label, value }: { label: string; value: string }) {
  return (
    <View style={styles.metricCard}>
      <Text style={styles.metricLabel}>{label}</Text>
      <Text style={styles.metricValue}>{value}</Text>
    </View>
  );
}

function InfoCard({ children }: { children: string }) {
  return (
    <View style={styles.infoCard}>
      <Text style={styles.infoText}>{children}</Text>
    </View>
  );
}

function SectionTitle({ children }: { children: string }) {
  return <Text style={styles.sectionTitle}>{children}</Text>;
}

function IdField({
  label,
  value,
  onChangeText,
}: {
  label: string;
  value: string;
  onChangeText: (v: string) => void;
}) {
  return (
    <TextInput
      style={styles.idInput}
      placeholder={label}
      placeholderTextColor="rgba(255,255,255,0.4)"
      value={value}
      onChangeText={onChangeText}
    />
  );
}

function ActionBtn({
  label,
  onPress,
  primary,
}: {
  label: string;
  onPress: () => void;
  primary?: boolean;
}) {
  return (
    <Pressable
      style={[styles.actionBtn, primary && styles.actionBtnPrimary]}
      onPress={onPress}
    >
      <Text style={[styles.actionBtnText, primary && styles.actionBtnTextPrimary]}>{label}</Text>
    </Pressable>
  );
}

export function AdminDashboardScreen() {
  const { width } = useWindowDimensions();
  const sidebar = width >= 720;
  const { user, signOut: authSignOut } = useAuth();

  const [selected, setSelected] = useState(0);
  const [busy, setBusy] = useState(false);
  const [adminLoginError, setAdminLoginError] = useState<string | null>(null);
  const [adminEmail, setAdminEmail] = useState('');
  const [adminPassword, setAdminPassword] = useState('');
  const [signingIn, setSigningIn] = useState(false);

  const [userUid, setUserUid] = useState('');
  const [jobId, setJobId] = useState('');
  const [employerUid, setEmployerUid] = useState('');
  const [conversationId, setConversationId] = useState('');
  const [messageId, setMessageId] = useState('');
  const [reportId, setReportId] = useState('');
  const [reportNote, setReportNote] = useState('');
  const [ratingId, setRatingId] = useState('');
  const [shiftId, setShiftId] = useState('');

  const [overview, setOverview] = useState<AdminRepo.AdminOverview | null | 'loading' | 'error'>(
    'loading',
  );
  const [users, setUsers] = useState<AdminRepo.AdminUserRow[] | 'loading' | 'error'>('loading');
  const [jobs, setJobs] = useState<AdminRepo.AdminJobRow[] | 'loading' | 'error'>('loading');
  const [chats, setChats] = useState<AdminRepo.AdminChatMetaRow[] | 'loading' | 'error'>('loading');
  const [reportQueue, setReportQueue] = useState<AdminRepo.AdminReportRow[] | 'loading' | 'error'>(
    'loading',
  );
  const [reports, setReports] = useState<AdminRepo.AdminReportRow[] | 'loading' | 'error'>(
    'loading',
  );
  const [ratings, setRatings] = useState<AdminRepo.AdminRatingRow[] | 'loading' | 'error'>('loading');
  const [payroll, setPayroll] = useState<AdminRepo.AdminPayrollRow[] | 'loading' | 'error'>(
    'loading',
  );
  const [analytics, setAnalytics] = useState<AdminRepo.AdminAnalyticsRow[] | 'loading' | 'error'>(
    'loading',
  );

  const adminUid = user?.uid ?? '';

  const run = useCallback(async (action: () => Promise<void>) => {
    setBusy(true);
    try {
      await action();
      alert('Action completed.');
    } catch {
      alert('Action failed.');
    } finally {
      setBusy(false);
    }
  }, []);

  const reloadSection = useCallback(async (section: number) => {
    try {
      if (section === 0) {
        setOverview('loading');
        setOverview(await AdminRepo.fetchAdminOverview());
      } else if (section === 1) {
        setUsers('loading');
        setUsers(await AdminRepo.fetchAdminUsers());
      } else if (section === 2) {
        setJobs('loading');
        setJobs(await AdminRepo.fetchAdminJobs());
      } else if (section === 3) {
        setChats('loading');
        setChats(await AdminRepo.fetchAdminChatMetadata());
      } else if (section === 4) {
        setReportQueue('loading');
        setReports('loading');
        setReportQueue(await AdminRepo.fetchAdminModerationQueue());
        setReports(await AdminRepo.fetchAdminReports());
      } else if (section === 5) {
        setRatings('loading');
        setRatings(await AdminRepo.fetchAdminRatings());
      } else if (section === 6) {
        setPayroll('loading');
        setPayroll(await AdminRepo.fetchAdminPayroll());
      } else if (section === 7) {
        setAnalytics('loading');
        setAnalytics(await AdminRepo.fetchAdminAnalytics());
      }
    } catch {
      if (section === 0) setOverview('error');
      if (section === 1) setUsers('error');
      if (section === 2) setJobs('error');
      if (section === 3) setChats('error');
      if (section === 4) {
        setReportQueue('error');
        setReports('error');
      }
      if (section === 5) setRatings('error');
      if (section === 6) setPayroll('error');
      if (section === 7) setAnalytics('error');
    }
  }, []);

  useEffect(() => {
    if (user) void reloadSection(selected);
  }, [user, selected, reloadSection]);

  const handleAdminSignIn = async () => {
    const email = adminEmail.trim();
    const password = adminPassword.trim();
    if (!email || !password) {
      setAdminLoginError('Enter email and password.');
      return;
    }
    setSigningIn(true);
    setAdminLoginError(null);
    try {
      const cred = await signInWithEmailAndPassword(auth, email, password);
      const role = await getUserFirestoreRole(cred.user.uid);
      if (role !== 'admin') {
        await signOut(auth);
        setAdminLoginError('This account is not an admin.');
      }
    } catch {
      setAdminLoginError('Login failed. Please check credentials.');
    } finally {
      setSigningIn(false);
    }
  };

  if (!user) {
    return (
      <View style={styles.loginRoot}>
        <View style={styles.loginCard}>
          <Text style={styles.loginTitle}>Sign in to continue to /admin</Text>
          <TextInput
            style={styles.idInput}
            placeholder="Admin email"
            placeholderTextColor="rgba(255,255,255,0.4)"
            autoCapitalize="none"
            keyboardType="email-address"
            value={adminEmail}
            onChangeText={setAdminEmail}
          />
          <TextInput
            style={styles.idInput}
            placeholder="Password"
            placeholderTextColor="rgba(255,255,255,0.4)"
            secureTextEntry
            value={adminPassword}
            onChangeText={setAdminPassword}
          />
          {adminLoginError ? <Text style={styles.loginError}>{adminLoginError}</Text> : null}
          <Pressable
            style={[styles.actionBtn, styles.actionBtnPrimary, styles.loginBtn]}
            disabled={signingIn}
            onPress={() => void handleAdminSignIn()}
          >
            {signingIn ? (
              <ActivityIndicator color="#111" />
            ) : (
              <Text style={styles.actionBtnTextPrimary}>Login</Text>
            )}
          </Pressable>
        </View>
      </View>
    );
  }

  let body: ReactNode = null;
  if (selected === 0) {
    if (overview === 'loading') body = <InfoCard>Loading platform snapshot...</InfoCard>;
    else if (overview === 'error' || !overview)
      body = <InfoCard>Could not load overview right now.</InfoCard>;
    else {
      body = (
        <View style={styles.metricWrap}>
          <MetricCard label="Total users" value={String(overview.totalUsers)} />
          <MetricCard label="Workers" value={String(overview.totalWorkers)} />
          <MetricCard label="Employers" value={String(overview.totalEmployers)} />
          <MetricCard label="Active jobs" value={String(overview.activeJobs)} />
          <MetricCard label="Active matches" value={String(overview.activeMatches)} />
          <MetricCard label="Ongoing chats" value={String(overview.ongoingChats)} />
          <MetricCard label="Open reports" value={String(overview.reportsOpen)} />
          <MetricCard label="Payments pending" value={String(overview.paymentsPending)} />
          <MetricCard label="Payments processing" value={String(overview.paymentsProcessing)} />
          <MetricCard label="Payments paid" value={String(overview.paymentsPaid)} />
        </View>
      );
    }
  } else if (selected === 1) {
    body = (
      <>
        <SectionTitle>User management</SectionTitle>
        {users === 'loading' ? (
          <InfoCard>Loading users...</InfoCard>
        ) : users === 'error' ? (
          <InfoCard>Could not load users.</InfoCard>
        ) : users.length === 0 ? (
          <InfoCard>No users found.</InfoCard>
        ) : (
          <AdminTable
            headers={['UID', 'Role', 'Email', 'Status', 'Verified', 'Rating', 'Ready']}
            rows={users.slice(0, 40).map((u) => [
              u.uid,
              u.role,
              u.email,
              u.accountStatus,
              String(u.verified),
              u.ratingAverage.toFixed(1),
              u.isReadyNow ? 'yes' : 'no',
            ])}
          />
        )}
        <IdField label="User UID" value={userUid} onChangeText={setUserUid} />
        <View style={styles.actionRow}>
          <ActionBtn label="Suspend" onPress={() => void run(() => AdminRepo.setUserAccountStatus({ adminUid, userUid: userUid.trim(), status: 'suspended' }))} />
          <ActionBtn label="Ban" onPress={() => void run(() => AdminRepo.setUserAccountStatus({ adminUid, userUid: userUid.trim(), status: 'banned' }))} />
          <ActionBtn label="Reset status" onPress={() => void run(() => AdminRepo.setUserAccountStatus({ adminUid, userUid: userUid.trim(), status: 'active' }))} />
          <ActionBtn label="Verify user" primary onPress={() => void run(() => AdminRepo.setUserVerification({ adminUid, userUid: userUid.trim(), verified: true }))} />
          <ActionBtn label="Remove fake worker" onPress={() => void run(() => AdminRepo.removeFakeProfile({ adminUid, userUid: userUid.trim(), role: 'worker' }))} />
          <ActionBtn label="Remove fake employer" onPress={() => void run(() => AdminRepo.removeFakeProfile({ adminUid, userUid: userUid.trim(), role: 'employer' }))} />
        </View>
      </>
    );
  } else if (selected === 2) {
    body = (
      <>
        <SectionTitle>Job moderation</SectionTitle>
        {jobs === 'loading' ? (
          <InfoCard>Loading jobs...</InfoCard>
        ) : jobs === 'error' ? (
          <InfoCard>Could not load jobs.</InfoCard>
        ) : jobs.length === 0 ? (
          <InfoCard>No jobs found.</InfoCard>
        ) : (
          <AdminTable
            headers={['Job ID', 'Title', 'Employer', 'Pay', 'Status', 'Moderation']}
            rows={jobs.slice(0, 40).map((j) => [
              j.id,
              j.title,
              j.employerUid,
              j.pay,
              j.status,
              j.moderationStatus,
            ])}
          />
        )}
        <IdField label="Job ID" value={jobId} onChangeText={setJobId} />
        <IdField label="Employer UID (for flagging)" value={employerUid} onChangeText={setEmployerUid} />
        <View style={styles.actionRow}>
          <ActionBtn label="Remove suspicious job" primary onPress={() => void run(() => AdminRepo.removeJob({ adminUid, jobId: jobId.trim() }))} />
          <ActionBtn label="Flag repeated bad employer" onPress={() => void run(() => AdminRepo.flagEmployer({ adminUid, employerUid: employerUid.trim() }))} />
        </View>
      </>
    );
  } else if (selected === 3) {
    body = (
      <>
        <SectionTitle>Chat metadata & safety</SectionTitle>
        <InfoCard>Shows metadata only; content moderation requires explicit IDs.</InfoCard>
        {chats === 'loading' ? (
          <InfoCard>Loading chat metadata...</InfoCard>
        ) : chats === 'error' ? (
          <InfoCard>Could not load chats.</InfoCard>
        ) : chats.length === 0 ? (
          <InfoCard>No conversations found.</InfoCard>
        ) : (
          <AdminTable
            headers={['Conversation', 'Match', 'Type', 'Preview', 'Locked', 'Flagged', 'Users']}
            rows={chats.slice(0, 40).map((c) => [
              c.id,
              c.matchId,
              c.lastMessageType,
              c.lastMessageText,
              String(c.isLocked),
              String(c.isFlagged),
              String(c.participantCount),
            ])}
          />
        )}
        <IdField label="Conversation ID" value={conversationId} onChangeText={setConversationId} />
        <IdField label="Message ID" value={messageId} onChangeText={setMessageId} />
        <View style={styles.actionRow}>
          <ActionBtn label="Lock conversation" onPress={() => void run(() => AdminRepo.lockConversation({ adminUid, conversationId: conversationId.trim(), isLocked: true }))} />
          <ActionBtn label="Unlock conversation" onPress={() => void run(() => AdminRepo.lockConversation({ adminUid, conversationId: conversationId.trim(), isLocked: false }))} />
          <ActionBtn label="Remove abusive content" primary onPress={() => void run(() => AdminRepo.removeAbusiveMessage({ adminUid, conversationId: conversationId.trim(), messageId: messageId.trim() }))} />
        </View>
      </>
    );
  } else if (selected === 4) {
    body = (
      <>
        <SectionTitle>Reporting system</SectionTitle>
        <InfoCard>Moderation queue (read-only, reports-first triage).</InfoCard>
        {reportQueue === 'loading' ? (
          <InfoCard>Loading moderation queue...</InfoCard>
        ) : reportQueue === 'error' ? (
          <InfoCard>Could not load queue.</InfoCard>
        ) : reportQueue.length === 0 ? (
          <InfoCard>No open/pending reports in queue.</InfoCard>
        ) : (
          <AdminTable
            headers={['Queue report', 'Type', 'Status', 'Reporter', 'Target user', 'Job', 'Chat']}
            rows={reportQueue.slice(0, 25).map((r) => [
              r.id,
              r.type,
              r.status,
              r.reporterUid,
              r.targetUid,
              r.targetJobId,
              r.targetConversationId,
            ])}
          />
        )}
        {reports === 'loading' ? (
          <InfoCard>Loading reports...</InfoCard>
        ) : reports === 'error' ? (
          <InfoCard>Could not load reports.</InfoCard>
        ) : reports.length === 0 ? (
          <InfoCard>No reports yet.</InfoCard>
        ) : (
          <AdminTable
            headers={['Report', 'Type', 'Status', 'Reporter', 'Target user', 'Job', 'Chat']}
            rows={reports.slice(0, 50).map((r) => [
              r.id,
              r.type,
              r.status,
              r.reporterUid,
              r.targetUid,
              r.targetJobId,
              r.targetConversationId,
            ])}
          />
        )}
        <IdField label="Report ID" value={reportId} onChangeText={setReportId} />
        <TextInput
          style={[styles.idInput, styles.noteInput]}
          placeholder="Resolution note"
          placeholderTextColor="rgba(255,255,255,0.4)"
          multiline
          value={reportNote}
          onChangeText={setReportNote}
        />
        <View style={styles.actionRow}>
          <ActionBtn label="Warn user" onPress={() => void run(() => AdminRepo.resolveReport({ adminUid, reportId: reportId.trim(), status: 'resolved_warned', actionTaken: 'warn', note: reportNote.trim() }))} />
          <ActionBtn label="Suspend" onPress={() => void run(() => AdminRepo.resolveReport({ adminUid, reportId: reportId.trim(), status: 'resolved_suspended', actionTaken: 'suspend', note: reportNote.trim() }))} />
          <ActionBtn label="Ban" primary onPress={() => void run(() => AdminRepo.resolveReport({ adminUid, reportId: reportId.trim(), status: 'resolved_banned', actionTaken: 'ban', note: reportNote.trim() }))} />
        </View>
      </>
    );
  } else if (selected === 5) {
    body = (
      <>
        <SectionTitle>Rating & trust moderation</SectionTitle>
        {ratings === 'loading' ? (
          <InfoCard>Loading ratings...</InfoCard>
        ) : ratings === 'error' ? (
          <InfoCard>Could not load ratings.</InfoCard>
        ) : ratings.length === 0 ? (
          <InfoCard>No ratings found.</InfoCard>
        ) : (
          <AdminTable
            headers={['Rating ID', 'Rater', 'Ratee', 'Stars', 'Review']}
            rows={ratings.slice(0, 50).map((r) => [
              r.id,
              r.raterUid,
              r.rateeUid,
              String(r.rating),
              r.review,
            ])}
          />
        )}
        <IdField label="Rating ID" value={ratingId} onChangeText={setRatingId} />
        <ActionBtn label="Delete false/abusive review" primary onPress={() => void run(() => AdminRepo.deleteRating({ adminUid, ratingId: ratingId.trim() }))} />
      </>
    );
  } else if (selected === 6) {
    body = (
      <>
        <SectionTitle>Payroll/payment oversight</SectionTitle>
        {payroll === 'loading' ? (
          <InfoCard>Loading payroll logs...</InfoCard>
        ) : payroll === 'error' ? (
          <InfoCard>Could not load payroll.</InfoCard>
        ) : payroll.length === 0 ? (
          <InfoCard>No payroll logs found.</InfoCard>
        ) : (
          <AdminTable
            headers={['Shift', 'Employer', 'Worker', 'Shift status', 'Payment', 'Hours', 'Total pay']}
            rows={payroll.slice(0, 50).map((p) => [
              p.id,
              p.employerUid,
              p.workerUid,
              p.shiftStatus,
              p.paymentStatus,
              p.hoursWorked.toFixed(2),
              `$${p.totalPay.toFixed(2)}`,
            ])}
          />
        )}
        <IdField label="Employer UID" value={employerUid} onChangeText={setEmployerUid} />
        <IdField label="Shift ID" value={shiftId} onChangeText={setShiftId} />
        <ActionBtn label="Flag unpaid employer" onPress={() => void run(() => AdminRepo.flagUnpaidEmployer({ adminUid, employerUid: employerUid.trim(), shiftId: shiftId.trim() }))} />
      </>
    );
  } else if (selected === 7) {
    body =
      analytics === 'loading' ? (
        <InfoCard>Loading analytics...</InfoCard>
      ) : analytics === 'error' ? (
        <InfoCard>Could not load analytics.</InfoCard>
      ) : analytics.length === 0 ? (
        <InfoCard>No analytics metrics available.</InfoCard>
      ) : (
        <>
          <SectionTitle>Analytics & system health</SectionTitle>
          {analytics.map((row) => (
            <View key={row.label} style={styles.analyticsRow}>
              <Text style={styles.analyticsLabel}>{row.label}</Text>
              <Text style={styles.analyticsValue}>{row.value}</Text>
            </View>
          ))}
        </>
      );
  } else {
    body = (
      <>
        <SectionTitle>Security & access control</SectionTitle>
        <InfoCard>Admin UI is route-isolated at /admin and web-only.</InfoCard>
        <InfoCard>Role-based access enforced by route guard (admin role required).</InfoCard>
        <InfoCard>All admin actions write audit logs in admin_audit_logs.</InfoCard>
      </>
    );
  }

  return (
    <View style={styles.root}>
      <View style={styles.topBar}>
        <Text style={styles.topTitle}>Admin Control Center</Text>
        <Pressable style={styles.signOutBtn} onPress={() => void authSignOut()}>
          <LogOut size={14} color="#f5f5f5" />
          <Text style={styles.signOutText}>Sign out</Text>
        </Pressable>
      </View>
      <View style={styles.bodyRow}>
        <View style={[styles.rail, sidebar ? styles.railWide : styles.railCompact]}>
          {SECTIONS.map(({ id, label, Icon }) => {
            const on = selected === id;
            return (
              <Pressable
                key={id}
                style={[styles.railItem, on && styles.railItemOn]}
                onPress={() => setSelected(id)}
              >
                <Icon size={18} color={on ? '#f5c518' : 'rgba(255,255,255,0.6)'} />
                {sidebar ? (
                  <Text style={[styles.railLabel, on && styles.railLabelOn]}>{label}</Text>
                ) : null}
              </Pressable>
            );
          })}
        </View>
        <View style={styles.divider} />
        <ScrollView style={styles.content} contentContainerStyle={styles.contentInner}>
          {busy ? <ActivityIndicator color="#f5c518" style={{ marginBottom: 12 }} /> : null}
          {body}
        </ScrollView>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: '#121212' },
  loginRoot: {
    flex: 1,
    backgroundColor: '#121212',
    alignItems: 'center',
    justifyContent: 'center',
    padding: 24,
  },
  loginCard: {
    width: '100%',
    maxWidth: 440,
    padding: 20,
    borderRadius: 12,
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.15)',
    backgroundColor: 'rgba(255,255,255,0.04)',
    gap: 10,
  },
  loginTitle: { fontSize: 16, fontWeight: '700', color: '#fff', marginBottom: 4 },
  loginError: { color: '#ff6b6b', fontSize: 12 },
  loginBtn: { marginTop: 8, alignItems: 'center' },
  topBar: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 16,
    paddingVertical: 12,
    borderBottomWidth: 1,
    borderBottomColor: 'rgba(255,255,255,0.12)',
  },
  topTitle: { fontSize: 18, fontWeight: '800', color: '#fff' },
  signOutBtn: { flexDirection: 'row', alignItems: 'center', gap: 6, padding: 8 },
  signOutText: { color: '#f5f5f5', fontSize: 13, fontWeight: '600' },
  bodyRow: { flex: 1, flexDirection: 'row' },
  rail: { paddingVertical: 8, backgroundColor: 'rgba(0,0,0,0.2)' },
  railWide: { width: 200 },
  railCompact: { width: 56 },
  railItem: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    paddingHorizontal: 14,
    paddingVertical: 12,
  },
  railItemOn: { backgroundColor: 'rgba(245,197,24,0.12)' },
  railLabel: { fontSize: 12, color: 'rgba(255,255,255,0.65)', fontWeight: '600' },
  railLabelOn: { color: '#f5c518' },
  divider: { width: 1, backgroundColor: 'rgba(255,255,255,0.12)' },
  content: { flex: 1 },
  contentInner: { padding: 16, gap: 12, paddingBottom: 48 },
  metricWrap: { flexDirection: 'row', flexWrap: 'wrap', gap: 10 },
  metricCard: {
    width: 210,
    padding: 14,
    borderRadius: 12,
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.15)',
  },
  metricLabel: { fontSize: 12, color: 'rgba(255,255,255,0.65)' },
  metricValue: { fontSize: 24, fontWeight: '800', color: '#fff', marginTop: 4 },
  sectionTitle: { fontSize: 18, fontWeight: '800', color: '#fff', marginBottom: 4 },
  infoCard: {
    padding: 12,
    borderRadius: 10,
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.12)',
    backgroundColor: 'rgba(255,255,255,0.04)',
  },
  infoText: { color: 'rgba(255,255,255,0.85)', fontSize: 13 },
  idInput: {
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.2)',
    borderRadius: 8,
    paddingHorizontal: 12,
    paddingVertical: 10,
    color: '#fff',
    fontSize: 14,
    marginTop: 8,
  },
  noteInput: { minHeight: 64, textAlignVertical: 'top' },
  actionRow: { flexDirection: 'row', flexWrap: 'wrap', gap: 8, marginTop: 8 },
  actionBtn: {
    paddingHorizontal: 12,
    paddingVertical: 8,
    borderRadius: 8,
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.25)',
  },
  actionBtnPrimary: { backgroundColor: '#f5c518', borderColor: '#f5c518' },
  actionBtnText: { fontSize: 12, fontWeight: '700', color: '#f5f5f5' },
  actionBtnTextPrimary: { fontSize: 12, fontWeight: '800', color: '#111' },
  analyticsRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    padding: 14,
    borderRadius: 10,
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.12)',
    marginBottom: 8,
  },
  analyticsLabel: { color: '#fff', fontSize: 14 },
  analyticsValue: { color: '#fff', fontSize: 14, fontWeight: '800' },
});
