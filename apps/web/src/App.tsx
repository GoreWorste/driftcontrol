import { Routes, Route, Navigate } from 'react-router-dom';
import { useAuth } from './shared/auth/AuthContext';
import { Layout } from './shared/layout/Layout';
import { LoginPage } from './pages/LoginPage';
import { RegisterPage } from './pages/RegisterPage';
import { LoadingScreen } from './shared/ui/LoadingScreen';
import { DashboardPage } from './pages/DashboardPage';
import { ChampionshipsPage } from './pages/ChampionshipsPage';
import { StagesPage } from './pages/StagesPage';
import { StageDetailPage } from './pages/StageDetailPage';
import { ApplicationsPage } from './pages/ApplicationsPage';
import { ImportApplicationsPage } from './pages/ImportApplicationsPage';
import { AuditPage } from './pages/AuditPage';
import { TeamsPage } from './pages/TeamsPage';
import { DictionariesPage } from './pages/DictionariesPage';
import { PublicPage } from './pages/PublicPage';
import { TicketsPage } from './pages/TicketsPage';
import { DbaHealthPage } from './pages/dba/DbaHealthPage';
import { DbaBackupsPage } from './pages/dba/DbaBackupsPage';
import { DbaMaintenancePage } from './pages/dba/DbaMaintenancePage';
import { DbaPerformancePage } from './pages/dba/DbaPerformancePage';
import { DbaPrivilegesPage } from './pages/dba/DbaPrivilegesPage';
import { DbaEmergencyPage } from './pages/dba/DbaEmergencyPage';
import { MeLayout } from './pages/me/MeLayout';
import { MeOverviewPage } from './pages/me/MeOverviewPage';
import { MeProfilePage } from './pages/me/MeProfilePage';
import { MeSettingsPage } from './pages/me/MeSettingsPage';
import { MeCarsPage } from './pages/me/MeCarsPage';
import { MeApplicationsPage } from './pages/me/MeApplicationsPage';
import { MeResultsPage } from './pages/me/MeResultsPage';
import { MeWorkPage } from './pages/me/MeWorkPage';
import { MeJudgingPage } from './pages/me/MeJudgingPage';
import { MeReportsPage } from './pages/me/MeReportsPage';
import { MeAdminPage } from './pages/me/MeAdminPage';
import { applicationReadPermissions as applicationAccess, stageReadPermissions as stageAccess, type Permission } from '@driftcontrol/shared';

function ProtectedRoute({ children }: { children: React.ReactNode }) {
  const { user, loading } = useAuth();
  if (loading) return <LoadingScreen />;
  if (!user) return <Navigate to="/public" replace />;
  return <>{children}</>;
}

function access(element: React.ReactNode, ...permissions: Permission[]) {
  return <PermittedRoute permissions={permissions}>{element}</PermittedRoute>;
}

function PermittedRoute({ children, permissions }: { children: React.ReactNode; permissions: Permission[] }) {
  const { hasPermission } = useAuth();
  return permissions.some(hasPermission) ? <>{children}</> : <Navigate to="/" replace />;
}

export default function App() {
  const { user, loading } = useAuth();

  return (
    <Routes>
      <Route path="/login" element={loading ? <LoadingScreen /> : user ? <Navigate to={new URLSearchParams(window.location.search).get('next') || '/'} replace /> : <LoginPage />} />
      <Route path="/register" element={loading ? <LoadingScreen /> : user ? <Navigate to={new URLSearchParams(window.location.search).get('next') || '/'} replace /> : <RegisterPage />} />
      <Route path="/public" element={<PublicPage />} />
      <Route element={<ProtectedRoute><Layout /></ProtectedRoute>}>
        <Route index element={<DashboardPage />} />
        <Route path="championships" element={access(<ChampionshipsPage />, 'championship.read', ...stageAccess)} />
        <Route path="stages" element={access(<StagesPage />, ...stageAccess)} />
        <Route path="stages/:id" element={access(<StageDetailPage />, ...stageAccess)} />
        <Route path="applications" element={access(<ApplicationsPage />, ...applicationAccess)} />
        <Route path="teams" element={access(<TeamsPage />, 'team.read')} />
        <Route path="dictionaries" element={access(<DictionariesPage />, 'dictionary.manage')} />
        <Route path="imports/applications" element={access(<ImportApplicationsPage />, 'import.manage')} />
        <Route path="tickets" element={access(<TicketsPage />, 'ticket.manage')} />
        <Route path="audit" element={access(<AuditPage />, 'audit.read', 'dba.audit.read')} />
        <Route path="me" element={<MeLayout />}>
          <Route index element={<MeOverviewPage />} />
          <Route path="profile" element={<MeProfilePage />} />
          <Route path="settings" element={<MeSettingsPage />} />
          <Route path="cars" element={access(<MeCarsPage />, 'car.read_own')} />
          <Route path="applications" element={access(<MeApplicationsPage />, ...applicationAccess)} />
          <Route path="results" element={access(<MeResultsPage />, 'result.read_own')} />
          <Route path="work" element={access(<MeWorkPage />, 'application.read')} />
          <Route path="judging" element={access(<MeJudgingPage />, 'score.edit_assigned')} />
          <Route path="reports" element={access(<MeReportsPage />, 'report.read')} />
          <Route path="admin" element={access(<MeAdminPage />, 'access_matrix.read')} />
        </Route>
        <Route path="dba" element={access(<DbaHealthPage />, 'dba.health.read')} />
        <Route path="dba/backups" element={access(<DbaBackupsPage />, 'dba.backup.manage')} />
        <Route path="dba/maintenance" element={access(<DbaMaintenancePage />, 'dba.maintenance.manage')} />
        <Route path="dba/performance" element={access(<DbaPerformancePage />, 'dba.performance.read')} />
        <Route path="dba/privileges" element={access(<DbaPrivilegesPage />, 'dba.privileges.read')} />
        <Route path="dba/emergency" element={access(<DbaEmergencyPage />, 'dba.breakglass.manage')} />
      </Route>
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}
