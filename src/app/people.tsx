import { gridItemStyle } from '../lib/layout';
import { useContentLayout } from '../lib/use-content-layout';
import { router } from 'expo-router';
import React, { useEffect, useState } from 'react';
import { ActivityIndicator, Pressable, View } from 'react-native';
import { AccountGate } from '../components/AccountGate';
import { Button, Card, Empty, Icon, NavigationRow, PageHeading, Search, T, s } from '../components/ui';
import { ProgramProfile, StudentProgram, findStudentProfiles, listStudentPrograms } from '../lib/student-profiles';
import { colors as c } from '../lib/theme';

export default function People() {
  return <AccountGate title="Sign in to see student profiles" icon="users"><Directory /></AccountGate>;
}

function Directory() {
  const [programs, setPrograms] = useState<StudentProgram[]>([]);
  const [selected, setSelected] = useState<StudentProgram | null>(null);
  const [search, setSearch] = useState('');
  const [status, setStatus] = useState<'loading' | 'ready' | 'error'>('loading');
  const [retry, setRetry] = useState(0);

  useEffect(() => {
    let active = true;
    void listStudentPrograms().then(rows => {
      if (!active) return;
      setPrograms(rows);
      setStatus('ready');
    }).catch(() => { if (active) setStatus('error'); });
    return () => { active = false; };
  }, [retry]);

  if (selected) return <>
    <Button secondary label="All programs" icon="arrow-left" onPress={() => setSelected(null)} />
    <PageHeading title={selected.label} />
    <ProgramProfiles key={selected.program_key} program={selected} />
  </>;

  const matching = programs.filter(program => program.label.toLowerCase().includes(search.trim().toLowerCase()));
  return <>
    <PageHeading title="People" subtitle="Browse by program"
      action={<Button secondary label="Your profile" icon="user" onPress={() => router.push('/profile')} />} />
    <Search value={search} onChange={setSearch} placeholder="Find a program" />
    {status === 'loading' && <ActivityIndicator accessibilityLabel="Loading programs" color={c.purple} />}
    {status === 'error' && <Empty title="Programs could not load" icon="alert-circle"
      action={<Button secondary label="Try again" onPress={() => { setStatus('loading'); setRetry(value => value + 1); }} />} />}
    {status === 'ready' && (matching.length ? <Card>
      {matching.map((program, index) => <NavigationRow key={program.program_key} title={program.label}
        description={program.count === 1 ? '1 student' : `${program.count} students`}
        icon="folder" onPress={() => setSelected(program)} last={index === matching.length - 1} />)}
    </Card> : <Empty title={search ? 'No matching programs' : 'No profiles yet'} icon="users" />)}
  </>;
}

function ProgramProfiles({ program }: { program: StudentProgram }) {
  const { width, fontScale } = useContentLayout();
  const [results, setResults] = useState<ProgramProfile[]>([]);
  const [page, setPage] = useState(0);
  const [loading, setLoading] = useState(true);
  const [hasMore, setHasMore] = useState(false);
  const [error, setError] = useState(false);
  const [retry, setRetry] = useState(0);

  useEffect(() => {
    let active = true;
    void findStudentProfiles(program, page).then(rows => {
      if (!active) return;
      setResults(current => page === 0 ? rows : [...current, ...rows]);
      setHasMore(rows.length === 24);
    }).catch(() => { if (active) setError(true); })
      .finally(() => { if (active) setLoading(false); });
    return () => { active = false; };
  }, [program, page, retry]);

  return <>
    {!loading && !error && results.length === 0 && <Empty title="No profiles in this program" icon="users" />}
      <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: 18 }}>{results.map(person => <Card key={person.id} style={gridItemStyle(width, fontScale)}>
        <View style={{ height: 48, backgroundColor: c.background }} />
        <View style={{ padding: 22, gap: 13 }}>
          <View style={[s.row, { justifyContent: 'space-between', marginTop: -44 }]}>
            <View style={{ width: 68, height: 68, borderRadius: 23, borderWidth: 4, borderColor: c.surface, backgroundColor: c.peach, alignItems: 'center', justifyContent: 'center' }}>
              <T style={{ fontWeight: '600', fontSize: 25, color: c.purple }}>{person.display_name.slice(0, 1).toUpperCase()}</T>
            </View>

          </View>
          <View style={{ gap: 5 }}><T style={{ fontWeight: '600', fontSize: 20 }}>{person.display_name}</T><T muted>{person.program}{person.year_label ? ` · ${person.year_label}` : ''}</T></View>
          {!!person.bio && <T muted numberOfLines={3} style={{ lineHeight: 22 }}>{person.bio}</T>}
          <Pressable accessibilityRole="button" accessibilityLabel={`View ${person.display_name}'s profile`} onPress={() => router.push(`/student/${person.id}`)}
            style={[s.row, { justifyContent: 'space-between', minHeight: 46, borderTopWidth: 1, borderTopColor: c.border, paddingTop: 12 }]}>
            <T style={{ fontWeight: '600', color: c.purple }}>View profile</T><Icon name="arrow-right" color={c.purple} size={18} />
          </Pressable>
        </View>
      </Card>)}</View>
    {loading && <ActivityIndicator accessibilityLabel="Loading profiles" color={c.purple} />}
    {error && <Empty title="Profiles could not load" icon="alert-circle"
      action={<Button secondary label="Try again" onPress={() => { setError(false); setLoading(true); setRetry(value => value + 1); }} />} />}
    {!loading && !error && hasMore && <Button secondary label="Show more students" onPress={() => { setLoading(true); setPage(value => value + 1); }} />}
  </>;
}
