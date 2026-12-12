-- شغّل الملف ده كله مرة واحدة في Supabase → SQL Editor
-- ⚠️ غيّر الإيميل ده لإيميلك اللي هتعمل بيه حساب الأدمن:
--    'you@example.com'  (موجود في 5 أماكن تحت)

create table if not exists public.photos (
  slot text primary key,            -- tree-0..tree-11 / month-0..month-11
  url  text not null,
  updated_at timestamptz default now()
);
create table if not exists public.settings (
  key text primary key,             -- password, song_url, card_url, closing_text, cap-0..cap-11
  value text
);

alter table public.photos   enable row level security;
alter table public.settings enable row level security;

create policy "public read photos"   on public.photos   for select using (true);
create policy "public read settings" on public.settings for select using (true);

create policy "owner write photos" on public.photos for all
  using (auth.jwt()->>'email' = 'you@example.com')
  with check (auth.jwt()->>'email' = 'you@example.com');
create policy "owner write settings" on public.settings for all
  using (auth.jwt()->>'email' = 'you@example.com')
  with check (auth.jwt()->>'email' = 'you@example.com');

-- مخزن الصور والأغنية (عام للقراءة)
insert into storage.buckets (id, name, public) values ('gift','gift',true)
on conflict (id) do update set public = true;

create policy "public read gift files" on storage.objects for select
  using (bucket_id = 'gift');
create policy "owner write gift files" on storage.objects for all
  using (bucket_id = 'gift' and auth.jwt()->>'email' = 'you@example.com')
  with check (bucket_id = 'gift' and auth.jwt()->>'email' = 'you@example.com');

-- الباسورد الافتراضي
insert into public.settings (key, value) values ('password','2027') on conflict do nothing;
