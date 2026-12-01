-- Program names and credential types from https://www.wlu.ca/programs/, retrieved 2026-12-01.
-- Additional programs: the 2027 undergraduate viewbook and current-student program guides.
-- https://www.wlu.ca/future-students/undergraduate/assets/documents/laurier-domestic-viewbook.pdf
-- https://students.wlu.ca/programs/
-- Campus copies and undergraduate degree variants of the same named subject share a folder.
create table private.laurier_programs (
  program_key text primary key,
  subject text not null,
  label text not null unique check (char_length(label) <= 120),
  undergraduate_bachelors boolean not null
);

create table private.laurier_program_aliases (
  alias text primary key,
  program_key text not null references private.laurier_programs(program_key)
);

create function private.normalize_laurier_program(value text) returns text
language sql immutable security invoker set search_path = '' as $$
  select btrim(regexp_replace(lower(value), '[^[:alnum:]]+', ' ', 'g'));
$$;

insert into private.laurier_programs (program_key, subject, label, undergraduate_bachelors) values
  ('accounting-graduate-diploma', 'Accounting', 'Accounting (Graduate Diploma)', false),
  ('ancient-studies-ba', 'Ancient Studies', 'Ancient Studies (BA)', true),
  ('anthropology-ba', 'Anthropology', 'Anthropology (BA)', true),
  ('applied-computing-mac', 'Applied Computing', 'Applied Computing (MAC)', false),
  ('applied-expressive-arts-and-psychotherapy-graduate-diploma', 'Applied Expressive Arts and Psychotherapy', 'Applied Expressive Arts and Psychotherapy (Graduate Diploma)', false),
  ('applied-health-sciences-basc', 'Applied Health Sciences', 'Applied Health Sciences (BASc)', true),
  ('applied-politics-map', 'Applied Politics', 'Applied Politics (MAP)', false),
  ('archaeology-and-heritage-studies-ba', 'Archaeology and Heritage Studies', 'Archaeology and Heritage Studies (BA)', true),
  ('artist-graduate-diploma', 'Artist', 'Artist (Graduate Diploma)', false),
  ('arts-degree-law-degree-university-of-sussex-ba-llb', 'Arts Degree + Law Degree, University of Sussex', 'Arts Degree + Law Degree, University of Sussex (BA/LLB)', false),
  ('arts-degree-master-of-business-administration-ba-mba', 'Arts Degree + Master of Business Administration', 'Arts Degree + Master of Business Administration (BA/MBA)', false),
  ('arts-degree-master-s-degree-ba-ma-map-mipp', 'Arts Degree + Master’s Degree', 'Arts Degree + Master’s Degree (BA/MA/MAP/MIPP)', false),
  ('arts-degree-master-s-degree-cardiff-university-ba-ma-msc', 'Arts Degree + Master''s Degree, Cardiff University', 'Arts Degree + Master''s Degree, Cardiff University (BA/MA/MSc)', false),
  ('arts-degree-master-s-degree-university-of-sussex-ba-ma-msc', 'Arts Degree + Master''s Degree, University of Sussex', 'Arts Degree + Master''s Degree, University of Sussex (BA/MA/MSc)', false),
  ('biochemistry-and-biotechnology-bsc', 'Biochemistry and Biotechnology', 'Biochemistry and Biotechnology (BSc)', true),
  ('biological-and-chemical-sciences-phd', 'Biological and Chemical Sciences', 'Biological and Chemical Sciences (PhD)', false),
  ('biology-ba-bsc', 'Biology', 'Biology (BA/BSc)', true),
  ('business-administration-bba', 'Business Administration', 'Business Administration (BBA)', true),
  ('business-administration-computer-science-bba-bsc', 'Business Administration + Computer Science', 'Business Administration + Computer Science (BBA/BSc)', false),
  ('business-administration-computer-science-university-of-waterloo-bba-bcs', 'Business Administration + Computer Science, University of Waterloo', 'Business Administration + Computer Science, University of Waterloo (BBA/BCS)', false),
  ('business-administration-diploma', 'Business Administration', 'Business Administration (Diploma)', false),
  ('business-administration-financial-mathematics-and-analytics-bba-ba', 'Business Administration + Financial Mathematics and Analytics', 'Business Administration + Financial Mathematics and Analytics (BBA/BA)', false),
  ('business-administration-graduate-diploma', 'Business Administration', 'Business Administration (Graduate Diploma)', false),
  ('business-administration-mathematics-university-of-waterloo-bba-bmath', 'Business Administration + Mathematics, University of Waterloo', 'Business Administration + Mathematics, University of Waterloo (BBA/BMath)', false),
  ('business-administration-mba', 'Business Administration', 'Business Administration (MBA)', false),
  ('business-economics-ma', 'Business Economics', 'Business Economics (MA)', false),
  ('business-technology-management-bbtm', 'Business Technology Management', 'Business Technology Management (BBTM)', true),
  ('chemistry-bsc', 'Chemistry', 'Chemistry (BSc)', true),
  ('chemistry-msc', 'Chemistry', 'Chemistry (MSc)', false),
  ('christianity-interfaith-dialogue-and-community-engagement-ba', 'Christianity, Interfaith Dialogue, and Community Engagement', 'Christianity, Interfaith Dialogue, and Community Engagement (BA)', true),
  ('communication-studies-ba', 'Communication Studies', 'Communication Studies (BA)', true),
  ('communication-studies-ma', 'Communication Studies', 'Communication Studies (MA)', false),
  ('community-music-ma', 'Community Music', 'Community Music (MA)', false),
  ('computer-science-ba-bsc', 'Computer Science', 'Computer Science (BA/BSc)', true),
  ('computer-science-mcs', 'Computer Science', 'Computer Science (MCS)', false),
  ('computer-science-post-baccalaureate-certificate', 'Computer Science', 'Computer Science (Post-Baccalaureate Certificate)', false),
  ('criminology-and-policing-ba', 'Criminology and Policing', 'Criminology and Policing (BA)', true),
  ('criminology-ba', 'Criminology', 'Criminology (BA)', true),
  ('criminology-ma', 'Criminology', 'Criminology (MA)', false),
  ('criminology-master-s-degree-ba-ma', 'Criminology + Master''s Degree', 'Criminology + Master''s Degree (BA/MA)', false),
  ('cultural-analysis-and-social-theory-ma', 'Cultural Analysis and Social Theory', 'Cultural Analysis and Social Theory (MA)', false),
  ('cultural-studies-ba', 'Cultural Studies', 'Cultural Studies (BA)', true),
  ('data-science-bsc', 'Data Science', 'Data Science (BSc)', true),
  ('divinity-mdiv', 'Divinity', 'Divinity (MDiv)', false),
  ('economics-and-accounting-ba', 'Economics and Accounting', 'Economics and Accounting (BA)', true),
  ('economics-and-data-analytics-ba', 'Economics and Data Analytics', 'Economics and Data Analytics (BA)', true),
  ('economics-and-financial-management-ba', 'Economics and Financial Management', 'Economics and Financial Management (BA)', true),
  ('economics-ba', 'Economics', 'Economics (BA)', true),
  ('education-bed', 'Education', 'Education (BEd)', true),
  ('education-med', 'Education', 'Education (MEd)', false),
  ('educational-studies-phd', 'Educational Studies', 'Educational Studies (PhD)', false),
  ('english-and-film-studies-ma', 'English and Film Studies', 'English and Film Studies (MA)', false),
  ('english-and-film-studies-phd', 'English and Film Studies', 'English and Film Studies (PhD)', false),
  ('english-ba', 'English', 'English (BA)', true),
  ('environmental-science-bsc', 'Environmental Science', 'Environmental Science (BSc)', true),
  ('environmental-studies-ba', 'Environmental Studies', 'Environmental Studies (BA)', true),
  ('faith-and-community-ba', 'Faith and Community', 'Faith and Community (BA)', true),
  ('film-studies-ba', 'Film Studies', 'Film Studies (BA)', true),
  ('film-studies-vancouver-film-school-diploma-ba', 'Film Studies + Vancouver Film School Diploma', 'Film Studies + Vancouver Film School Diploma (BA)', false),
  ('finance-and-management-analytics-mfin-msc', 'Finance and Management Analytics', 'Finance and Management Analytics (MFin/MSc)', false),
  ('finance-mfin', 'Finance', 'Finance (MFin)', false),
  ('financial-mathematics-and-analytics-ba-bsc', 'Financial Mathematics and Analytics', 'Financial Mathematics and Analytics (BA/BSc)', true),
  ('french-ba', 'French', 'French (BA)', true),
  ('game-design-and-development-ba', 'Game Design and Development', 'Game Design and Development (BA)', true),
  ('geography-and-geomatics-bsc', 'Geography and Geomatics', 'Geography and Geomatics (BSc)', true),
  ('geography-ba-bsc', 'Geography', 'Geography (BA/BSc)', true),
  ('geography-ma', 'Geography', 'Geography (MA)', false),
  ('geography-mes', 'Geography', 'Geography (MES)', false),
  ('geography-msc', 'Geography', 'Geography (MSc)', false),
  ('geography-phd', 'Geography', 'Geography (PhD)', false),
  ('global-crime-and-justice-certificate', 'Global Crime and Justice', 'Global Crime and Justice (Certificate)', false),
  ('global-governance-phd', 'Global Governance', 'Global Governance (PhD)', false),
  ('global-justice-religion-and-culture-ma', 'Global Justice, Religion and Culture', 'Global Justice, Religion and Culture (MA)', false),
  ('global-studies-ba', 'Global Studies', 'Global Studies (BA)', true),
  ('health-sciences-bsc', 'Health Sciences', 'Health Sciences (BSc)', true),
  ('health-sciences-msc', 'Health Sciences', 'Health Sciences (MSc)', false),
  ('health-studies-ba', 'Health Studies', 'Health Studies (BA)', true),
  ('health-studies-master-of-science-brighton-and-sussex-medical-school-ba-msc', 'Health Studies + Master of Science, Brighton and Sussex Medical School', 'Health Studies + Master of Science, Brighton and Sussex Medical School (BA/MSc)', false),
  ('history-ba', 'History', 'History (BA)', true),
  ('history-ma', 'History', 'History (MA)', false),
  ('history-phd', 'History', 'History (PhD)', false),
  ('honours-science-bsc', 'Honours Science', 'Honours Science (BSc)', true),
  ('human-relationships-phd', 'Human Relationships', 'Human Relationships (PhD)', false),
  ('human-rights-ba', 'Human Rights', 'Human Rights (BA)', true),
  ('human-rights-master-s-degree-university-of-sussex-ba-ma-msc', 'Human Rights + Master''s Degree, University of Sussex', 'Human Rights + Master''s Degree, University of Sussex (BA/MA/MSc)', false),
  ('humanities-with-leadership-foundations-ba', 'Humanities with Leadership Foundations', 'Humanities with Leadership Foundations (BA)', true),
  ('indigenous-studies-ba', 'Indigenous Studies', 'Indigenous Studies (BA)', true),
  ('integrative-biology-msc', 'Integrative Biology', 'Integrative Biology (MSc)', false),
  ('intermediate-economics-i-and-ii-certificate', 'Intermediate Economics I and II', 'Intermediate Economics I and II (Certificate)', false),
  ('international-education-studies-ba', 'International Education Studies', 'International Education Studies (BA)', true),
  ('international-public-policy-mipp', 'International Public Policy', 'International Public Policy (MIPP)', false),
  ('kinesiology-bkin', 'Kinesiology', 'Kinesiology (BKin)', true),
  ('kinesiology-msc', 'Kinesiology', 'Kinesiology (MSc)', false),
  ('kinesiology-phd', 'Kinesiology', 'Kinesiology (PhD)', false),
  ('languages-ba', 'Languages', 'Languages (BA)', true),
  ('law-and-society-ba', 'Law and Society', 'Law and Society (BA)', true),
  ('leadership-ba', 'Leadership', 'Leadership (BA)', true),
  ('management-analytics-msc', 'Management Analytics', 'Management Analytics (MSc)', false),
  ('management-msc', 'Management', 'Management (MSc)', false),
  ('management-phd', 'Management', 'Management (PhD)', false),
  ('mathematical-and-statistical-modelling-phd', 'Mathematical and Statistical Modelling', 'Mathematical and Statistical Modelling (PhD)', false),
  ('mathematics-and-data-analytics-bsc', 'Mathematics and Data Analytics', 'Mathematics and Data Analytics (BSc)', true),
  ('mathematics-ba-bsc', 'Mathematics', 'Mathematics (BA/BSc)', true),
  ('mathematics-msc', 'Mathematics', 'Mathematics (MSc)', false),
  ('medieval-and-medievalism-studies-ba', 'Medieval and Medievalism Studies', 'Medieval and Medievalism Studies (BA)', true),
  ('multidisciplinary-studies-ba', 'Multidisciplinary Studies', 'Multidisciplinary Studies (BA)', true),
  ('multidisciplinary-studies-juris-doctor-griffith-university-ba-jd', 'Multidisciplinary Studies + Juris Doctor, Griffith University', 'Multidisciplinary Studies + Juris Doctor, Griffith University (BA/JD)', false),
  ('music-bmus', 'Music', 'Music (BMus)', true),
  ('music-collaboration-curation-and-creative-performance-mmus', 'Music: Collaboration, Curation, and Creative Performance', 'Music: Collaboration, Curation, and Creative Performance (MMus)', false),
  ('music-phd', 'Music', 'Music (PhD)', false),
  ('music-therapy-bmt', 'Music Therapy', 'Music Therapy (BMT)', true),
  ('music-therapy-mmt', 'Music Therapy', 'Music Therapy (MMT)', false),
  ('navigating-the-music-industry-ecosystem-certificate', 'Navigating the Music Industry Ecosystem', 'Navigating the Music Industry Ecosystem (Certificate)', false),
  ('north-american-studies-ba', 'North American Studies', 'North American Studies (BA)', true),
  ('paramedicine-bsc', 'Paramedicine', 'Paramedicine (BSc)', true),
  ('philosophy-ba', 'Philosophy', 'Philosophy (BA)', true),
  ('philosophy-ma', 'Philosophy', 'Philosophy (MA)', false),
  ('policing-ba', 'Policing', 'Policing (BA)', true),
  ('policing-for-working-or-retired-police-officers-ba', 'Policing for Working or Retired Police Officers', 'Policing for Working or Retired Police Officers (BA)', true),
  ('political-science-ba', 'Political Science', 'Political Science (BA)', true),
  ('psychology-and-neuroscience-bsc', 'Psychology and Neuroscience', 'Psychology and Neuroscience (BSc)', true),
  ('psychology-ba-bsc', 'Psychology', 'Psychology (BA/BSc)', true),
  ('psychology-ma', 'Psychology', 'Psychology (MA)', false),
  ('psychology-msc', 'Psychology', 'Psychology (MSc)', false),
  ('psychology-phd', 'Psychology', 'Psychology (PhD)', false),
  ('public-safety-and-leadership-ba', 'Public Safety and Leadership', 'Public Safety and Leadership (BA)', true),
  ('public-safety-ba', 'Public Safety', 'Public Safety (BA)', true),
  ('public-safety-graduate-diploma', 'Public Safety', 'Public Safety (Graduate Diploma)', false),
  ('public-safety-mps', 'Public Safety', 'Public Safety (MPS)', false),
  ('religion-and-culture-ba', 'Religion and Culture', 'Religion and Culture (BA)', true),
  ('religion-culture-and-society-phd', 'Religion, Culture, and Society', 'Religion, Culture, and Society (PhD)', false),
  ('science-degree-law-degree-university-of-sussex-bsc-llb', 'Science Degree + Law Degree, University of Sussex', 'Science Degree + Law Degree, University of Sussex (BSc/LLB)', false),
  ('science-degree-master-of-business-administration-ba-bsc-bkin-mba', 'Science Degree + Master of Business Administration', 'Science Degree + Master of Business Administration (BA/BSc/BKin/MBA)', false),
  ('social-justice-and-community-engagement-ma', 'Social Justice and Community Engagement', 'Social Justice and Community Engagement (MA)', false),
  ('social-work-bsw', 'Social Work', 'Social Work (BSW)', true),
  ('social-work-msw', 'Social Work', 'Social Work (MSW)', false),
  ('social-work-phd', 'Social Work', 'Social Work (PhD)', false),
  ('sociology-ba', 'Sociology', 'Sociology (BA)', true),
  ('sociology-ma', 'Sociology', 'Sociology (MA)', false),
  ('spanish-ba', 'Spanish', 'Spanish (BA)', true),
  ('spiritual-care-and-psychotherapy-graduate-diploma', 'Spiritual Care and Psychotherapy', 'Spiritual Care and Psychotherapy (Graduate Diploma)', false),
  ('theology-and-divinity-ma-mdiv', 'Theology and Divinity', 'Theology and Divinity (MA/MDiv)', false),
  ('theology-ma', 'Theology', 'Theology (MA)', false),
  ('user-experience-design-bdes', 'User Experience Design', 'User Experience Design (BDes)', true),
  ('user-experience-design-msc', 'User Experience Design', 'User Experience Design (MSc)', false),
  ('water-science-and-environmental-health-bsc', 'Water Science and Environmental Health', 'Water Science and Environmental Health (BSc)', true),
  ('women-and-gender-studies-ba', 'Women and Gender Studies', 'Women and Gender Studies (BA)', true),
  ('youth-and-children-s-studies-ba', 'Youth and Children’s Studies', 'Youth and Children’s Studies (BA)', true);

