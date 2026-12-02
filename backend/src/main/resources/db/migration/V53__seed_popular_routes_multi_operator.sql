-- =============================================================
-- V53: Popular routes seed — 4 new operators, 23 buses,
--      7 routes (3 existing OD pairs + 4 new), daily schedules
--      from Dec 2026, fares, boarding/dropping points, policies.
--
-- After this migration the three busiest pairs each have 7 buses:
--   Hyderabad → Bangalore  : 2 (TGT) + 5 (NT)  = 7
--   Mumbai → Pune           : 1 (TGT) + 3 (PT) + 3 (MT) = 7
--   Delhi → Jaipur          : 2 (TGT) + 5 (RR)  = 7
-- New routes added: Mumbai → Goa, Bangalore → Chennai, Delhi → Agra
-- =============================================================

-- ── 1. OPERATOR USERS ────────────────────────────────────────
INSERT INTO users (id, first_name, last_name, email, password,
                   is_email_verified, created_at, updated_at)
VALUES
  ('a0000011-deed-0000-0000-000000000002', 'Patel', 'Travels',
   'patel.travels@tripgo.com', crypt('TripGo@2026', gen_salt('bf', 10)),
   true, now(), now()),
  ('a0000012-deed-0000-0000-000000000002', 'National', 'Travels',
   'national.travels@tripgo.com', crypt('TripGo@2026', gen_salt('bf', 10)),
   true, now(), now()),
  ('a0000013-deed-0000-0000-000000000002', 'Rajasthan', 'Roadways',
   'rajasthan.roadways@tripgo.com', crypt('TripGo@2026', gen_salt('bf', 10)),
   true, now(), now()),
  ('a0000014-deed-0000-0000-000000000002', 'Maharashtra', 'Travels',
   'maharashtra.travels@tripgo.com', crypt('TripGo@2026', gen_salt('bf', 10)),
   true, now(), now())
ON CONFLICT (email) DO NOTHING;

INSERT INTO user_roles (user_id, role_id)
SELECT u.id, r.id FROM users u JOIN roles r ON r.name = 'ROLE_OPERATOR'
WHERE u.id IN (
  'a0000011-deed-0000-0000-000000000002',
  'a0000012-deed-0000-0000-000000000002',
  'a0000013-deed-0000-0000-000000000002',
  'a0000014-deed-0000-0000-000000000002'
)
ON CONFLICT DO NOTHING;

-- ── 2. OPERATORS ─────────────────────────────────────────────
INSERT INTO operators (id, name, short_name, contact_email,
                       contact_phone, address, status, created_at, updated_at)
VALUES
  ('a0000021-deed-0000-0000-000000000002',
   'Patel Tours & Travels', 'PTT',
   'patel.travels@tripgo.com', '+91-9900000011',
   'Dadar West, Mumbai, Maharashtra 400028',
   'APPROVED', now(), now()),

  ('a0000022-deed-0000-0000-000000000002',
   'National Travels', 'NT',
   'national.travels@tripgo.com', '+91-9900000012',
   'Majestic, Bengaluru, Karnataka 560009',
   'APPROVED', now(), now()),

  ('a0000023-deed-0000-0000-000000000002',
   'Rajasthan Roadways Express', 'RRE',
   'rajasthan.roadways@tripgo.com', '+91-9900000013',
   'Sindhi Camp, Jaipur, Rajasthan 302001',
   'APPROVED', now(), now()),

  ('a0000024-deed-0000-0000-000000000002',
   'Maharashtra Travels', 'MT',
   'maharashtra.travels@tripgo.com', '+91-9900000014',
   'Pune Station Road, Pune, Maharashtra 411001',
   'APPROVED', now(), now())
ON CONFLICT (id) DO NOTHING;

UPDATE users SET operator_id = 'a0000021-deed-0000-0000-000000000002'
WHERE id = 'a0000011-deed-0000-0000-000000000002' AND operator_id IS NULL;
UPDATE users SET operator_id = 'a0000022-deed-0000-0000-000000000002'
WHERE id = 'a0000012-deed-0000-0000-000000000002' AND operator_id IS NULL;
UPDATE users SET operator_id = 'a0000023-deed-0000-0000-000000000002'
WHERE id = 'a0000013-deed-0000-0000-000000000002' AND operator_id IS NULL;
UPDATE users SET operator_id = 'a0000024-deed-0000-0000-000000000002'
WHERE id = 'a0000014-deed-0000-0000-000000000002' AND operator_id IS NULL;

-- ── 3. BUSES ─────────────────────────────────────────────────
-- Patel Travels: 3 Volvo AC seaters (MUM→PNE) + 2 Volvo Sleepers (MUM→GOA)
INSERT INTO buses (id, operator_id, bus_name, bus_code, vehicle_number,
                   model, bus_type, total_seats, active, created_at, updated_at)
VALUES
  ('b0000011-deed-0000-0000-000000000002', 'a0000021-deed-0000-0000-000000000002',
   'PTT Volvo AC Seater 1', 'PTT-VA-001', 'MH01DX1001',
   'Volvo 9400', 'VOLVO_AC', 42, true, now(), now()),
  ('b0000012-deed-0000-0000-000000000002', 'a0000021-deed-0000-0000-000000000002',
   'PTT Volvo AC Seater 2', 'PTT-VA-002', 'MH01DX1002',
   'Volvo 9400', 'VOLVO_AC', 42, true, now(), now()),
  ('b0000013-deed-0000-0000-000000000002', 'a0000021-deed-0000-0000-000000000002',
   'PTT Volvo AC Seater 3', 'PTT-VA-003', 'MH01DX1003',
   'Volvo 9400', 'VOLVO_AC', 42, true, now(), now()),
  ('b0000014-deed-0000-0000-000000000002', 'a0000021-deed-0000-0000-000000000002',
   'PTT Volvo Sleeper 1', 'PTT-VS-004', 'MH01DX1004',
   'Volvo 9600', 'VOLVO_SLEEPER', 40, true, now(), now()),
  ('b0000015-deed-0000-0000-000000000002', 'a0000021-deed-0000-0000-000000000002',
   'PTT Volvo Sleeper 2', 'PTT-VS-005', 'MH01DX1005',
   'Volvo 9600', 'VOLVO_SLEEPER', 40, true, now(), now()),

