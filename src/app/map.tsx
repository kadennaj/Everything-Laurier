import React from 'react';
import { ScrollView } from 'react-native';
import { AccountGate } from '../components/AccountGate';
import { IntegratedCampusMap } from '../components/IntegratedCampusMap';
import { useAuth } from '../lib/auth';

export default function MapPage() {
  const { session } = useAuth();
  if (session) return <IntegratedCampusMap />;

  return <ScrollView contentContainerStyle={{ flexGrow: 1, justifyContent: 'center', padding: 24 }}>
    <AccountGate title="Sign in to use campus maps" icon="map">{null}</AccountGate>
  </ScrollView>;
}
