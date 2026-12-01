import React, { useEffect, useState } from 'react';
import { ActivityIndicator, View } from 'react-native';
import { AcademicProgram, listLaurierPrograms } from '../lib/student-profiles';
import { colors } from '../lib/theme';
import { Button, Card, NavigationRow, Search, T } from './ui';

const UNLISTED = 'Other or unlisted program';
const PAGE_SIZE = 10;

export function ProgramPicker({ value, onChange }: {
  value: string;
  onChange: (program: string) => void;
}) {
  const [open, setOpen] = useState(false);
  const [programs, setPrograms] = useState<AcademicProgram[] | null>(null);
  const [query, setQuery] = useState('');
  const [limit, setLimit] = useState(PAGE_SIZE);
  const [failed, setFailed] = useState(false);
  const [attempt, setAttempt] = useState(0);

  useEffect(() => {
    if (!open || programs) return;
    let active = true;
    void listLaurierPrograms().then(data => { if (active) setPrograms(data); })
      .catch(() => { if (active) setFailed(true); });
    return () => { active = false; };
  }, [open, programs, attempt]);

  const words = query.toLowerCase().replace(/[^\p{L}\p{N}]+/gu, ' ').trim().split(/\s+/).filter(Boolean);
  const matching = programs?.filter(program => {
    const text = [program.label, ...program.aliases].join(' ').toLowerCase();
    return words.every(word => text.includes(word));
  }) ?? [];

  function choose(label: string) {
    onChange(label);
    setOpen(false);
    setQuery('');
    setLimit(PAGE_SIZE);
  }

  return <View style={{ gap: 10 }}>
    <T style={{ fontWeight: '500', fontSize: 17 }}>Program</T>
    {!!value && <T>{value}</T>}
    <View style={{ alignItems: 'flex-start' }}>
      <Button secondary label={open ? 'Close programs' : value ? 'Change program' : 'Choose your program'}
        icon={open ? 'x' : 'chevron-down'} onPress={() => setOpen(current => !current)} />
    </View>
    {open && <>
      {!programs && !failed && <ActivityIndicator accessibilityLabel="Loading Laurier programs" color={colors.purple} />}
      {!programs && failed && <>
        <T accessibilityRole="alert">Programs could not load.</T>
        <Button secondary label="Try again" onPress={() => { setFailed(false); setAttempt(current => current + 1); }} />
      </>}
      {programs && <>
        <Search value={query} onChange={text => { setQuery(text); setLimit(PAGE_SIZE); }}
          placeholder="Search Laurier programs" />
        {matching.length > 0 ? <Card>
          {matching.slice(0, limit).map((program, index) => <NavigationRow key={program.label}
            title={program.label} icon="book-open" onPress={() => choose(program.label)}
            last={index === Math.min(matching.length, limit) - 1} />)}
        </Card> : <T muted>No matching programs</T>}
        {matching.length > limit && <Button secondary label="Show more programs"
          onPress={() => setLimit(current => current + PAGE_SIZE)} />}
        <Button secondary label={UNLISTED} onPress={() => choose(UNLISTED)} />
      </>}
    </>}
  </View>;
}