-- National Travels: 5 Volvo Sleepers (HYD→BLR) + 3 Semi-sleepers (BLR→CHN)
  ('b0000021-deed-0000-0000-000000000002', 'a0000022-deed-0000-0000-000000000002',
   'NT Volvo Sleeper 1', 'NT-VS-001', 'KA09FX2001',
   'Volvo 9400', 'VOLVO_SLEEPER', 40, true, now(), now()),
  ('b0000022-deed-0000-0000-000000000002', 'a0000022-deed-0000-0000-000000000002',
   'NT Volvo Sleeper 2', 'NT-VS-002', 'KA09FX2002',
   'Volvo 9400', 'VOLVO_SLEEPER', 40, true, now(), now()),
  ('b0000023-deed-0000-0000-000000000002', 'a0000022-deed-0000-0000-000000000002',
   'NT Volvo Sleeper 3', 'NT-VS-003', 'KA09FX2003',
   'Volvo 9400', 'VOLVO_SLEEPER', 40, true, now(), now()),
  ('b0000024-deed-0000-0000-000000000002', 'a0000022-deed-0000-0000-000000000002',
   'NT Volvo Sleeper 4', 'NT-VS-004', 'KA09FX2004',
   'Volvo 9400', 'VOLVO_SLEEPER', 40, true, now(), now()),
  ('b0000025-deed-0000-0000-000000000002', 'a0000022-deed-0000-0000-000000000002',
   'NT Volvo Sleeper 5', 'NT-VS-005', 'KA09FX2005',
   'Volvo 9400', 'VOLVO_SLEEPER', 40, true, now(), now()),
  ('b0000026-deed-0000-0000-000000000002', 'a0000022-deed-0000-0000-000000000002',
   'NT Semi-Sleeper 1', 'NT-SS-006', 'KA09FX2006',
   'Scania Metrolink', 'SEMI_SLEEPER_AC', 36, true, now(), now()),
  ('b0000027-deed-0000-0000-000000000002', 'a0000022-deed-0000-0000-000000000002',
   'NT Semi-Sleeper 2', 'NT-SS-007', 'KA09FX2007',
   'Scania Metrolink', 'SEMI_SLEEPER_AC', 36, true, now(), now()),
  ('b0000028-deed-0000-0000-000000000002', 'a0000022-deed-0000-0000-000000000002',
   'NT Semi-Sleeper 3', 'NT-SS-008', 'KA09FX2008',
   'Scania Metrolink', 'SEMI_SLEEPER_AC', 36, true, now(), now()),

-- Rajasthan Roadways: 5 Volvo AC seaters (DEL→JAI) + 2 Semi-sleepers (DEL→AGR)
  ('b0000031-deed-0000-0000-000000000002', 'a0000023-deed-0000-0000-000000000002',
   'RRE Volvo AC 1', 'RRE-VA-001', 'DL01GX3001',
   'Volvo 9600', 'VOLVO_AC', 42, true, now(), now()),
  ('b0000032-deed-0000-0000-000000000002', 'a0000023-deed-0000-0000-000000000002',
   'RRE Volvo AC 2', 'RRE-VA-002', 'DL01GX3002',
   'Volvo 9600', 'VOLVO_AC', 42, true, now(), now()),
  ('b0000033-deed-0000-0000-000000000002', 'a0000023-deed-0000-0000-000000000002',
   'RRE Volvo AC 3', 'RRE-VA-003', 'DL01GX3003',
   'Volvo 9600', 'VOLVO_AC', 42, true, now(), now()),
  ('b0000034-deed-0000-0000-000000000002', 'a0000023-deed-0000-0000-000000000002',
   'RRE Volvo AC 4', 'RRE-VA-004', 'DL01GX3004',
   'Volvo 9600', 'VOLVO_AC', 42, true, now(), now()),
  ('b0000035-deed-0000-0000-000000000002', 'a0000023-deed-0000-0000-000000000002',
   'RRE Volvo AC 5', 'RRE-VA-005', 'DL01GX3005',
   'Volvo 9600', 'VOLVO_AC', 42, true, now(), now()),
  ('b0000036-deed-0000-0000-000000000002', 'a0000023-deed-0000-0000-000000000002',
   'RRE Semi-Sleeper 1', 'RRE-SS-006', 'DL01GX3006',
   'Scania Metrolink', 'SEMI_SLEEPER_AC', 36, true, now(), now()),
  ('b0000037-deed-0000-0000-000000000002', 'a0000023-deed-0000-0000-000000000002',
   'RRE Semi-Sleeper 2', 'RRE-SS-007', 'DL01GX3007',
   'Scania Metrolink', 'SEMI_SLEEPER_AC', 36, true, now(), now()),

-- Maharashtra Travels: 3 Volvo Sleepers (MUM→PNE)
  ('b0000041-deed-0000-0000-000000000002', 'a0000024-deed-0000-0000-000000000002',
   'MT Volvo Sleeper 1', 'MT-VS-001', 'MH12HX4001',
   'Volvo 9400', 'VOLVO_SLEEPER', 40, true, now(), now()),
  ('b0000042-deed-0000-0000-000000000002', 'a0000024-deed-0000-0000-000000000002',
   'MT Volvo Sleeper 2', 'MT-VS-002', 'MH12HX4002',
   'Volvo 9400', 'VOLVO_SLEEPER', 40, true, now(), now()),
  ('b0000043-deed-0000-0000-000000000002', 'a0000024-deed-0000-0000-000000000002',
   'MT Volvo Sleeper 3', 'MT-VS-003', 'MH12HX4003',
   'Volvo 9400', 'VOLVO_SLEEPER', 40, true, now(), now())
ON CONFLICT (bus_code) DO NOTHING;

-- ── 4. SEATS ─────────────────────────────────────────────────
-- VOLVO_AC (42 seats): A1–C14 SEATER, 3 cols × 14 rows
-- Applies to: PTT-VA-001/002/003 and all RRE-VA-* buses
INSERT INTO seats (bus_id, seat_number, row_no, seat_type, is_window, is_aisle)
SELECT
    buses.bus_id,
    CASE (n-1) % 3 WHEN 0 THEN 'A' WHEN 1 THEN 'B' ELSE 'C' END || CEIL(n::float/3)::int,
    CEIL(n::float/3)::int::text,
    'SEATER',
    ((n-1) % 3 IN (0, 2)),
    ((n-1) % 3 = 1)
FROM generate_series(1, 42) n
CROSS JOIN (VALUES
    ('b0000011-deed-0000-0000-000000000002'::uuid),
    ('b0000012-deed-0000-0000-000000000002'::uuid),
    ('b0000013-deed-0000-0000-000000000002'::uuid),
    ('b0000031-deed-0000-0000-000000000002'::uuid),
    ('b0000032-deed-0000-0000-000000000002'::uuid),
    ('b0000033-deed-0000-0000-000000000002'::uuid),
    ('b0000034-deed-0000-0000-000000000002'::uuid),
    ('b0000035-deed-0000-0000-000000000002'::uuid)
) AS buses(bus_id)
ON CONFLICT (bus_id, seat_number) DO NOTHING;

-- VOLVO_SLEEPER (40 seats): L1-L20 LOWER + U1-U20 UPPER
-- Applies to: PTT-VS-004/005, NT-VS-001..005, MT-VS-001/002/003
INSERT INTO seats (bus_id, seat_number, row_no, seat_type, is_window, is_aisle)
SELECT
    buses.bus_id,
    'L' || n,
    CEIL(n::float/2)::int::text,
    'LOWER',
    (n % 2 = 1),
    (n % 2 = 0)
FROM generate_series(1, 20) n
CROSS JOIN (VALUES
    ('b0000014-deed-0000-0000-000000000002'::uuid),
    ('b0000015-deed-0000-0000-000000000002'::uuid),
    ('b0000021-deed-0000-0000-000000000002'::uuid),
    ('b0000022-deed-0000-0000-000000000002'::uuid),
    ('b0000023-deed-0000-0000-000000000002'::uuid),
    ('b0000024-deed-0000-0000-000000000002'::uuid),
    ('b0000025-deed-0000-0000-000000000002'::uuid),
    ('b0000041-deed-0000-0000-000000000002'::uuid),
    ('b0000042-deed-0000-0000-000000000002'::uuid),
    ('b0000043-deed-0000-0000-000000000002'::uuid)
) AS buses(bus_id)
ON CONFLICT (bus_id, seat_number) DO NOTHING;

