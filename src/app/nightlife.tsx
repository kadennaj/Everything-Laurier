import React from 'react';
import { router, useLocalSearchParams } from 'expo-router';
import { AccountGate } from '../components/AccountGate';
import { InstagramFeed } from '../components/InstagramFeed';
import { LineCheckIns } from '../components/LineCheckIns';
import { NightlifeAgeBoundary } from '../components/NightlifeAgeGate';
import { Button, PageHeading } from '../components/ui';
import { notificationSource } from '../lib/notification-fields';

export default function Nightlife() {
  const { source } = useLocalSearchParams<{ source?: string }>();

  return <NightlifeAgeBoundary>
    <PageHeading title="Nightlife" />
    <AccountGate title="Sign in to see venue wait times" icon="clock">
      <LineCheckIns />
    </AccountGate>
    <Button secondary label="Venue notifications" icon="bell" onPress={() => router.push('/notifications')} />
    <InstagramFeed source={notificationSource(source)} />
  </NightlifeAgeBoundary>;
}
