-- OPTIONAL. Fictional listings for isolated development databases only.
BEGIN;
INSERT INTO businesses(id,name,category,description,status,verified) VALUES
('10000000-0000-4000-8000-000000000001','DEMO Blue Ridge Grocers','Groceries','Fictional demo grocery listing','published',true),
('10000000-0000-4000-8000-000000000002','DEMO Summit Auto Care','Auto services','Fictional demo mechanic listing','published',true)
ON CONFLICT DO NOTHING;
INSERT INTO branches(id,business_id,branch_name,address,position,published) VALUES
('20000000-0000-4000-8000-000000000001','10000000-0000-4000-8000-000000000001','Demo Mbabane','Fictional test location',ST_SetSRID(ST_MakePoint(31.140,-26.315),4326)::geography,true),
('20000000-0000-4000-8000-000000000002','10000000-0000-4000-8000-000000000002','Demo Mbabane','Fictional test location',ST_SetSRID(ST_MakePoint(31.150,-26.320),4326)::geography,true) ON CONFLICT DO NOTHING;
INSERT INTO branch_hours(branch_id,weekday,start_min,end_min) SELECT id,d,480,1080 FROM branches CROSS JOIN generate_series(0,6) AS d WHERE id IN ('20000000-0000-4000-8000-000000000001','20000000-0000-4000-8000-000000000002') ON CONFLICT DO NOTHING;
COMMIT;