INSERT INTO seats (bus_id, seat_number, row_no, seat_type, is_window, is_aisle)
SELECT
    buses.bus_id,
    'U' || n,
    CEIL(n::float/2)::int::text,
    'UPPER',
    (n % 2 = 1),
    (n % 2 = 0)
FROM generate_series(1, 20) n
CROSS JOIN (VALUES
    ('b0000014-deed-0000-0000-000000000002'::uuid),
    ('b0000015-deed-0000-0000-000000000002'::uuid),
    ('b0000021-deed-0000-0000-000000000002'::uuid),
    ('b0000022-deed-0000-0000-000000000002'::uuid),
    ('b0000023-deed-0000-0000-000000000002'::uuid),
    ('b0000024-deed-0000-0000-000000000002'::uuid),
    ('b0000025-deed-0000-0000-000000000002'::uuid),
    ('b0000041-deed-0000-0000-000000000002'::uuid),
    ('b0000042-deed-0000-0000-000000000002'::uuid),
    ('b0000043-deed-0000-0000-000000000002'::uuid)
) AS buses(bus_id)
ON CONFLICT (bus_id, seat_number) DO NOTHING;

-- SEMI_SLEEPER_AC (36 seats): front 18 SEATER (3-col) + rear U1-U18 UPPER
-- Applies to: NT-SS-006/007/008 and RRE-SS-006/007
INSERT INTO seats (bus_id, seat_number, row_no, seat_type, is_window, is_aisle)
SELECT
    buses.bus_id,
    CASE (n-1) % 3 WHEN 0 THEN 'A' WHEN 1 THEN 'B' ELSE 'C' END || CEIL(n::float/3)::int,
    CEIL(n::float/3)::int::text,
    'SEATER',
    ((n-1) % 3 IN (0, 2)),
    ((n-1) % 3 = 1)
FROM generate_series(1, 18) n
CROSS JOIN (VALUES
    ('b0000026-deed-0000-0000-000000000002'::uuid),
    ('b0000027-deed-0000-0000-000000000002'::uuid),
    ('b0000028-deed-0000-0000-000000000002'::uuid),
    ('b0000036-deed-0000-0000-000000000002'::uuid),
    ('b0000037-deed-0000-0000-000000000002'::uuid)
) AS buses(bus_id)
ON CONFLICT (bus_id, seat_number) DO NOTHING;

INSERT INTO seats (bus_id, seat_number, row_no, seat_type, is_window, is_aisle)
SELECT
    buses.bus_id,
    'U' || n,
    CEIL(n::float/2)::int::text,
    'UPPER',
    (n % 2 = 1),
    (n % 2 = 0)
FROM generate_series(1, 18) n
CROSS JOIN (VALUES
    ('b0000026-deed-0000-0000-000000000002'::uuid),
    ('b0000027-deed-0000-0000-000000000002'::uuid),
    ('b0000028-deed-0000-0000-000000000002'::uuid),
    ('b0000036-deed-0000-0000-000000000002'::uuid),
    ('b0000037-deed-0000-0000-000000000002'::uuid)
) AS buses(bus_id)
ON CONFLICT (bus_id, seat_number) DO NOTHING;

-- ── 5. ROUTES ────────────────────────────────────────────────
INSERT INTO routes (id, operator_id, name, origin, destination,
                    distance_km, created_at)
VALUES
  -- Patel Travels
  ('c0000011-deed-0000-0000-000000000002', 'a0000021-deed-0000-0000-000000000002',
   'Mumbai - Pune Expressway', 'Mumbai', 'Pune', 155.00, now()),
  ('c0000012-deed-0000-0000-000000000002', 'a0000021-deed-0000-0000-000000000002',
   'Mumbai - Goa Highway Express', 'Mumbai', 'Goa', 605.00, now()),

  -- National Travels
  ('c0000021-deed-0000-0000-000000000002', 'a0000022-deed-0000-0000-000000000002',
   'Hyderabad - Bangalore Overnight', 'Hyderabad', 'Bangalore', 570.00, now()),
  ('c0000022-deed-0000-0000-000000000002', 'a0000022-deed-0000-0000-000000000002',
   'Bangalore - Chennai Express', 'Bangalore', 'Chennai', 350.00, now()),

  -- Rajasthan Roadways
  ('c0000031-deed-0000-0000-000000000002', 'a0000023-deed-0000-0000-000000000002',
   'Delhi - Jaipur Superfast', 'Delhi', 'Jaipur', 282.00, now()),
  ('c0000032-deed-0000-0000-000000000002', 'a0000023-deed-0000-0000-000000000002',
   'Delhi - Agra Express', 'Delhi', 'Agra', 200.00, now()),

  -- Maharashtra Travels
  ('c0000041-deed-0000-0000-000000000002', 'a0000024-deed-0000-0000-000000000002',
   'Mumbai - Pune Sleeper', 'Mumbai', 'Pune', 155.00, now())
ON CONFLICT (id) DO NOTHING;

-- ── 6. ROUTE SEGMENTS ────────────────────────────────────────
INSERT INTO route_segments (id, route_id, seq, from_stop, to_stop,
                             distance_km, duration_minutes)
