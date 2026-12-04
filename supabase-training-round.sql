-- ════════════════════════════════════════════════════════════════════
-- เพิ่มคอลัมน์ round_info ในตาราง trainings   ← ล็อกป้าย "↻ สอนครั้งที่ N" / "🔁 ทบทวน" ไว้ตอนบันทึก
--
-- เดิมป้ายคำนวณสดจากประวัติทุกครั้ง พอแอดมินลบหรือแก้ผลประเมินของครั้งที่ตก
-- ป้าย "สอนครั้งที่ 2" ของครั้งถัดไปจะหายไปด้วย (ระบบนับว่าครั้งก่อนไม่ได้ตกแล้ว)
--   · หลังรัน: บันทึกการสอนใหม่ / แก้ไขที่เปลี่ยนวันที่ Module หัวข้อย่อย หรือผู้เรียน จะล็อกค่าไว้ในคอลัมน์นี้
--   · ยังไม่รัน: ระบบไม่ส่งช่องนี้ (บันทึกไม่พัง) และคำนวณสดเหมือนเดิม
--   · ส่วนท้ายไฟล์ล็อกค่าของบันทึกเดิมที่ขึ้นป้ายอยู่ ณ วันที่ 4 ธ.ค. 2569 (59 รายการ) ไม่ทับค่าที่ล็อกไว้แล้ว
--
-- วิธีรัน: Supabase โปรเจกต์ Training Record → SQL Editor → วางทั้งไฟล์ → Run (รันซ้ำได้ ไม่ทำข้อมูลเดิมหาย)
-- ════════════════════════════════════════════════════════════════════

alter table public.trainings add column if not exists round_info jsonb;

comment on column public.trainings.round_info is 'ครั้งที่สอน/ทบทวน ที่ล็อกไว้ตอนบันทึก {round, review, at}';

update public.trainings t
   set round_info = jsonb_build_object('round', v.round, 'review', v.review, 'at', now())
  from (values
  ('Tmsosb65e001017', 1, true),
  ('Tmuwtkz0t00h0nh', 1, true),
  ('Tmsosnrzr0040d6', 1, true),
  ('Tmsostr850010mh', 1, true),
  ('Tmswwq2og0010np', 1, true),
  ('Tmt16gmi400207o', 2, false),
  ('Tmt16j5pw0030za', 1, true),
  ('Tmt1bwrdp00107o', 1, true),
  ('Tmt8hclap00103t', 1, true),
  ('Tmt8hnfza0050vp', 1, true),
  ('Tmt8hlpv40040ov', 1, true),
  ('Tmt8hpg3x0010ya', 1, true),
  ('Tmt8i0d6a004016', 1, true),
  ('Tmt8i1b8w0020d5', 1, true),
  ('Tmt8i4ljc00105l', 1, true),
  ('Tmt8ia3cz0010a7', 1, true),
  ('Tmtco6bo00020on', 1, true),
  ('Tmtsdndj40010lt', 1, true),
  ('Tmtjwl4va0020t1', 1, true),
  ('Tmtjxdu5q0010uf', 1, true),
  ('Tmtjxf1sp0020pr', 1, true),
  ('Tmtjxq2mt0010y2', 1, true),
  ('Tmu6o4b1v0020fx', 1, true),
  ('Tmuc9qrmh0020r0', 1, true),
  ('Tmus9ahv4002074', 1, true),
  ('Tmuf7pz1f00103x', 1, true),
  ('Tmuxxqwkz0010zb', 1, true),
  ('Tmv24brrk0010d9', 2, false),
  ('Tmv7sokz80010r1', 1, true),
  ('Tmv7x7yl40020el', 2, false),
  ('Tmv7xm4nt00308a', 2, false),
  ('Tmv7nyckv00104m', 2, false),
  ('Tmv9b8njq001047', 1, true),
  ('Tmv976h5d0010jo', 2, false),
  ('Tmvamue2r0010e6', 2, false),
  ('Tmvgqhfmd0030xb', 1, true),
  ('Tmvgqizy20050ex', 1, true),
  ('Tmvgqkm0x0060nf', 1, true),
  ('Tmvgqm6zf0080i2', 1, true),
  ('Tmvgqozmd00a0mo', 1, true),
  ('Tmvtdbgjm0040e4', 2, false),
  ('Tmvtdwtk80050ag', 1, true),
  ('Tmw5yengc002045', 1, true),
  ('Tmw6a9kb900609r', 2, false),
  ('Tmwhlgprk00100m', 2, false),
  ('Tmwf4trdv0010cx', 1, true),
  ('Tmwhvrdei0010nr', 2, false),
  ('Tmwg9abhd0010r9', 1, true),
  ('Tmwn7gi1w0030rp', 1, true),
  ('Tmu3w8yba0010qs', 1, true),
  ('Tmwn5k60x0030xr', 2, false),
  ('Tmwrju1fa0060sh', 2, false),
  ('Tmwrjtxo400503q', 2, false),
  ('Tmx1npro40010j0', 2, false),
  ('Tmwrjtp5d0040vu', 2, false),
  ('Tmx39rtc700106r', 2, false),
  ('Tmx39z9wb0040aa', 2, false),
  ('Tmx3eq5aa0040i9', 1, true),
  ('Tmx3enzsa0020i5', 2, false)
  ) as v(id, round, review)
 where t.id = v.id and t.round_info is null;

-- ให้ PostgREST เห็นคอลัมน์ใหม่ทันที
notify pgrst, 'reload schema';
