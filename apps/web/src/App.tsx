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

function ProtectedRoute({ children }: { children: React.ReactNode }) {
  const { user, loading } = useAuth();
  if (loading) return <LoadingScreen />;
  if (!user) return <Navigate to="/public" replace />;
  return <>{children}</>;
}

export default function App() {
  const { user, loading } = useAuth();

  return (
    <Routes>
      <Route path="/login" element={loading ? <LoadingScreen /> : user ? <Navigate to="/" replace /> : <LoginPage />} />
      <Route path="/register" element={loading ? <LoadingScreen /> : user ? <Navigate to="/" replace /> : <RegisterPage />} />
      <Route path="/public" element={<PublicPage />} />
      <Route element={<ProtectedRoute><Layout /></ProtectedRoute>}>
        <Route index element={<DashboardPage />} />
        <Route path="championships" element={<ChampionshipsPage />} />
        <Route path="stages" element={<StagesPage />} />
        <Route path="stages/:id" element={<StageDetailPage />} />
        <Route path="applications" element={<ApplicationsPage />} />
        <Route path="teams" element={<TeamsPage />} />
        <Route path="dictionaries" element={<DictionariesPage />} />
        <Route path="imports/applications" element={<ImportApplicationsPage />} />
        <Route path="audit" element={<AuditPage />} />
        <Route path="me" element={<MeLayout />}>
          <Route index element={<MeOverviewPage />} />
          <Route path="profile" element={<MeProfilePage />} />
          <Route path="settings" element={<MeSettingsPage />} />
          <Route path="cars" element={<MeCarsPage />} />
          <Route path="applications" element={<MeApplicationsPage />} />
          <Route path="results" element={<MeResultsPage />} />
          <Route path="work" element={<MeWorkPage />} />
          <Route path="judging" element={<MeJudgingPage />} />
          <Route path="reports" element={<MeReportsPage />} />
          <Route path="admin" element={<MeAdminPage />} />
        </Route>
        <Route path="dba" element={<DbaHealthPage />} />
        <Route path="dba/backups" element={<DbaBackupsPage />} />
        <Route path="dba/maintenance" element={<DbaMaintenancePage />} />
        <Route path="dba/performance" element={<DbaPerformancePage />} />
        <Route path="dba/privileges" element={<DbaPrivilegesPage />} />
        <Route path="dba/emergency" element={<DbaEmergencyPage />} />
      </Route>
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}