VALUES
  -- PTT: Mumbai → Pune (same stops as TGT, different IDs)
  ('d0000011-deed-0000-0000-000000000002', 'c0000011-deed-0000-0000-000000000002',
   1, 'Mumbai', 'Lonavala',  75.00, 90),
  ('d0000012-deed-0000-0000-000000000002', 'c0000011-deed-0000-0000-000000000002',
   2, 'Lonavala', 'Pune',    80.00, 90),

  -- PTT: Mumbai → Goa via Pune and Kolhapur
  ('d0000013-deed-0000-0000-000000000002', 'c0000012-deed-0000-0000-000000000002',
   1, 'Mumbai',   'Pune',      155.00, 180),
  ('d0000014-deed-0000-0000-000000000002', 'c0000012-deed-0000-0000-000000000002',
   2, 'Pune',     'Kolhapur',  230.00, 240),
  ('d0000015-deed-0000-0000-000000000002', 'c0000012-deed-0000-0000-000000000002',
   3, 'Kolhapur', 'Goa',       220.00, 240),

  -- NT: Hyderabad → Bangalore (same stops as TGT)
  ('d0000021-deed-0000-0000-000000000002', 'c0000021-deed-0000-0000-000000000002',
   1, 'Hyderabad', 'Kurnool',   215.00, 210),
  ('d0000022-deed-0000-0000-000000000002', 'c0000021-deed-0000-0000-000000000002',
   2, 'Kurnool',   'Anantapur', 130.00, 120),
  ('d0000023-deed-0000-0000-000000000002', 'c0000021-deed-0000-0000-000000000002',
   3, 'Anantapur', 'Bangalore', 225.00, 210),

  -- NT: Bangalore → Chennai via Vellore
  ('d0000024-deed-0000-0000-000000000002', 'c0000022-deed-0000-0000-000000000002',
   1, 'Bangalore', 'Vellore', 220.00, 210),
  ('d0000025-deed-0000-0000-000000000002', 'c0000022-deed-0000-0000-000000000002',
   2, 'Vellore',   'Chennai', 145.00, 180),

  -- RRE: Delhi → Jaipur (same stops as TGT)
  ('d0000031-deed-0000-0000-000000000002', 'c0000031-deed-0000-0000-000000000002',
   1, 'Delhi',    'Gurugram',  32.00,  50),
  ('d0000032-deed-0000-0000-000000000002', 'c0000031-deed-0000-0000-000000000002',
   2, 'Gurugram', 'Alwar',     93.00,  90),
  ('d0000033-deed-0000-0000-000000000002', 'c0000031-deed-0000-0000-000000000002',
   3, 'Alwar',    'Jaipur',   157.00, 150),

  -- RRE: Delhi → Agra via Faridabad
  ('d0000034-deed-0000-0000-000000000002', 'c0000032-deed-0000-0000-000000000002',
   1, 'Delhi',     'Faridabad',  25.00,  45),
  ('d0000035-deed-0000-0000-000000000002', 'c0000032-deed-0000-0000-000000000002',
   2, 'Faridabad', 'Agra',      175.00, 165),

  -- MT: Mumbai → Pune (same stops, different operator)
  ('d0000041-deed-0000-0000-000000000002', 'c0000041-deed-0000-0000-000000000002',
   1, 'Mumbai', 'Lonavala',  75.00, 90),
  ('d0000042-deed-0000-0000-000000000002', 'c0000041-deed-0000-0000-000000000002',
   2, 'Lonavala', 'Pune',    80.00, 90)
ON CONFLICT (id) DO NOTHING;

-- ── 7. SCHEDULES (1 DAILY row per bus, start 2026-12-02) ─────
-- PTT: Mumbai → Pune — 06:00, 10:00, 16:00 IST (buses 11,12,13)
INSERT INTO route_schedules (id, route_id, bus_id,
                              departure_time, arrival_time,
                              frequency, active, trip_status,
                              created_at, updated_at)
