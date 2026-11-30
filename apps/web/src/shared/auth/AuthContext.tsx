import React, { createContext, useContext, useState, useEffect, useCallback } from 'react';
import { useQueryClient } from '@tanstack/react-query';
import { api, setToken, clearToken, getToken } from '../api/client';
import { ROLE_LABELS } from '@driftcontrol/shared';
import type { AppRole } from '@driftcontrol/shared';

export interface User {
  id: string;
  login: string;
  email: string;
  fullName: string;
  phone?: string | null;
  roles: AppRole[];
  permissions: string[];
  settings?: { theme: string; locale: string };
}

interface RegisterData {
  login: string;
  email: string;
  password: string;
  fullName: string;
  phone?: string;
  accountType?: 'DRIVER' | 'SPECTATOR';
}

interface AuthContextType {
  user: User | null;
  loading: boolean;
  login: (login: string, password: string) => Promise<void>;
  register: (data: RegisterData) => Promise<void>;
  logout: () => Promise<void>;
  refreshUser: () => Promise<void>;
  hasPermission: (perm: string) => boolean;
  hasRole: (role: AppRole) => boolean;
  primaryRoleLabel: string;
}

const AuthContext = createContext<AuthContextType | null>(null);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const queryClient = useQueryClient();
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);

  const applyTheme = (theme: string) => {
    document.documentElement.setAttribute('data-theme', theme);
  };

  const fetchMe = useCallback(async () => {
    if (!getToken()) {
      setLoading(false);
      return;
    }
    try {
      const me = await api<User>('/auth/me');
      setUser(me);
      applyTheme(me.settings?.theme || 'dark');
    } catch {
      clearToken();
      queryClient.clear();
      setUser(null);
    } finally {
      setLoading(false);
    }
  }, [queryClient]);

  useEffect(() => { fetchMe(); }, [fetchMe]);

  const login = async (loginStr: string, password: string) => {
    const res = await api<{ accessToken: string; user: User }>('/auth/login', {
      method: 'POST',
      body: JSON.stringify({ login: loginStr, password }),
    });
    queryClient.clear();
    setToken(res.accessToken);
    setUser(res.user);
    applyTheme(res.user.settings?.theme || 'dark');
  };

  const register = async (data: RegisterData) => {
    const res = await api<{ accessToken: string; user: User }>('/auth/register', {
      method: 'POST',
      body: JSON.stringify(data),
    });
    queryClient.clear();
    setToken(res.accessToken);
    setUser(res.user);
    applyTheme(res.user.settings?.theme || 'dark');
  };

  const logout = async () => {
    const revoke = api('/auth/logout', { method: 'POST' }).catch(() => undefined);
    clearToken();
    queryClient.clear();
    setUser(null);
    await revoke;
  };

  const hasPermission = (perm: string) => user?.permissions.includes(perm) ?? false;
  const hasRole = (role: AppRole) => user?.roles.includes(role) ?? false;
  const primaryRoleLabel = user?.roles[0] ? ROLE_LABELS[user.roles[0]] : '';

  return (
    <AuthContext.Provider value={{ user, loading, login, register, logout, refreshUser: fetchMe, hasPermission, hasRole, primaryRoleLabel }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
