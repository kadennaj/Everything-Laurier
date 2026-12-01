import { notificationRequest } from './notifications';
import type { Session } from '@supabase/supabase-js';
import AsyncStorage from '@react-native-async-storage/async-storage';
import React, { createContext, useContext, useEffect, useRef, useState } from 'react';
import { AppState, Platform } from 'react-native';
import { AUTH_UNAVAILABLE, signInReviewAccount, authErrorMessage, normalizeEmail, requestEmailCode, RESEND_DELAY_MS, restorePendingEmailDraft, verifyEmailCode } from './auth-flow';
import { emailLoginEnabled, removeStoredSession, supabase } from './supabase';
import { useLocal } from './state';

const PENDING_EMAIL_KEY = 'everything-laurier-pending-email-v1';
const clearPendingEmail = () => { void AsyncStorage.removeItem(PENDING_EMAIL_KEY).catch(() => {}); };

type AuthState = {
  session: Session | null;
  ready: boolean;
  configured: boolean;
  recoveryError: string;
  pendingEmail: string;
  cooldownEmail: string;
  resendAvailableAt: number;
  busy: boolean;
  sendCode: (email: string, captchaToken: string) => Promise<void>;
  verifyCode: (code: string) => Promise<void>;
  reviewSignIn: (email: string, password: string, captchaToken: string) => Promise<void>;
  changeEmail: () => void;
  signOut: () => Promise<void>;
  deleteAccount: () => Promise<void>;
};