VALUES
  ('e0000011-deed-0000-0000-000000000002',
   'c0000011-deed-0000-0000-000000000002', 'b0000011-deed-0000-0000-000000000002',
   '2026-12-02 06:00:00+05:30', '2026-12-02 09:00:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000012-deed-0000-0000-000000000002',
   'c0000011-deed-0000-0000-000000000002', 'b0000012-deed-0000-0000-000000000002',
   '2026-12-02 10:00:00+05:30', '2026-12-02 13:00:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000013-deed-0000-0000-000000000002',
   'c0000011-deed-0000-0000-000000000002', 'b0000013-deed-0000-0000-000000000002',
   '2026-12-02 16:00:00+05:30', '2026-12-02 19:00:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

-- PTT: Mumbai → Goa — 20:00 and 23:00 IST (11h journey, buses 14, 15)
  ('e0000014-deed-0000-0000-000000000002',
   'c0000012-deed-0000-0000-000000000002', 'b0000014-deed-0000-0000-000000000002',
   '2026-12-02 20:00:00+05:30', '2026-12-03 07:00:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000015-deed-0000-0000-000000000002',
   'c0000012-deed-0000-0000-000000000002', 'b0000015-deed-0000-0000-000000000002',
   '2026-12-02 23:00:00+05:30', '2026-12-03 10:00:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

-- NT: Hyderabad → Bangalore — 19:00–23:00 IST (9.5h, buses 21-25)
  ('e0000021-deed-0000-0000-000000000002',
   'c0000021-deed-0000-0000-000000000002', 'b0000021-deed-0000-0000-000000000002',
   '2026-12-02 19:00:00+05:30', '2026-12-03 04:30:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000022-deed-0000-0000-000000000002',
   'c0000021-deed-0000-0000-000000000002', 'b0000022-deed-0000-0000-000000000002',
   '2026-12-02 20:00:00+05:30', '2026-12-03 05:30:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000023-deed-0000-0000-000000000002',
   'c0000021-deed-0000-0000-000000000002', 'b0000023-deed-0000-0000-000000000002',
   '2026-12-02 21:00:00+05:30', '2026-12-03 06:30:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000024-deed-0000-0000-000000000002',
   'c0000021-deed-0000-0000-000000000002', 'b0000024-deed-0000-0000-000000000002',
   '2026-12-02 22:00:00+05:30', '2026-12-03 07:30:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000025-deed-0000-0000-000000000002',
   'c0000021-deed-0000-0000-000000000002', 'b0000025-deed-0000-0000-000000000002',
   '2026-12-02 23:00:00+05:30', '2026-12-03 08:30:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

-- NT: Bangalore → Chennai — 20:00, 21:30, 23:00 IST (6.5h, buses 26-28)
  ('e0000026-deed-0000-0000-000000000002',
   'c0000022-deed-0000-0000-000000000002', 'b0000026-deed-0000-0000-000000000002',
   '2026-12-02 20:00:00+05:30', '2026-12-03 02:30:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000027-deed-0000-0000-000000000002',
   'c0000022-deed-0000-0000-000000000002', 'b0000027-deed-0000-0000-000000000002',
   '2026-12-02 21:30:00+05:30', '2026-12-03 04:00:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000028-deed-0000-0000-000000000002',
   'c0000022-deed-0000-0000-000000000002', 'b0000028-deed-0000-0000-000000000002',
   '2026-12-02 23:00:00+05:30', '2026-12-03 05:30:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

-- RRE: Delhi → Jaipur — 06:00, 09:00, 13:00, 17:00, 21:00 IST (5h, buses 31-35)
  ('e0000031-deed-0000-0000-000000000002',
   'c0000031-deed-0000-0000-000000000002', 'b0000031-deed-0000-0000-000000000002',
   '2026-12-02 06:00:00+05:30', '2026-12-02 11:00:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000032-deed-0000-0000-000000000002',
   'c0000031-deed-0000-0000-000000000002', 'b0000032-deed-0000-0000-000000000002',
   '2026-12-02 09:00:00+05:30', '2026-12-02 14:00:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000033-deed-0000-0000-000000000002',
   'c0000031-deed-0000-0000-000000000002', 'b0000033-deed-0000-0000-000000000002',
   '2026-12-02 13:00:00+05:30', '2026-12-02 18:00:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000034-deed-0000-0000-000000000002',
   'c0000031-deed-0000-0000-000000000002', 'b0000034-deed-0000-0000-000000000002',
   '2026-12-02 17:00:00+05:30', '2026-12-02 22:00:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000035-deed-0000-0000-000000000002',
   'c0000031-deed-0000-0000-000000000002', 'b0000035-deed-0000-0000-000000000002',
   '2026-12-02 21:00:00+05:30', '2026-12-03 02:00:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

-- RRE: Delhi → Agra — 07:00 and 15:00 IST (3.5h, buses 36-37)
  ('e0000036-deed-0000-0000-000000000002',
   'c0000032-deed-0000-0000-000000000002', 'b0000036-deed-0000-0000-000000000002',
   '2026-12-02 07:00:00+05:30', '2026-12-02 10:30:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000037-deed-0000-0000-000000000002',
   'c0000032-deed-0000-0000-000000000002', 'b0000037-deed-0000-0000-000000000002',
   '2026-12-02 15:00:00+05:30', '2026-12-02 18:30:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

-- MT: Mumbai → Pune — 07:30, 13:00, 20:00 IST (3h, buses 41-43)
  ('e0000041-deed-0000-0000-000000000002',
   'c0000041-deed-0000-0000-000000000002', 'b0000041-deed-0000-0000-000000000002',
   '2026-12-02 07:30:00+05:30', '2026-12-02 10:30:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000042-deed-0000-0000-000000000002',
   'c0000041-deed-0000-0000-000000000002', 'b0000042-deed-0000-0000-000000000002',
   '2026-12-02 13:00:00+05:30', '2026-12-02 16:00:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now()),

  ('e0000043-deed-0000-0000-000000000002',
   'c0000041-deed-0000-0000-000000000002', 'b0000043-deed-0000-0000-000000000002',
   '2026-12-02 20:00:00+05:30', '2026-12-02 23:00:00+05:30',
   'DAILY', true, 'SCHEDULED', now(), now())

ON CONFLICT (id) DO NOTHING;

-- ── 8. FARES ─────────────────────────────────────────────────
INSERT INTO fares (id, route_id, route_segment_id, seat_type,
                   base_fare, gst_percent, bus_id)
VALUES
  -- PTT MUM→PNE (VOLVO_AC — SEATER only)
  ('f0000020-deed-0000-0000-000000000002', 'c0000011-deed-0000-0000-000000000002', 'd0000011-deed-0000-0000-000000000002', 'SEATER', 160.00, 5.00, NULL),
  ('f0000021-deed-0000-0000-000000000002', 'c0000011-deed-0000-0000-000000000002', 'd0000012-deed-0000-0000-000000000002', 'SEATER', 170.00, 5.00, NULL),

  -- PTT MUM→GOA (VOLVO_SLEEPER — LOWER + UPPER)
  ('f0000022-deed-0000-0000-000000000002', 'c0000012-deed-0000-0000-000000000002', 'd0000013-deed-0000-0000-000000000002', 'LOWER',  420.00, 5.00, NULL),
  ('f0000023-deed-0000-0000-000000000002', 'c0000012-deed-0000-0000-000000000002', 'd0000013-deed-0000-0000-000000000002', 'UPPER',  360.00, 5.00, NULL),
  ('f0000024-deed-0000-0000-000000000002', 'c0000012-deed-0000-0000-000000000002', 'd0000014-deed-0000-0000-000000000002', 'LOWER',  520.00, 5.00, NULL),
  ('f0000025-deed-0000-0000-000000000002', 'c0000012-deed-0000-0000-000000000002', 'd0000014-deed-0000-0000-000000000002', 'UPPER',  450.00, 5.00, NULL),
  ('f0000026-deed-0000-0000-000000000002', 'c0000012-deed-0000-0000-000000000002', 'd0000015-deed-0000-0000-000000000002', 'LOWER',  620.00, 5.00, NULL),
  ('f0000027-deed-0000-0000-000000000002', 'c0000012-deed-0000-0000-000000000002', 'd0000015-deed-0000-0000-000000000002', 'UPPER',  540.00, 5.00, NULL),

  -- NT HYD→BLR (VOLVO_SLEEPER — LOWER + UPPER)
  ('f0000028-deed-0000-0000-000000000002', 'c0000021-deed-0000-0000-000000000002', 'd0000021-deed-0000-0000-000000000002', 'LOWER',  330.00, 5.00, NULL),
  ('f0000029-deed-0000-0000-000000000002', 'c0000021-deed-0000-0000-000000000002', 'd0000021-deed-0000-0000-000000000002', 'UPPER',  290.00, 5.00, NULL),
  ('f0000030-deed-0000-0000-000000000002', 'c0000021-deed-0000-0000-000000000002', 'd0000022-deed-0000-0000-000000000002', 'LOWER',  220.00, 5.00, NULL),
  ('f0000031-deed-0000-0000-000000000002', 'c0000021-deed-0000-0000-000000000002', 'd0000022-deed-0000-0000-000000000002', 'UPPER',  185.00, 5.00, NULL),
  ('f0000032-deed-0000-0000-000000000002', 'c0000021-deed-0000-0000-000000000002', 'd0000023-deed-0000-0000-000000000002', 'LOWER',  380.00, 5.00, NULL),
  ('f0000033-deed-0000-0000-000000000002', 'c0000021-deed-0000-0000-000000000002', 'd0000023-deed-0000-0000-000000000002', 'UPPER',  330.00, 5.00, NULL),

  -- NT BLR→CHN (SEMI_SLEEPER_AC — SEATER + UPPER)
  ('f0000034-deed-0000-0000-000000000002', 'c0000022-deed-0000-0000-000000000002', 'd0000024-deed-0000-0000-000000000002', 'SEATER', 210.00, 5.00, NULL),
  ('f0000035-deed-0000-0000-000000000002', 'c0000022-deed-0000-0000-000000000002', 'd0000024-deed-0000-0000-000000000002', 'UPPER',  260.00, 5.00, NULL),
  ('f0000036-deed-0000-0000-000000000002', 'c0000022-deed-0000-0000-000000000002', 'd0000025-deed-0000-0000-000000000002', 'SEATER', 170.00, 5.00, NULL),
  ('f0000037-deed-0000-0000-000000000002', 'c0000022-deed-0000-0000-000000000002', 'd0000025-deed-0000-0000-000000000002', 'UPPER',  220.00, 5.00, NULL),

  -- RRE DEL→JAI (VOLVO_AC — SEATER only)
  ('f0000038-deed-0000-0000-000000000002', 'c0000031-deed-0000-0000-000000000002', 'd0000031-deed-0000-0000-000000000002', 'SEATER',  95.00, 5.00, NULL),
  ('f0000039-deed-0000-0000-000000000002', 'c0000031-deed-0000-0000-000000000002', 'd0000032-deed-0000-0000-000000000002', 'SEATER', 220.00, 5.00, NULL),
  ('f0000040-deed-0000-0000-000000000002', 'c0000031-deed-0000-0000-000000000002', 'd0000033-deed-0000-0000-000000000002', 'SEATER', 320.00, 5.00, NULL),

  -- RRE DEL→AGR (SEMI_SLEEPER_AC — SEATER + UPPER)
  ('f0000041-deed-0000-0000-000000000002', 'c0000032-deed-0000-0000-000000000002', 'd0000034-deed-0000-0000-000000000002', 'SEATER',  65.00, 5.00, NULL),
  ('f0000042-deed-0000-0000-000000000002', 'c0000032-deed-0000-0000-000000000002', 'd0000034-deed-0000-0000-000000000002', 'UPPER',   85.00, 5.00, NULL),
  ('f0000043-deed-0000-0000-000000000002', 'c0000032-deed-0000-0000-000000000002', 'd0000035-deed-0000-0000-000000000002', 'SEATER', 230.00, 5.00, NULL),
  ('f0000044-deed-0000-0000-000000000002', 'c0000032-deed-0000-0000-000000000002', 'd0000035-deed-0000-0000-000000000002', 'UPPER',  290.00, 5.00, NULL),

  -- MT MUM→PNE (VOLVO_SLEEPER — LOWER + UPPER)
  ('f0000045-deed-0000-0000-000000000002', 'c0000041-deed-0000-0000-000000000002', 'd0000041-deed-0000-0000-000000000002', 'LOWER',  230.00, 5.00, NULL),
  ('f0000046-deed-0000-0000-000000000002', 'c0000041-deed-0000-0000-000000000002', 'd0000041-deed-0000-0000-000000000002', 'UPPER',  200.00, 5.00, NULL),
  ('f0000047-deed-0000-0000-000000000002', 'c0000041-deed-0000-0000-000000000002', 'd0000042-deed-0000-0000-000000000002', 'LOWER',  240.00, 5.00, NULL),
  ('f0000048-deed-0000-0000-000000000002', 'c0000041-deed-0000-0000-000000000002', 'd0000042-deed-0000-0000-000000000002', 'UPPER',  210.00, 5.00, NULL)

ON CONFLICT ON CONSTRAINT uq_fare_segment_seattype_bus DO NOTHING;

-- ── 9. BOARDING & DROPPING POINTS ────────────────────────────
-- Uses time offsets from actual departure so all slots get correct times.
-- Helper: (TIMESTAMP '2000-01-01' + ist_time + offset)::time wraps midnight safely.

-- PTT: Mumbai → Pune (routes c0000011)
INSERT INTO boarding_dropping_points
       (schedule_id, name, type, address, arrival_time, landmark)
SELECT rs.id, bp.name, bp.type, bp.address,
       (TIMESTAMP '2000-01-01' + (rs.departure_time AT TIME ZONE 'Asia/Kolkata')::time
        + bp.offset_min * interval '1 minute')::time,
       bp.landmark
FROM route_schedules rs
CROSS JOIN (VALUES
  (0,   'Dadar Bus Depot',        'BOARDING', 'Dadar West, Mumbai 400028',          'Near Dadar Railway Station'),
  (20,  'Sion Circle',            'BOARDING', 'Sion, Mumbai 400022',                'Next to Sion Hospital'),
  (170, 'Wakad Phata',            'DROPPING', 'Wakad, Pimpri-Chinchwad, Pune',      'Pune IT Park area'),
  (180, 'Shivajinagar Bus Stand', 'DROPPING', 'Shivajinagar, Pune 411005',          'Near Pune University')
) AS bp(offset_min, name, type, address, landmark)
WHERE rs.route_id = 'c0000011-deed-0000-0000-000000000002'
  AND NOT EXISTS (
    SELECT 1 FROM boarding_dropping_points bdp
    WHERE bdp.schedule_id = rs.id AND bdp.name = bp.name
  );

-- PTT: Mumbai → Goa (route c0000012)
INSERT INTO boarding_dropping_points
       (schedule_id, name, type, address, arrival_time, landmark)
SELECT rs.id, bp.name, bp.type, bp.address,
       (TIMESTAMP '2000-01-01' + (rs.departure_time AT TIME ZONE 'Asia/Kolkata')::time
        + bp.offset_min * interval '1 minute')::time,
       bp.landmark
FROM route_schedules rs
CROSS JOIN (VALUES
  (0,   'Dadar Bus Depot',   'BOARDING', 'Dadar West, Mumbai 400028',             'Near Dadar Railway Station'),
  (30,  'Borivali Naka',     'BOARDING', 'Borivali East, Mumbai 400066',          'Near Western Express Highway'),
  (630, 'Panaji Bus Stand',  'DROPPING', 'Panaji, North Goa 403001',              'Near Mandovi River'),
  (660, 'Calangute Junction','DROPPING', 'Calangute, North Goa 403516',           'Beach road junction')
) AS bp(offset_min, name, type, address, landmark)
WHERE rs.route_id = 'c0000012-deed-0000-0000-000000000002'
  AND NOT EXISTS (
    SELECT 1 FROM boarding_dropping_points bdp
    WHERE bdp.schedule_id = rs.id AND bdp.name = bp.name
  );

-- NT: Hyderabad → Bangalore (route c0000021)
INSERT INTO boarding_dropping_points
       (schedule_id, name, type, address, arrival_time, landmark)
SELECT rs.id, bp.name, bp.type, bp.address,
       (TIMESTAMP '2000-01-01' + (rs.departure_time AT TIME ZONE 'Asia/Kolkata')::time
        + bp.offset_min * interval '1 minute')::time,
       bp.landmark
FROM route_schedules rs
CROSS JOIN (VALUES
  (0,   'Jubilee Bus Station',    'BOARDING', 'Musheerabad, Hyderabad 500020',         'Near Secunderabad Railway Station'),
  (30,  'Mehdipatnam X-Road',     'BOARDING', 'Mehdipatnam Junction, Hyderabad',       'Old City direction exit'),
  (550, 'KR Puram Flyover',       'DROPPING', 'KR Puram, Outer Ring Road, Bengaluru', 'East Bengaluru approach'),
  (570, 'Majestic Bus Terminal',  'DROPPING', 'Kempegowda Bus Station, Bengaluru',     'Central Bengaluru')
) AS bp(offset_min, name, type, address, landmark)
WHERE rs.route_id = 'c0000021-deed-0000-0000-000000000002'
  AND NOT EXISTS (
    SELECT 1 FROM boarding_dropping_points bdp
    WHERE bdp.schedule_id = rs.id AND bdp.name = bp.name
  );

-- NT: Bangalore → Chennai (route c0000022)
INSERT INTO boarding_dropping_points
       (schedule_id, name, type, address, arrival_time, landmark)
SELECT rs.id, bp.name, bp.type, bp.address,
       (TIMESTAMP '2000-01-01' + (rs.departure_time AT TIME ZONE 'Asia/Kolkata')::time
        + bp.offset_min * interval '1 minute')::time,
       bp.landmark
FROM route_schedules rs
CROSS JOIN (VALUES
  (0,   'Majestic Bus Terminal', 'BOARDING', 'Kempegowda Bus Station, Bengaluru',  'Central Bengaluru'),
  (30,  'Electronic City Toll',  'BOARDING', 'Electronic City Phase 1, Bengaluru', 'IT hub gate'),
  (360, 'Koyambedu Bus Stand',   'DROPPING', 'Koyambedu, Chennai 600107',          'Central Chennai terminus'),
  (390, 'Chennai CMBT',          'DROPPING', 'Chennai Mofussil Bus Terminus',      'Near Koyambedu metro')
) AS bp(offset_min, name, type, address, landmark)
WHERE rs.route_id = 'c0000022-deed-0000-0000-000000000002'
  AND NOT EXISTS (
    SELECT 1 FROM boarding_dropping_points bdp
    WHERE bdp.schedule_id = rs.id AND bdp.name = bp.name
  );

-- RRE: Delhi → Jaipur (route c0000031)
INSERT INTO boarding_dropping_points
       (schedule_id, name, type, address, arrival_time, landmark)
SELECT rs.id, bp.name, bp.type, bp.address,
       (TIMESTAMP '2000-01-01' + (rs.departure_time AT TIME ZONE 'Asia/Kolkata')::time
        + bp.offset_min * interval '1 minute')::time,
       bp.landmark
FROM route_schedules rs
CROSS JOIN (VALUES
  (0,   'Kashmere Gate ISBT',   'BOARDING', 'Kashmere Gate, Delhi 110006',    'Kashmere Gate Metro Station'),
  (30,  'Dhaula Kuan',          'BOARDING', 'Dhaula Kuan, New Delhi 110021',   'Near Army HQ'),
  (270, 'Sindhi Camp Bus Stand','DROPPING', 'Sindhi Camp, Jaipur 302001',     'Central Jaipur'),
  (300, 'Narayan Singh Circle', 'DROPPING', 'Narayan Singh Circle, Jaipur',   'Near Jaipur Railway Station')
) AS bp(offset_min, name, type, address, landmark)
WHERE rs.route_id = 'c0000031-deed-0000-0000-000000000002'
  AND NOT EXISTS (
    SELECT 1 FROM boarding_dropping_points bdp
    WHERE bdp.schedule_id = rs.id AND bdp.name = bp.name
  );

-- RRE: Delhi → Agra (route c0000032)
INSERT INTO boarding_dropping_points
       (schedule_id, name, type, address, arrival_time, landmark)
SELECT rs.id, bp.name, bp.type, bp.address,
       (TIMESTAMP '2000-01-01' + (rs.departure_time AT TIME ZONE 'Asia/Kolkata')::time
        + bp.offset_min * interval '1 minute')::time,
       bp.landmark
FROM route_schedules rs
CROSS JOIN (VALUES
  (0,   'Kashmere Gate ISBT', 'BOARDING', 'Kashmere Gate, Delhi 110006',    'Kashmere Gate Metro Station'),
  (45,  'Faridabad Toll',     'BOARDING', 'NH-19, Faridabad 121001',         'Near ESI Hospital'),
  (195, 'Agra Fort Area',     'DROPPING', 'Agra Fort Road, Agra 282003',    'Near Agra Fort gate'),
  (210, 'Idgah Bus Stand',    'DROPPING', 'Idgah Colony, Agra 282001',      'Central Agra')
) AS bp(offset_min, name, type, address, landmark)
WHERE rs.route_id = 'c0000032-deed-0000-0000-000000000002'
  AND NOT EXISTS (
    SELECT 1 FROM boarding_dropping_points bdp
    WHERE bdp.schedule_id = rs.id AND bdp.name = bp.name
  );

-- MT: Mumbai → Pune (route c0000041)
INSERT INTO boarding_dropping_points
       (schedule_id, name, type, address, arrival_time, landmark)
SELECT rs.id, bp.name, bp.type, bp.address,
       (TIMESTAMP '2000-01-01' + (rs.departure_time AT TIME ZONE 'Asia/Kolkata')::time
        + bp.offset_min * interval '1 minute')::time,
       bp.landmark
FROM route_schedules rs
CROSS JOIN (VALUES
  (0,   'Dadar Bus Depot',        'BOARDING', 'Dadar West, Mumbai 400028',    'Near Dadar Railway Station'),
  (25,  'Kurla LBS Road',         'BOARDING', 'LBS Marg, Kurla, Mumbai',      'Near Kurla Railway Station'),
  (170, 'Wakad Phata',            'DROPPING', 'Wakad, Pimpri-Chinchwad, Pune','Pune IT Park area'),
  (180, 'Shivajinagar Bus Stand', 'DROPPING', 'Shivajinagar, Pune 411005',    'Near Pune University')
) AS bp(offset_min, name, type, address, landmark)
WHERE rs.route_id = 'c0000041-deed-0000-0000-000000000002'
  AND NOT EXISTS (
    SELECT 1 FROM boarding_dropping_points bdp
    WHERE bdp.schedule_id = rs.id AND bdp.name = bp.name
  );

-- ── 10. BUS AMENITIES ─────────────────────────────────────────
INSERT INTO bus_amenities (bus_id, amenity_id)
SELECT b.bus_id::uuid, a.id
FROM (VALUES
  -- PTT Volvo AC (WiFi, AC, Charger, Water)
  ('b0000011-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000011-deed-0000-0000-000000000002', 'AC'),
  ('b0000011-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000011-deed-0000-0000-000000000002', 'WATER'),
  ('b0000012-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000012-deed-0000-0000-000000000002', 'AC'),
  ('b0000012-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000012-deed-0000-0000-000000000002', 'WATER'),
  ('b0000013-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000013-deed-0000-0000-000000000002', 'AC'),
  ('b0000013-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000013-deed-0000-0000-000000000002', 'WATER'),
  -- PTT Volvo Sleeper (WiFi, AC, Charger, Blanket, Water)
  ('b0000014-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000014-deed-0000-0000-000000000002', 'AC'),
  ('b0000014-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000014-deed-0000-0000-000000000002', 'BLANKET'),
  ('b0000014-deed-0000-0000-000000000002', 'WATER'),
  ('b0000015-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000015-deed-0000-0000-000000000002', 'AC'),
  ('b0000015-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000015-deed-0000-0000-000000000002', 'BLANKET'),
  ('b0000015-deed-0000-0000-000000000002', 'WATER'),
  -- NT Volvo Sleeper (WiFi, AC, Charger, Blanket, Water)
  ('b0000021-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000021-deed-0000-0000-000000000002', 'AC'),
  ('b0000021-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000021-deed-0000-0000-000000000002', 'BLANKET'),
  ('b0000021-deed-0000-0000-000000000002', 'WATER'),
  ('b0000022-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000022-deed-0000-0000-000000000002', 'AC'),
  ('b0000022-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000022-deed-0000-0000-000000000002', 'BLANKET'),
  ('b0000022-deed-0000-0000-000000000002', 'WATER'),
  ('b0000023-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000023-deed-0000-0000-000000000002', 'AC'),
  ('b0000023-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000023-deed-0000-0000-000000000002', 'BLANKET'),
  ('b0000023-deed-0000-0000-000000000002', 'WATER'),
  ('b0000024-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000024-deed-0000-0000-000000000002', 'AC'),
  ('b0000024-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000024-deed-0000-0000-000000000002', 'BLANKET'),
  ('b0000024-deed-0000-0000-000000000002', 'WATER'),
  ('b0000025-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000025-deed-0000-0000-000000000002', 'AC'),
  ('b0000025-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000025-deed-0000-0000-000000000002', 'BLANKET'),
  ('b0000025-deed-0000-0000-000000000002', 'WATER'),
  -- NT Semi-Sleeper (AC, Charger, Blanket)
  ('b0000026-deed-0000-0000-000000000002', 'AC'),
  ('b0000026-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000026-deed-0000-0000-000000000002', 'BLANKET'),
  ('b0000027-deed-0000-0000-000000000002', 'AC'),
  ('b0000027-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000027-deed-0000-0000-000000000002', 'BLANKET'),
  ('b0000028-deed-0000-0000-000000000002', 'AC'),
  ('b0000028-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000028-deed-0000-0000-000000000002', 'BLANKET'),
  -- RRE Volvo AC (WiFi, AC, Charger, Water)
  ('b0000031-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000031-deed-0000-0000-000000000002', 'AC'),
  ('b0000031-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000031-deed-0000-0000-000000000002', 'WATER'),
  ('b0000032-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000032-deed-0000-0000-000000000002', 'AC'),
  ('b0000032-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000032-deed-0000-0000-000000000002', 'WATER'),
  ('b0000033-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000033-deed-0000-0000-000000000002', 'AC'),
  ('b0000033-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000033-deed-0000-0000-000000000002', 'WATER'),
  ('b0000034-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000034-deed-0000-0000-000000000002', 'AC'),
  ('b0000034-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000034-deed-0000-0000-000000000002', 'WATER'),
  ('b0000035-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000035-deed-0000-0000-000000000002', 'AC'),
  ('b0000035-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000035-deed-0000-0000-000000000002', 'WATER'),
  -- RRE Semi-Sleeper (AC, Charger, Blanket)
  ('b0000036-deed-0000-0000-000000000002', 'AC'),
  ('b0000036-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000036-deed-0000-0000-000000000002', 'BLANKET'),
  ('b0000037-deed-0000-0000-000000000002', 'AC'),
  ('b0000037-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000037-deed-0000-0000-000000000002', 'BLANKET'),
  -- MT Volvo Sleeper (WiFi, AC, Charger, Blanket, Water)
  ('b0000041-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000041-deed-0000-0000-000000000002', 'AC'),
  ('b0000041-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000041-deed-0000-0000-000000000002', 'BLANKET'),
  ('b0000041-deed-0000-0000-000000000002', 'WATER'),
  ('b0000042-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000042-deed-0000-0000-000000000002', 'AC'),
  ('b0000042-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000042-deed-0000-0000-000000000002', 'BLANKET'),
  ('b0000042-deed-0000-0000-000000000002', 'WATER'),
  ('b0000043-deed-0000-0000-000000000002', 'WIFI'),
  ('b0000043-deed-0000-0000-000000000002', 'AC'),
  ('b0000043-deed-0000-0000-000000000002', 'CHARGER'),
  ('b0000043-deed-0000-0000-000000000002', 'BLANKET'),
  ('b0000043-deed-0000-0000-000000000002', 'WATER')
) AS b(bus_id, code)
JOIN amenity_master a ON a.code = b.code
ON CONFLICT DO NOTHING;

-- ── 11. SCHEDULE POLICIES ─────────────────────────────────────
INSERT INTO schedule_policies
       (schedule_id, luggage_policy, children_policy,
        pets_allowed, liquor_allowed, smoking_allowed,
        pickup_notes, rest_stops,
        date_change_allowed, date_change_fee_percent, date_change_min_hours)
SELECT rs.id,
  '1 bag up to 15 kg free; extra bags ₹100 each',
  'Children below 5 travel free with a ticket-holding adult',
  false, false, false,
  'Please arrive 15 minutes before departure with a valid photo ID.',
  '[]'::jsonb,
  true, 10, 6
FROM route_schedules rs
WHERE rs.route_id IN (
  'c0000011-deed-0000-0000-000000000002',
  'c0000041-deed-0000-0000-000000000002'
)
AND NOT EXISTS (SELECT 1 FROM schedule_policies sp WHERE sp.schedule_id = rs.id);

INSERT INTO schedule_policies
       (schedule_id, luggage_policy, children_policy,
        pets_allowed, liquor_allowed, smoking_allowed,
        pickup_notes, rest_stops,
        date_change_allowed, date_change_fee_percent, date_change_min_hours)
SELECT rs.id,
  '2 bags up to 15 kg free; extra bags ₹150 each',
  'Children below 5 travel free with a ticket-holding adult',
  false, false, false,
  'Please arrive 20 minutes before departure. Carry a valid photo ID.',
  '[{"location":"Kolad Rest Area","arrivalTime":"23:30","durationMinutes":20},{"location":"Kolhapur Dhaba","arrivalTime":"02:30","durationMinutes":15}]'::jsonb,
  true, 10, 12
FROM route_schedules rs
WHERE rs.route_id = 'c0000012-deed-0000-0000-000000000002'
AND NOT EXISTS (SELECT 1 FROM schedule_policies sp WHERE sp.schedule_id = rs.id);

INSERT INTO schedule_policies
       (schedule_id, luggage_policy, children_policy,
        pets_allowed, liquor_allowed, smoking_allowed,
        pickup_notes, rest_stops,
        date_change_allowed, date_change_fee_percent, date_change_min_hours)
SELECT rs.id,
  '1 bag up to 15 kg free; extra bags ₹100 each',
  'Children below 5 travel free with a ticket-holding adult',
  false, false, false,
  'Please arrive 15 minutes before departure with a valid photo ID.',
  '[{"location":"Nalgonda Highway Dhaba","arrivalTime":"23:30","durationMinutes":20},{"location":"Anantapur Rest Area","arrivalTime":"02:00","durationMinutes":15}]'::jsonb,
  true, 10, 12
FROM route_schedules rs
WHERE rs.route_id = 'c0000021-deed-0000-0000-000000000002'
AND NOT EXISTS (SELECT 1 FROM schedule_policies sp WHERE sp.schedule_id = rs.id);

INSERT INTO schedule_policies
       (schedule_id, luggage_policy, children_policy,
        pets_allowed, liquor_allowed, smoking_allowed,
        pickup_notes, rest_stops,
        date_change_allowed, date_change_fee_percent, date_change_min_hours)
SELECT rs.id,
  '1 bag up to 15 kg free; extra bags ₹100 each',
  'Children below 5 travel free with a ticket-holding adult',
  false, false, false,
  'Please arrive 15 minutes before departure with a valid photo ID.',
  '[{"location":"Vellore Rest Stop","arrivalTime":"23:30","durationMinutes":15}]'::jsonb,
  true, 10, 12
FROM route_schedules rs
WHERE rs.route_id = 'c0000022-deed-0000-0000-000000000002'
AND NOT EXISTS (SELECT 1 FROM schedule_policies sp WHERE sp.schedule_id = rs.id);

INSERT INTO schedule_policies
       (schedule_id, luggage_policy, children_policy,
        pets_allowed, liquor_allowed, smoking_allowed,
        pickup_notes, rest_stops,
        date_change_allowed, date_change_fee_percent, date_change_min_hours)
SELECT rs.id,
  '1 bag up to 15 kg free; extra bags ₹100 each',
  'Children below 5 travel free with a ticket-holding adult',
  false, false, false,
  'Please arrive 15 minutes before departure with a valid photo ID.',
  '[{"location":"Behror Highway Rest Stop","arrivalTime":"08:00","durationMinutes":15}]'::jsonb,
  true, 10, 6
FROM route_schedules rs
WHERE rs.route_id IN (
  'c0000031-deed-0000-0000-000000000002',
  'c0000032-deed-0000-0000-000000000002'
)
AND NOT EXISTS (SELECT 1 FROM schedule_policies sp WHERE sp.schedule_id = rs.id);
