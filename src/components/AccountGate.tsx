import { router } from 'expo-router';
import React from 'react';
import { ActivityIndicator } from 'react-native';
import { useAuth } from '../lib/auth';
import { colors } from '../lib/theme';
import { Button, Empty } from './ui';

export function AccountGate({ title, icon, children }: {
  title: string;
  icon: React.ComponentProps<typeof Empty>['icon'];
  children: React.ReactNode;
}) {
  const { ready, session } = useAuth();

  if (!ready) return <ActivityIndicator accessibilityLabel="Checking sign-in" color={colors.purple} />;
  if (session) return <>{children}</>;
  return <Empty title={title} icon={icon}
    action={<Button label="Sign in or create account" icon="mail" onPress={() => router.push('/login')} />} />;
}
