create table if not exists public.hanzi_radicals (
  radical text primary key,
  radical_name_vi text not null,
  meaning_vi text not null,
  stroke_count smallint null check (stroke_count is null or stroke_count between 1 and 17),
  source_label text not null default 'Liên Hoa HSK curated',
  source_license text not null default 'Liên Hoa HSK original content',
  created_at timestamptz not null default now()
);
create table if not exists public.hanzi_character_catalog (
  character text primary key check (char_length(character) = 1),
  pinyin text null,
  meaning_vi text null,
  stroke_count smallint null check (stroke_count is null or stroke_count between 1 and 64),
  radical text null references public.hanzi_radicals(radical),
  structure text null check (structure is null or structure in ('left_right','top_bottom','enclosure','single','left_middle_right','top_middle_bottom','other')),
  components jsonb not null default '[]'::jsonb,
  data_source text null,
  data_license text null,
  data_version text null,
  reviewed boolean not null default false,
  updated_at timestamptz not null default now()
);
create table if not exists public.hanzi_vocabulary_character_map (
  vocabulary_id uuid not null references public.vocabulary(id) on delete cascade,
  character text not null references public.hanzi_character_catalog(character) on delete cascade,
  character_position smallint not null check (character_position >= 0),
  primary key (vocabulary_id, character_position)
);
alter table public.hanzi_radicals enable row level security;
alter table public.hanzi_character_catalog enable row level security;
alter table public.hanzi_vocabulary_character_map enable row level security;
create policy "radicals readable" on public.hanzi_radicals for select to anon, authenticated using (true);
create policy "catalog readable" on public.hanzi_character_catalog for select to anon, authenticated using (true);
create policy "character map readable" on public.hanzi_vocabulary_character_map for select to anon, authenticated using (exists (select 1 from public.vocabulary v where v.id = vocabulary_id and v.is_published = true));
grant select on public.hanzi_radicals, public.hanzi_character_catalog, public.hanzi_vocabulary_character_map to anon, authenticated;
grant insert, update, delete on public.hanzi_radicals, public.hanzi_character_catalog, public.hanzi_vocabulary_character_map to authenticated;