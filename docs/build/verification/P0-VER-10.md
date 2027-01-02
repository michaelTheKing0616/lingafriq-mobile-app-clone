charter: v2

# P0-VER-10: Micro-mentor verification, safeguarding and payment (2027-01-02)

Claim: `docs/source/ELEVATION.md:5264`. Scope: client code and the API contract. The backend repo was unavailable.

Routes: `lib/my_app.dart:762` (`micro-mentor-hub`), `lib/my_app.dart:914` (`staff-micro-mentor-reports`), API `/api/v2/micro-mentors` at `lib/config/api_contract.dart:667`. No typed model; mentors and sessions are raw maps (`lib/services/community/micro_mentor_service.dart:11`).

P9 safety gate: G9 (`docs/build/03_PHASES_GATES.md:20`), hard stop H3 (`docs/build/03_PHASES_GATES.md:34`), epic `docs/build/cards/P9/E-P9-SAFETY.yaml`, follow-up card `docs/build/cards/P9/F-124.yaml`.

| Item | Finding | P9 gate |
|---|---|---|
| Verification flow | ABSENT. Anyone can self-enrol with name, bio, languages and `isActive: true` (`lib/screens/community/micro_mentor_hub_screen.dart:235`). The stored verified flag is display only (`lib/screens/community/micro_mentor_hub_screen.dart:27`); unverified mentors can be booked (`lib/screens/community/micro_mentor_hub_screen.dart:535`). | G9 blocker for minors |
| Safeguarding: drawer age gate | Present. Entry hidden when `socialBlocked` (`lib/screens/tabs_view/app_drawer/app_drawer_material3.dart:451`; bands at `lib/providers/age_policy_provider.dart:18`). | |
| Safeguarding: route and booking age or guardian check | ABSENT in client. The named route has no `AgePolicyRouteShell` (`lib/my_app.dart:762`) and is listed in search (`lib/services/search_index_service.dart:595`). Booking goes straight to the API (`lib/screens/community/micro_mentor_hub_screen.dart:143`); any failure is queued (`lib/services/community/micro_mentor_service.dart:66`). `HANDOFF.md:273` reports a server `stranger_contact` gate, not inspected here. | G9 blocker for minors |
| Safeguarding: session report | Present. `lib/services/community/micro_mentor_service.dart:121`, categories at `lib/screens/community/micro_mentor_session_detail_screen.dart:53`, staff queue at `lib/services/staff/micro_mentor_moderation_service.dart:6`. | |
| Safeguarding: recording consent | Present. `lib/services/community/micro_mentor_service.dart:138`. Upload needs both consents (`lib/screens/community/micro_mentor_session_detail_screen.dart:459`); local recording does not (`lib/screens/community/micro_mentor_session_detail_screen.dart:451`). | |
| Safeguarding: block a mentor | ABSENT in the micro-mentor screens and service. | G9 blocker for minors |
| Payment flow | ABSENT. The booking payload has no price or payment field (`lib/services/community/micro_mentor_service.dart:47`) and the API has no payment route. | G9 blocker for minors |
