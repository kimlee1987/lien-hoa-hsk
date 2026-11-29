insert into public.curriculum_versions (code,name,status,description)
values ('LH-HSK-2026-1','Liên Hoa HSK 1–9 · Curriculum Draft','draft','Curriculum framework draft for Liên Hoa HSK; content not published.')
on conflict (code) do update set name=excluded.name, description=excluded.description;
insert into public.hsk_levels (curriculum_version_id,level,title,description,sort_order,is_published)
select cv.id, s.level, s.title, s.description, s.level, false
from public.curriculum_versions cv
cross join (values
(1,'HSK 1 · Foundation','Starter: basic greetings, personal information, common classroom and daily expressions.'),
(2,'HSK 2 · Elementary','Elementary: familiar routines, simple needs, short exchanges.'),
(3,'HSK 3 · Pre-intermediate','Pre-intermediate: everyday communication across common situations.'),
(4,'HSK 4 · Intermediate','Intermediate: longer exchanges, opinions and common social contexts.'),
(5,'HSK 5 · Upper-intermediate','Upper-intermediate: more complex texts, work and cultural topics.'),
(6,'HSK 6 · Advanced','Advanced: extended comprehension and nuanced expression.'),
(7,'HSK 7 · Advanced integrated','Advanced integrated skills and academic/professional contexts.'),
(8,'HSK 8 · Advanced specialist','Advanced precision, formal and specialized communication.'),
(9,'HSK 9 · Proficient','Proficient: flexible, sophisticated language use in complex contexts.')
) as s(level,title,description)
where cv.code='LH-HSK-2026-1'
on conflict do nothing;