insert into private.laurier_program_aliases (alias, program_key)
select private.normalize_laurier_program(label), program_key from private.laurier_programs;

-- A bare subject name belongs to the matching undergraduate program when one exists.
-- For graduate-only subjects, a bare name needs a single unambiguous program.
insert into private.laurier_program_aliases (alias, program_key)
select private.normalize_laurier_program(subject),
  coalesce(min(program_key) filter (where undergraduate_bachelors), min(program_key))
from private.laurier_programs
group by 1
having count(*) = 1 or count(*) filter (where undergraduate_bachelors) = 1
on conflict (alias) do nothing;

-- Common legacy entries and official degree abbreviations.
insert into private.laurier_program_aliases (alias, program_key) values
  ('bba', 'business-administration-bba'),
  ('business', 'business-administration-bba'),
  ('honours bba', 'business-administration-bba'),
  ('bachelor of business administration', 'business-administration-bba'),
  ('business administration bba', 'business-administration-bba'),
  ('mba', 'business-administration-mba'),
  ('master of business administration', 'business-administration-mba'),
  ('bba finmath', 'business-administration-financial-mathematics-and-analytics-bba-ba'),
  ('bba financial math', 'business-administration-financial-mathematics-and-analytics-bba-ba'),
  ('bba financial mathematics', 'business-administration-financial-mathematics-and-analytics-bba-ba'),
  ('bba and financial math', 'business-administration-financial-mathematics-and-analytics-bba-ba'),
  ('financial math and bba double degree', 'business-administration-financial-mathematics-and-analytics-bba-ba'),
  ('business administration financial mathematics', 'business-administration-financial-mathematics-and-analytics-bba-ba'),
  ('business administration and financial mathematics', 'business-administration-financial-mathematics-and-analytics-bba-ba'),
  ('business administration and financial mathematics and analytics', 'business-administration-financial-mathematics-and-analytics-bba-ba'),
  ('bba bsc computer science', 'business-administration-computer-science-bba-bsc'),
  ('computer science bsc and bba', 'business-administration-computer-science-bba-bsc'),
  ('bba bsc cs', 'business-administration-computer-science-bba-bsc'),
  ('bba bcs', 'business-administration-computer-science-university-of-waterloo-bba-bcs'),
  ('bba uw cs', 'business-administration-computer-science-university-of-waterloo-bba-bcs'),
  ('bba university of waterloo computer science', 'business-administration-computer-science-university-of-waterloo-bba-bcs'),
  ('bba bmath', 'business-administration-mathematics-university-of-waterloo-bba-bmath'),
  ('bba uw math', 'business-administration-mathematics-university-of-waterloo-bba-bmath'),
  ('bba university of waterloo mathematics', 'business-administration-mathematics-university-of-waterloo-bba-bmath'),
  ('btm', 'business-technology-management-bbtm'),
  ('bbtm', 'business-technology-management-bbtm'),
  ('bkin', 'kinesiology-bkin'),
  ('kin', 'kinesiology-bkin'),
  ('kinesiology and physical education', 'kinesiology-bkin'),
  ('bachelor of kinesiology', 'kinesiology-bkin'),
  ('communications', 'communication-studies-ba'),
  ('communications studies', 'communication-studies-ba'),
  ('communications with management', 'communication-studies-ba'),
  ('communication studies with management option', 'communication-studies-ba'),
  ('comp sci', 'computer-science-ba-bsc'),
  ('compsci', 'computer-science-ba-bsc'),
  ('computer science honours', 'computer-science-ba-bsc'),
  ('computer science ba', 'computer-science-ba-bsc'),
  ('computer science bsc', 'computer-science-ba-bsc'),
  ('finmath', 'financial-mathematics-and-analytics-ba-bsc'),
  ('financial math', 'financial-mathematics-and-analytics-ba-bsc'),
  ('financial mathematics', 'financial-mathematics-and-analytics-ba-bsc'),
  ('financial math and analytics', 'financial-mathematics-and-analytics-ba-bsc'),
  ('psych', 'psychology-ba-bsc'),
  ('psychology ba', 'psychology-ba-bsc'),
  ('psychology bsc', 'psychology-ba-bsc'),
  ('health science', 'health-sciences-bsc'),
  ('health sci', 'health-sciences-bsc'),
  ('mcs', 'computer-science-mcs'),
  ('master of computer science', 'computer-science-mcs'),
  ('hmld', 'humanities-with-leadership-foundations-ba'),
  ('applied water science', 'water-science-and-environmental-health-bsc')
