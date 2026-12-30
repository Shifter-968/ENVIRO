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
- [ ] Database migration execution against real PostGIS and integration tests
- [ ] Complete accessible production UI, merchant forms, account verification/recovery and admin controls
- [ ] Privacy-safe search POST and consent-backed preference synchronization
- [ ] Media storage and video playback, alert worker, campaign placement, payment review and creative service pipeline
- [ ] Provider approval and compliance review, security hardening and deployment
- [ ] Browser cross-device acceptance, accessibility/focus and load tests

**Known limitations:** source is an engineering foundation, not audited or production complete. A local API database was unavailable in this authoring environment, so SQL was not executed. Client preference controls and saved items remain on-device. Starter optional AI uses JSON-mode Chat Completions with validated output; migrate to verified Responses structured schema in M4. Schema initial limits are not yet enforced; active ad campaigns are not served. Analytics are simple event counts, not unique reach, verified conversions or billed impressions. UI demo distances are fictional; live distances straight-line. Public search without position returns published listings across areas; manual area selector and geocoder need implementation. Search only surfaces business/offer cards, not direct product cards. Video and creative services not connected. Do not deploy with real payments or customer data before completing production gates.

## M1 directory slice (partial implementation)
- [x] Approved-area registry migration and area selector API/UI
- [x] Privacy-safe POST discovery; coordinates are not placed in URLs
- [x] Direct catalogue/product result search in live discovery
- [x] Secure session-gated saved-post and follow APIs
- [x] Server-synced preference update and consent event logging
- [ ] Email verification and password recovery: token consumption exists, but issuing tokens is disabled until a real delivery integration is configured and tested
- [ ] Listing abuse reports: submission exists, but review and audit workflows are incomplete
- [x] Live merchant business and branch creation UI
- [ ] PostGIS migration execution and integration tests (Docker unavailable in this environment)
- [ ] Real email delivery, verified-email merchant publishing gate and account recovery UI
- [ ] Catalogue/branch/hours administration completeness and direct shareable routes
- [ ] Verification evidence workflow and admin moderation UI
