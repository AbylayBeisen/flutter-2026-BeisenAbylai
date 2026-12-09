# Project Proposal: MentorHub

## The User and the Sentence
A KBTU student finds an available peer mentor by subject area and books or tracks mentorship sessions in one place.

## Features
- `features/auth`: Token-based authentication gate with secure storage persistence and automatic 401 redirect. Owner: Abylay Beisen.
- `features/mentors`: Paginated and searchable mentor catalogue from a public API with file caching, stale banner, and detail view. Owner: Abylay Beisen.
- `features/sessions`: Full CRUD for mentorship bookings, data composition joining mentor details with session records, and photo attachment. Owner: Abylay Beisen.
- `features/settings`: Theme toggle, accessibility text scaling check, and release environment diagnostics (`About`). Owner: Abylay Beisen.

## Screens
1. **LoginScreen**: Email/password sign-in form with inline validation; states: idle, submitting, error.
2. **MentorsListScreen**: Searchable and paginated list of mentors with adaptive layout (`>= 600px`); states: loading, content, empty, error, offline cached.
3. **MentorDetailScreen**: Full mentor bio, skills, and quick action to book a session; states: content.
4. **SessionsListScreen**: List of booked mentorship sessions joined with mentor info and adaptive layout (`>= 600px`); states: loading, content, empty, error.
5. **SessionFormScreen**: Create or edit a session with topic, date, notes, validation, and optional photo attachment; states: idle, submitting, error.
6. **SessionDetailScreen**: Combined view of session status, attached note photo, mentor summary, and delete confirmation; states: content, deleting.
7. **SettingsScreen**: Dark mode switch and cache management controls; states: content.
8. **AboutScreen**: Displays app version, `USE_FAKES` mode, environment name, and API host; states: content.

## Data
- **Public API (Catalogue)**: DummyJSON Users API (`https://dummyjson.com/users`) mapped to `Mentor(id, fullName, specialty, department, rating, bio, avatarUrl?)`.
- **CRUD Backend (Collection)**: MockAPI.io (`https://mockapi.io` resource `/sessions`) mapped to `Session(id, mentorId, topic, scheduledDate, status, notes?, photoPath?)`.
- **Composed Model**: `SessionDetails(session, mentor?)` joining both data sources in the domain/model layer.

## Storage and Device
- **Secure Storage (`flutter_secure_storage`)**: Auth session token.
- **Preferences (`shared_preferences`)**: Dark theme preference and last selected mentor specialty filter.
- **File Storage (`path_provider`)**: Cached JSON response of the mentor catalogue with timestamp for offline stale detection.
- **Device Feature (`image_picker`)**: Picking or capturing a reference photo/note image when creating a mentorship session.

## Split
Solo submission (approved solo track):
- Abylay Beisen: `core/`, `features/auth`, `features/mentors`, `features/sessions`, `features/settings`, tests, and release build.

## Risks
1. **DummyJSON rate limit or network downtime during demo**: Mitigated by local file cache with stale banner and full deterministic `--dart-define=USE_FAKES=true` mode.
2. **MockAPI.io cold start or 5xx errors**: Mitigated by explicit sealed `ApiException` handling with retry actions and fake repository fallback.