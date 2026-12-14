-- ════════════════════════════════════════════════════════════════════
-- ตัวนับการเปลี่ยนแปลงรายตาราง (ลด Egress)
-- โปรเจกต์: Training Record (Supabase)
-- วิธีใช้: Supabase > SQL Editor > วางทั้งไฟล์ > Run (รันซ้ำได้ ไม่พัง)
--
-- ทำไม: เดิมทุกรอบซิงค์และทุกครั้งที่เปิดหน้า แอปโหลดทุกตารางใหม่หมด (~2-3 MB)
--   ทั้งที่ส่วนใหญ่ไม่ได้เปลี่ยน = ตัวกิน Egress หลัก
-- วิธี: ทุกครั้งที่ตารางถูกเพิ่ม/แก้/ลบ ตัวนับของตารางนั้นขยับ +1 (ทริกเกอร์ระดับคำสั่ง
--   เขียนทีละพันแถวก็ขยับครั้งเดียว) แอปอ่านแค่ตัวนับ (ไม่ถึง 1 KB)
--   แล้วโหลดใหม่เฉพาะตารางที่ตัวนับเปลี่ยน ที่เหลือใช้สำเนาในเครื่อง
-- ยังไม่รันไฟล์นี้ = แอปโหลดทั้งก้อนแบบเดิม (ไม่พัง)
-- ════════════════════════════════════════════════════════════════════

create table if not exists public.sync_versions (
  tbl  text primary key,
  v    bigint not null default 0,
  at   timestamptz not null default now()
);

alter table public.sync_versions enable row level security;
drop policy if exists sync_versions_read on public.sync_versions;
create policy sync_versions_read on public.sync_versions for select to authenticated using (true);
revoke all on public.sync_versions from anon;
revoke insert, update, delete on public.sync_versions from authenticated;
grant select on public.sync_versions to authenticated;

-- ขยับตัวนับ · security definer เพราะผู้ใช้เขียนตาราง sync_versions ตรง ๆ ไม่ได้
create or replace function public._bump_sync_version()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.sync_versions (tbl, v, at) values (TG_TABLE_NAME, 1, now())
  on conflict (tbl) do update set v = public.sync_versions.v + 1, at = now();
  return null;
end $$;
revoke all on function public._bump_sync_version() from public, anon, authenticated;

-- ผูกทริกเกอร์ + ใส่แถวตั้งต้น (แอปเชื่อสำเนาในเครื่องเฉพาะตารางที่มีแถวในนี้)
do $$
declare t text;
begin
  foreach t in array array[
    'employees', 'trainings', 'quiz_results', 'custom_quiz', 'course_history', 'quiz_meta',
    'branch_overrides', 'course_catalog', 'cases', 'chat_logs', 'coaching_plans',
    'transfer_requests', 'branch_updates', 'meeting_rosters', 'meeting_coverage', 'meeting_register'
  ] loop
    if to_regclass('public.' || t) is not null then
      execute format('drop trigger if exists zz_sync_version on public.%I', t);
      execute format('create trigger zz_sync_version after insert or update or delete or truncate on public.%I
                      for each statement execute function public._bump_sync_version()', t);
      insert into public.sync_versions (tbl, v) values (t, 0) on conflict (tbl) do nothing;
    end if;
  end loop;
end $$;

notify pgrst, 'reload schema';

-- ตรวจ: select * from public.sync_versions order by tbl;
