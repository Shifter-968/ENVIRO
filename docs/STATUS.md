# Implementation status (M0)
- [x] React JSX + CSS responsive interface, provisional compass mark and palette
- [x] Development demo with fictional content and local saves
- [x] Express REST starter, Zod validation, hashed opaque session cookies, parameterized SQL
- [x] PostgreSQL/PostGIS initial schema and optional dev seed
- [x] Public search with radius/open now and catalogue keyword match
- [x] Merchant account membership checks; create business, branches/hours, catalogue, drafts and submit
- [x] Basic admin approval endpoints and audit trail for approval
- [x] Optional AI search interpretation with bounded keyword fallback
- [x] Event intake and 30-day raw event totals; UI emits basic view/save/contact/directions signals
- [x] Configurable billing information (no payment collection or confirmation)
- [ ] Reproducible migration runner and comprehensive PostGIS integration tests
- [ ] Complete accessible production UI, merchant forms, account verification/recovery and admin controls
- [ ] Privacy-safe search POST and consent-backed preference synchronization
- [ ] Media storage and video playback, alert worker, campaign placement, payment review and creative service pipeline
- [ ] Provider approval and compliance review, security hardening and deployment
- [ ] Browser cross-device acceptance, accessibility/focus and load tests

**Known limitations:** source is an engineering foundation, not audited or production complete. Client preference and saved-item synchronization is incomplete. Starter optional AI uses JSON-mode Chat Completions with validated output; migrate to verified Responses structured schema in M4. Schema initial limits are not yet enforced; active ad campaigns are not served. Analytics are simple event counts, not unique reach, verified conversions or billed impressions. UI demo distances are fictional; live distances are straight-line. The area selector uses a small registry, not a geocoder. Video and creative services are not connected. Do not deploy with real payments or customer data before completing production gates.

## M1 directory slice (partial implementation)
- [x] Approved-area registry migration and area selector API/UI
- [x] Privacy-safe POST discovery; coordinates are not placed in URLs
- [x] Direct catalogue/product result search in live discovery
- [x] Secure session-gated saved-post and follow APIs
- [x] Server-synced preference update and consent event logging
- [ ] Email verification and password recovery: token consumption exists, but issuing tokens is disabled until a real delivery integration is configured and tested
- [ ] Listing abuse reports: submission exists, but review and audit workflows are incomplete
- [x] Live merchant business and branch creation UI
- [ ] Comprehensive PostGIS migration and integration tests
- [ ] Real email delivery, verified-email merchant publishing gate and account recovery UI
- [ ] Catalogue/branch/hours administration completeness and direct shareable routes
- [ ] Verification evidence workflow and admin moderation UI

## Database connection (30 December 2026)
- Initialized the supplied empty Supabase project with migrations 001, 003 and 004 in one transaction; the development seed was not applied.
- Verified TLS against the project CA, enabled PostGIS, and confirmed RLS is enabled on all 31 application tables. Anonymous direct access to user records was denied.
- Verified basic radius and opening-hours behavior with rolled-back test data, and smoke-tested live health, area and empty discovery endpoints.
- A repeatable migration runner, full authorization/integration tests, a least-privilege API database role and production deployment remain outstanding. The existing connection uses a privileged database role.