on conflict (alias) do nothing;

revoke all on private.laurier_programs, private.laurier_program_aliases from public, anon, authenticated;
grant select on private.laurier_programs, private.laurier_program_aliases to authenticated;

-- Existing self-entered program text is retained. Unknown entries stay together until updated.
create view private.student_directory_program_members with (security_invoker = true) as
select p.id, p.display_name, p.program, p.year_label, p.bio,
  coalesce(c.program_key, 'unlisted') as program_key,
  coalesce(c.label, 'Other or unlisted program') as program_label
from public.student_profiles p
left join private.laurier_program_aliases a on a.alias = private.normalize_laurier_program(p.program)
left join private.laurier_programs c on c.program_key = a.program_key
where p.is_discoverable and p.moderation_status = 'approved';

revoke all on private.student_directory_program_members from public, anon, authenticated;
grant select on private.student_directory_program_members to authenticated;

create or replace function public.student_programs()
returns table (program_key text, label text, count bigint)
language sql stable security invoker set search_path = '' as $$
  select p.program_key, p.program_label, count(*)
  from private.student_directory_program_members p
  group by p.program_key, p.program_label
  order by (p.program_key = 'unlisted'), p.program_label;
$$;

create or replace function public.students_in_program(p_program text, p_page integer default 0)
returns table (id uuid, display_name text, program text, year_label text, bio text)
language sql stable security invoker set search_path = '' as $$
  select p.id, p.display_name, p.program, p.year_label, p.bio
  from private.student_directory_program_members p
  where p.program_key = p_program
  order by p.display_name, p.id
  limit 24 offset greatest(p_page, 0)::bigint * 24;
$$;

create function public.laurier_program_catalog()
returns table (label text, aliases text[])
language sql stable security invoker set search_path = '' as $$
  select c.label, coalesce(array_agg(a.alias order by a.alias) filter (where a.alias is not null), '{}')
  from private.laurier_programs c
  left join private.laurier_program_aliases a on a.program_key = c.program_key
  group by c.program_key, c.label
  order by c.label;
$$;

revoke all on function private.normalize_laurier_program(text), public.laurier_program_catalog() from public, anon, authenticated;
grant execute on function private.normalize_laurier_program(text), public.laurier_program_catalog() to authenticated;
