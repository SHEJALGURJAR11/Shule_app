# Shule Direct — Group Chat (Flutter Assignment)

Mobile app for **Shule Direct** group chat: login with JWT, list conversations, real-time messaging over WebSocket, send/delete messages, and Figma-aligned UI including a programmatic score gauge.

## Tech stack (per assignment)

| Layer | Package |
|--------|---------|
| State | `flutter_bloc` (Cubit) |
| HTTP | `dio` |
| WebSocket | `web_socket_channel` |
| DI | `get_it` |
| Secure storage | `flutter_secure_storage` |

## Project structure

```
lib/
├── main.dart                 # App entry, routes
├── constants/                # API URLs, colors, strings, config
├── cubit/                    # LoginCubit, ConversationsCubit, ChatCubit
├── states/                   # Equatable states per feature
├── model/                    # JSON models
├── repo/                     # Repositories (thin layer over services)
├── service/                  # Dio API, WebSocket, secure storage
├── screen/                   # Splash, Login, Conversations, Chat
├── widgets/                  # Reusable UI (gauge, bubbles, app bar, …)
├── routes/                   # Named routes
└── utils/                    # DI, parsing, dedupe, dates, errors
```

**Flow:** `Screen → Cubit → Repo → Service → API`

## App flow (end-to-end)

```
Splash (check JWT in secure storage)
    ↓
Login → POST /candidates/login/ → store token + user id
    ↓
Groups list → GET /chat/conversations/
    ↓
Open chat → GET /chat/messages/?conversation=&limit=&offset=
    ↓
WebSocket → wss://…/ws/chat/{id}/?token=
    ↓
Send → POST /chat/messages/  |  Delete → DELETE /chat/messages/{id}/
```

## Screens

### 1. Splash
- Reads token from `flutter_secure_storage`
- Navigates to **Conversations** if logged in, else **Login**

### 2. Login
- Animated **ScoreGauge** (`CustomPainter` + `TweenAnimationBuilder`) — no static gauge image
- Demo credentials in `AppConfig` (assignment test account)
- `LoginCubit` → `AuthRepo` → `AuthService` (Dio POST)
- JWT from response body or `Authorization` header; stored securely
- Bearer token attached on all later requests via `ApiClient` interceptor

### 3. Groups (conversations)
- Shared maroon status bar + `MainAppBar` (search, notifications, profile)
- **Form - 1** filter UI, search filters list client-side
- `ConversationsCubit` loads groups from API
- Pull-to-refresh; tap opens chat
- Logout clears token and disconnects WebSocket

### 4. Group chat
- Breadcrumb + group header with avatar and online count
- Watermark background (`CustomPainter`)
- **Message bubbles (Figma):**
  - **You:** `[😊][⋮]` left of light bubble; time + ✓ + "You" below
  - **Others:** avatar + maroon bubble + `[😊][⋮]` right; name + time below
- Pagination: scroll to top loads older messages (scroll position preserved)
- **Optimistic send** with dedupe when WebSocket echoes the same message
- **Reply** via `reply_to` in POST body; reply banner in input bar
- **Delete** (your messages) with optimistic UI + rollback on error
- Connection banner with tap-to-retry if WebSocket drops

## API reference (implemented)

| Step | Method | Endpoint |
|------|--------|----------|
| Login | POST | `/candidates/login/` |
| Conversations | GET | `/chat/conversations/` |
| Messages | GET | `/chat/messages/?conversation=&limit=&offset=` |
| Live chat | WS | `/ws/chat/{conversationId}/?token=` |
| Send | POST | `/chat/messages/` |
| Delete | DELETE | `/chat/messages/{messageId}/` |

Base URL: `https://dev-api.supersourcing.com/shuledirect-service`

## Run locally

```bash
flutter pub get
flutter run
```

## Tests

```bash
flutter test
```

Widget test covers `ScoreGauge` rendering.

## Notes for reviewers

- **Partial UI** (register, forgot password, attachments) is visual-only where not in the API spec.
- **Real-time** depends on the dev WebSocket server; REST send/history still work if WS is down.
- Code avoids non-assignment features (local-only edit/reactions were removed to keep the codebase focused).