const AuthContext = createContext<AuthState | null>(null);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const { purgeSaved, notify } = useLocal();
  const [session, setSession] = useState<Session | null>(null);
  const [ready, setReady] = useState(!supabase);
  const [recoveryError, setRecoveryError] = useState('');
  const [pendingEmail, setPendingEmail] = useState('');
  const [cooldownEmail, setCooldownEmail] = useState('');
  const [resendAvailableAt, setResendAvailableAt] = useState(0);
  const [busy, setBusy] = useState(false);
  const inFlight = useRef(false);

  useEffect(() => {
    const client = supabase;
    if (!client) return;
    let active = true;
    let authEvents = 0;
    let signedIn = false;
    const { data: { subscription } } = client.auth.onAuthStateChange((_event, nextSession) => {
      if (!active) return;
      authEvents++;
      signedIn = !!nextSession;
      setSession(nextSession);
      if (nextSession) {
        setRecoveryError('');
        setPendingEmail('');
        clearPendingEmail();
      }
    });
    const initialEvents = authEvents;
    void Promise.allSettled([client.auth.getSession(), AsyncStorage.getItem(PENDING_EMAIL_KEY)]).then(([sessionResult, draftResult]) => {
      if (!active) return;
      if (sessionResult.status === 'rejected' || sessionResult.value.error) {
        setRecoveryError('Your session could not be restored. Please sign in again.');
      } else if (authEvents === initialEvents) {
        signedIn = !!sessionResult.value.data.session;
        setSession(sessionResult.value.data.session);
      }
      if (!signedIn && draftResult.status === 'fulfilled' && draftResult.value) {
        const draft = restorePendingEmailDraft(draftResult.value);
        if (draft) {
          setPendingEmail(draft.email);
          setCooldownEmail(draft.email);
          setResendAvailableAt(draft.sentAt + RESEND_DELAY_MS);
        } else {
          clearPendingEmail();
        }
      }
      setReady(true);
    });

    const updateRefresh = (state: string) => {
      if (state === 'active') void client.auth.startAutoRefresh();
      else void client.auth.stopAutoRefresh();
    };
    if (Platform.OS !== 'web') updateRefresh(AppState.currentState);
    const appState = Platform.OS !== 'web' ? AppState.addEventListener('change', updateRefresh) : null;
    return () => {
      active = false;
      subscription.unsubscribe();
      appState?.remove();
      if (Platform.OS !== 'web') void client.auth.stopAutoRefresh();
    };
  }, []);

  const userId = session?.user.id;
  useEffect(() => {
    if (!userId || !supabase) return;
    const client = supabase;
    let recorded = false;
    let pending = false;

    async function record() {
      if (recorded || pending) return;
      pending = true;
      try {
        const { data } = await client.rpc('record_app_session');
        recorded = data === true;
      } catch {
        // Connectivity failures must leave sign-in and browsing available.
      } finally {
        pending = false;
      }
    }

    void record();
    const subscription = AppState.addEventListener('change', state => { if (state === 'active') void record(); });
    return () => subscription.remove();
  }, [userId]);

  async function perform(action: () => Promise<void>) {
    if (inFlight.current) throw new Error('Please wait for the current account action to finish.');
    inFlight.current = true;
    setBusy(true);
    try { await action(); }
    finally { inFlight.current = false; setBusy(false); }
  }

  const sendCode = (email: string, captchaToken: string) => perform(async () => {
    if (!supabase || !emailLoginEnabled) throw new Error(AUTH_UNAVAILABLE);
    const normalizedEmail = normalizeEmail(email);
    if (normalizedEmail === cooldownEmail && Date.now() < resendAvailableAt) throw new Error('Please wait before requesting another code.');
    await requestEmailCode(supabase.auth, normalizedEmail, captchaToken);
    const sentAt = Date.now();
    setPendingEmail(normalizedEmail);
    setCooldownEmail(normalizedEmail);
    setResendAvailableAt(sentAt + RESEND_DELAY_MS);
    setRecoveryError('');
    try { await AsyncStorage.setItem(PENDING_EMAIL_KEY, JSON.stringify({ email: normalizedEmail, sentAt })); }
    catch { /* The code still works in this session if local storage is unavailable. */ }
  });

  const verifyCode = (code: string) => perform(async () => {
    if (!supabase || !emailLoginEnabled) throw new Error(AUTH_UNAVAILABLE);
    if (!pendingEmail) throw new Error('Enter your email to request a new code.');
    const verifiedSession = await verifyEmailCode(supabase.auth, pendingEmail, code);
    setSession(verifiedSession);
    setPendingEmail('');
    clearPendingEmail();
  });

  const reviewSignIn = (email: string, password: string, captchaToken: string) => perform(async () => {
    if (!supabase || !emailLoginEnabled) throw Error(AUTH_UNAVAILABLE);
    setSession(await signInReviewAccount(supabase.auth, email, password, captchaToken));
    setPendingEmail(''); clearPendingEmail();
  });

  const signOut = () => perform(async () => {
    if (!supabase) return;
    try {
      await notificationRequest('unregister').catch(() => {});
      const { error } = await supabase.auth.signOut({ scope: 'local' });
      if (error) throw error;
      setSession(null);
      setPendingEmail('');
      clearPendingEmail();
    } catch (error) { throw new Error(authErrorMessage(error, 'signout')); }
  });

  const deleteAccount = () => perform(async () => {
    if (!supabase || !session) throw new Error('Sign in before deleting your account.');
    const { data, error } = await supabase.functions.invoke('delete-account', { body: { confirm: true } });
    if (error || data?.deleted !== true) {
      let message = 'Your account deletion could not be confirmed. Sign in again and retry.';
      if (error && 'context' in error && error.context instanceof Response) {
        const details = await error.context.json().catch(() => null);
        if (typeof details?.error === 'string') message = details.error;
      }
      throw new Error(message);
    }
    // The account is already gone: local cleanup errors must never imply that
    // the backend account still exists or offer a second destructive request.
    await supabase.auth.signOut({ scope: 'local' }).catch(() => {});
    setSession(null);
    setPendingEmail('');
    setCooldownEmail('');
    setResendAvailableAt(0);
    const cleanup = await Promise.allSettled([removeStoredSession(), AsyncStorage.removeItem(PENDING_EMAIL_KEY), purgeSaved()]);
    notify(cleanup.some(result => result.status === 'rejected')
      ? 'Account deleted. Device storage could not be fully cleared; clear the app’s storage.'
      : 'Your account and personal records have been deleted.');
  });

  return <AuthContext.Provider value={{ session, ready, configured: !!supabase && emailLoginEnabled, recoveryError, pendingEmail,
    cooldownEmail, resendAvailableAt, busy, sendCode, verifyCode, reviewSignIn, signOut, deleteAccount,
    changeEmail: () => {
      if (!inFlight.current) {
        setPendingEmail('');
        clearPendingEmail();
      }
    },
  }}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) throw new Error('AuthProvider is missing');
  return context;
}
