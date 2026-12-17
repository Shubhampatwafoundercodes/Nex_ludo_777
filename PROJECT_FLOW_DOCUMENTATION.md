# Nex Ludo 777 — Full Project Architecture & Flow Documentation

> **Notice for Developers & AI Assistants**: This document provides a complete guide to the architecture, navigation flow, state management, socket events, API endpoints, and design rules of the **Nex Ludo 777** project. Read this file first before making changes!

---

## 1. Project Overview & Tech Stack

- **App Name**: Nex Ludo 777 (2026 Edition)
- **Framework**: Flutter (Dart)
- **State Management**: `Provider` (`MultiProvider`)
- **Navigation / Routing**: `GoRouter` (`AppRouter`) + `SmoothPageRoute`
- **Networking**: `http` REST API client + `socket_io_client` WebSocket for Realtime Gameplay
- **Local Storage**: `shared_preferences`
- **Image Caching**: `cached_network_image`

---

## 2. Directory Structure

```
lib/
├── main.dart                             # App initialization, MultiProvider, Root MyApp
├── generated/                            # Generated asset helpers
└── ludo_game/
    ├── constant/
    │   ├── audio/                        # AudioService & GameHaptics
    │   ├── board/                        # BoardConfig, BoardStructure, Cell calculations
    │   ├── enum/                         # GamePhase, PlayerColor, RoomStatus, etc.
    │   ├── game_helper/                  # MovementHelper, KillHelper, BotAI
    │   ├── model/                        # Piece, Player, GameState
    │   ├── themes/                       # AssetTheme & Board themes
    │   └── widget/                       # PawnWidget, DiceWidget, BoardCellWidget
    ├── helper/
    │   ├── network/                      # NetworkApiServices & BaseApiServices
    │   ├── response/                     # ApiResponse wrapper
    │   └── app_exception.dart             # Custom Exception classes
    ├── offline/
    │   ├── provider/                     # OfflineGameProvider, SetUpProvider
    │   └── ui/                           # Offline Ludo game board & setup sheets
    ├── online/
    │   ├── model/                        # OnlineRoom, SocketEvents
    │   ├── provider/                     # OnlineGameProvider, OnlineLobbyProvider
    │   ├── service/                      # SocketService, VoiceProvider
    │   └── ui/
    │       ├── dice/                     # OnlineDiceLayer
    │       ├── ludo_board_design/        # OnlineLudoBoard, OnlineLudoHomeLayout
    │       ├── pawn/                     # OnlinePawnLayer, OnlinePawnWidget
    │       ├── widget/                   # OnlineMatchmakingScreen, OnlineLobbyScreen
    │       └── ludo_online_screen.dart   # Main Online Ludo Game Screen
    ├── repo/
    │   ├── model/                        # ProfileModel, BannerModel, BetValueModel
    │   ├── auth_repo.dart                # Auth & Setting API calls
    │   └── create_join_repo.dart         # Room API calls
    ├── res/
    │   ├── api_urls.dart                 # Base URLs and Endpoint definitions
    │   ├── app_router.dart               # GoRouter route definitions & smooth transitions
    │   └── const_text.dart               # Text styling components
    ├── shared_common_widget/             # AppToast, AppTextField, ExitAppBottomSheet
    └── ui/
        ├── account/                      # AccountScreen, EditProfileScreen, PayoutSettingsScreen
        ├── auth/                         # PremiumLudoLogin, OtpVerifyScreen
        ├── home/                         # NewLudoHomeScreen & HomeViewContent
        ├── notifications/                # NotificationsScreen (Alerts & Activity tabs)
        ├── provider/                     # UserProvider, AuthProvider, ProfileProvider
        ├── splash/                       # SplashScreen
        ├── turbo/                        # LudoTurboScreen (Contest matches & 4P Maintenance)
        └── wallet/                       # WalletScreen, AddCashScreen, WithdrawMoneyScreen
```

---

## 3. App Architecture & State Management (Providers)

The app uses `MultiProvider` initialized in `lib/main.dart`:

1. **`UserProvider`** (`lib/ludo_game/ui/provider/user_provider.dart`):
   - Manages user authentication token, mobile number, and user ID saved in `SharedPreferences`.
   - `saveUser()`, `loadUser()`, `logout()`.

2. **`AuthProvider`** (`lib/ludo_game/ui/provider/auth_provider.dart`):
   - Manages login, registration, and OTP verification flow (`AuthState`).
   - `loginWithPassword()`, `verifyOtp()`, `reset()`.

3. **`ProfileProvider`** (`lib/ludo_game/ui/provider/profile_provider.dart`):
   - Fetches & stores profile details (`ProfileModel`), coins/wallet balance, coin packs (`BetValueModel`), settings, policies, and dynamic backend banners (`BannerModel`).
   - `fetchProfile()`, `fetchBanners()`, `fetchCoinPacks()`, `updateProfile()`, `clear()`.

4. **`OnlineGameProvider`** (`lib/ludo_game/online/provider/online_game_provider.dart`):
   - Manages real-time multiplayer online match state over WebSockets (`SocketService`).
   - Handles room creation, join, ready status, dice rolling, pawn movement animations, kill animations, extra turns, and win detection.
   - Enqueues socket events sequentially via `_eventQueue` to ensure perfect animation synchronization.

5. **`VoiceProvider`** (`lib/ludo_game/online/service/agora_service.dart`):
   - Standalone ChangeNotifier stub providing seat mapping and mute status tracking (Agora native SDK dependency removed).

6. **`OfflineGameProvider`** (`lib/ludo_game/offline/provider/offline_game_provider.dart`):
   - Manages local offline Ludo game state against AI bots or pass-and-play friends.

---

## 4. Navigation Routes (`AppRouter`)

Configured using `GoRouter` in `lib/ludo_game/res/app_router.dart`:

| Route Path | Screen Widget | Description |
| :--- | :--- | :--- |
| `/` | `SplashScreen` | App launcher & splash animation |
| `/login` | `PremiumLudoLogin` | Login / Registration form with password toggle |
| `/otp` | `OtpVerifyScreen` | OTP verification screen |
| `/home` | `NewLudoHomeScreen` | Main home screen with bottom nav bar |
| `/account` | `AccountScreen` / `AccountView` | Profile details, stats, policies & Logout button |
| `/edit-profile` | `EditProfileScreen` | Avatar selection & username editing |
| `/wallet` | `WalletScreen` | Cash, Winnings, Cashback breakdown & history link |
| `/add-cash` | `AddCashScreen` | Deposit cash with quick chips, promo code `LIFETIME15` & instructions |
| `/withdraw` | `WithdrawMoneyScreen` | Winning/Deposit balance cards, UPI ID form & limit pills |
| `/ludo-turbo` | `LudoTurboScreen` | Turbo 2P contest list with timers, filter pill & 4P Maintenance UI |
| `/notifications` | `NotificationsScreen` | ALERTS & ACTIVITY tabs with status badges |
| `/policy` | `PolicyDetailScreen` | Dynamic HTML/text viewer for terms, privacy & disclaimer policies |

---

## 5. Backend REST API Endpoints (`ApiUrls`)

File: `lib/ludo_game/res/api_urls.dart`

```dart
class ApiUrls {
  // Primary Base URL:
  static const baseUrl = 'https://nexludo.consultify.site/';
  
  // Reference URL (commented):
  // static const baseUrl = 'https://ludoforalladmin.wingo4all.site/';

  static const apiVerifyUrl = '${baseUrl}api/';
  static const loginPasswordUrl = '${apiVerifyUrl}auth/login-password';
  static const registerUrl = '${apiVerifyUrl}auth/register';
  static const loginUrl = '${apiVerifyUrl}auth/login';
  static const verifyUrl = '${apiVerifyUrl}auth/verify';
  static const profileUrl = '${apiVerifyUrl}auth/getProfile';
  static const betValueUrl = '${apiVerifyUrl}auth/getBetValues';
  static const updateProfileUrl = '${apiVerifyUrl}auth/update_profile';
  static const createRoomUrl = '${apiVerifyUrl}game/createRoom';
  static const joinRoomUrl = '${apiVerifyUrl}game/joinRoom';
  static const getCoinsValueUrl = '${apiVerifyUrl}game/getCoinsValues';
  static const addCoinsUrl = '${apiVerifyUrl}auth/add-coins';
  static const getTransactionUrl = '${apiVerifyUrl}setting/transactions?';
  static const getAllSettingsUrl = '${apiVerifyUrl}setting/getAllSettings';
  static const getBannersUrl = '${apiVerifyUrl}setting/banners';
}
```

---

## 6. Realtime Socket.io Event Flow

File: `lib/ludo_game/online/model/socket_events.dart`

### Client ➔ Server Events:
- `joinRoom`: Send `roomCode` & `playerId` to join lobby
- `startGame`: Host starts the game
- `rollDice`: Send `diceValue` & `rollId`
- `movePiece`: Send `pieceId`, `positions` array & `isHomeToStart`
- `pieceKilled`: Notify server of killed pawn
- `turnChanged`: Emit turn switch or extra turn
- `noValidMoves`: Emit when rolled dice cannot move any piece
- `playerWon` / `gameOver`: Emit ranking & game completion

### Server ➔ Client Events:
- `roomJoined`, `roomUpdated`, `playerLeft`, `playerDisconnected`, `playerReconnected`
- `gameStarted`, `diceRolled`, `pieceMoved`, `pieceKilled`, `turnChanged`, `gameOver`

---

## 7. Crucial Layout & Development Rules

1. **Banner Cards & Images**:
   - `_buildDynamicBannerCard` in `HomeViewContent` renders pure backend API banner images using `CachedNetworkImage`.
   - **No Manual Text Overlays**: Do NOT draw static text overlays (like "PLAY NOW" or "Nex Ludo 777") on top of API banner images.
   - **Shimmer Placeholder**: While API images load, `BannerShimmerWidget` displays a smooth sweeping gradient animation.
   - **Image Fit**: `fit: BoxFit.fill` paints 100% edge-to-edge inside `ClipRRect(borderRadius: BorderRadius.circular(18))`.

2. **Ludo Board & Pawn Coordinates**:
   - `OnlineLudoBoard` rotates the board container by `rotationAngle` using `Transform.rotate` to bring the local player's color to the bottom-left.
   - Because the board rotates as a single unit, `OnlineLudoHomeSection` uses `BoardConfig.commonHomePawnOffsets` (`(0.23, 0.18)`, `(0.55, 0.18)`, `(0.23, 0.45)`, `(0.55, 0.45)`) so pawns sit 100% centered inside their home circles for all 4 players (Red, Green, Yellow, Blue).

3. **Dialogs & Bottom Sheets Overflow Prevention**:
   - Always wrap content inside `Dialog` / pop-up windows in `SingleChildScrollView(physics: BouncingScrollPhysics(), child: Column(...))` to prevent vertical `RenderFlex OVERFLOWING` errors on smaller mobile screens.

4. **Soft Keyboard Handling**:
   - On form submissions (Login, Register, OTP, Profile Edit, Add Cash, Withdraw), invoke `FocusScope.of(context).unfocus()` to automatically dismiss the soft keyboard.

5. **GitHub Push Policy**:
   - **CRITICAL**: Do NOT execute `git push` automatically after making changes. ONLY run `git push` when the user explicitly instructs to push to GitHub!

6. **Voice & Chat Controls**:
   - Agora voice call integration and in-game mic toggle buttons are disabled.
   - In-game chat message icon (`msge.png`), chat simulation animation (`startChatSimulation()`), and animated speech bubble overlays (`OnlineFloatingChat`) are commented out.

7. **Random Matchmaking & Bot Rule**:
   - `OnlineMatchmakingScreen` matches 100% real online players. Automatic bot filling (`_fillWithBots()`) is disabled/commented out.
   - Searching slots cycle through `assets/uiImage/avtaar/1.png` to `7.png` every 200ms with a glowing pulse ring.
   - The 30-second countdown timer is managed client-side (`Timer.periodic`) for smooth `00:30 -> 00:00` UI countdown. When server emits `game_started`, timer cancels & game opens. If 30s timeout completes without a match, matchmaking cancels automatically and refunds entry fee.

8. **Score-Based Ludo System**:
   - Live score is displayed on each player's avatar card (`⭐ score`).
   - Moving forward adds points equal to step count (`+diceValue`).
   - Killing an opponent's pawn deducts the steps traveled from the killed player (`-steps`) and adds those points to the killer player (`+steps`).
   - Backend manages `score` inside socket events (`piece_moved`, `pieceKilled`, `game_over`). Highest score wins!

---

## 8. Realtime `"players"` Array Payload Schema & Key Breakdown

Below is the complete JSON structure and field specification for the `"players": [ ... ]` list array received from / sent to the Socket.io server:

```json
"players": [
  {
    "id": "65ab9f10c32b12345",
    "user_id": "65ab9f10c32b12345",
    "username": "Rohit_777",
    "color": "red",
    "type": "human",
    "isLocalPlayer": true,
    "is_host": true,
    "is_ready": true,
    "isConnected": true,
    "socket_id": "K9z_a1B2c3D4",
    "avatarUrl": "https://nexludo.consultify.site/avatars/a1.png",
    "seatIndex": 0,
    "score": 0,
    "eliminated": false,
    "pieces": [
      {
        "id": "red_piece_0",
        "playerId": "65ab9f10c32b12345",
        "color": "red",
        "position": -1,
        "isCompleted": false,
        "homeSlotIndex": 0
      },
      {
        "id": "red_piece_1",
        "playerId": "65ab9f10c32b12345",
        "color": "red",
        "position": -1,
        "isCompleted": false,
        "homeSlotIndex": 1
      },
      {
        "id": "red_piece_2",
        "playerId": "65ab9f10c32b12345",
        "color": "red",
        "position": -1,
        "isCompleted": false,
        "homeSlotIndex": 2
      },
      {
        "id": "red_piece_3",
        "playerId": "65ab9f10c32b12345",
        "color": "red",
        "position": -1,
        "isCompleted": false,
        "homeSlotIndex": 3
      }
    ]
  }
]
```

### Player Object Field Definitions:
- `id` / `user_id` (String): Unique MongoDB/Server User ID.
- `username` / `name` (String): Display name of player.
- `color` (String): Assigned color (`"red"`, `"blue"`, `"yellow"`, `"green"`).
- `type` (String): `"human"` or `"bot"`.
- `is_host` / `isHost` (Boolean): `true` if room creator/host.
- `is_ready` / `isReady` (Boolean): `true` if player is ready in lobby.
- `isConnected` (Boolean): Socket connection status.
- `socket_id` / `socketId` (String): Socket.IO socket identifier.
- `avatarUrl` (String): Profile avatar image URL.
- `seatIndex` (Integer): Assigned room seat (0, 1, 2, 3).
- `score` (Integer): Accumulated points.
- `eliminated` (Boolean): `true` if player left or was eliminated.
- `pieces` (Array): List of 4 Piece objects.

### Piece Object Field Definitions:
- `id` (String): `${color}_piece_${slot}` (e.g. `"red_piece_0"`).
- `playerId` (String): Belongs to player's `id`.
- `color` (String): Piece color (`"red"`, `"blue"`, `"yellow"`, `"green"`).
- `position` (Integer): `-1` (Home), `1..52` (Track), `53..58` (Home Stretch), `99` (Finished).
- `homeSlotIndex` (Integer): Slot index (0, 1, 2, 3) inside home base.
- `isCompleted` (Boolean): `true` if piece reached finish target.

---

## 9. Recent Advanced Features & API Specifications

1. **Payout & Bank Settings System**:
   - `GET /api/wallet/payout-details` & `POST /api/wallet/payout-details`.
   - `PayoutDetailsModel` parses UPI ID, Bank Name, Account Number, Account Holder Name, IFSC Code.
   - When saved, fields pre-fill with **Green Border (`#22C55E`)**, text fields are **LOCKED (`readOnly: true`)**, and save button is disabled.

2. **Expandable Top-Left Live Leaderboard Widget**:
   - Ultra-compact vertical capsule pinned to extreme left (`left: 0`).
   - Default state shows pulsing red dot + scores (`🔴 ⭐ 25 ▶`).
   - Tapping expands to show full sorted rankings (#1 Leader on top).

3. **Reconnection-Proof 5-Minute Match Timer**:
   - Positioned Top Center (`⏱ MM:SS`).
   - Dynamically calculates `(match_timer - (nowMs - game_start_timestamp)/1000)` so remaining match time is 100% identical on all devices upon reconnection.

4. **15-Second Turn Timer Ring & 3 Missed Chances Dots**:
   - 60FPS smooth shrinking square timer ring around active avatar box (turns RED for last 5s).
   - 3 Missed Chances Dots Badge (`top: -8`) on avatar top border: `⚪ ⚪ ⚪` (0) ➔ `🔴 ⚪ ⚪` (1) ➔ `🔴 🔴 ⚪` (2) ➔ `🔴 🔴 🔴` (3 - Disqualified).

5. **Celebration & Winner Popup**:
   - `GameWinnerPopUp` displays `CONGRATULATIONS!`, animated fireworks/confetti particles, `PRIZE WON: ₹X.XX`, and plays win sound effect when local player wins!

6. **Server-Authoritative Anti-Cheat Dice Roll**:
   - Client emits `roll_dice` with `{ roomCode, playerId, rollId }` (without local diceValue).
   - Server generates random 1-6 integer server-side (with 3-consecutive-sixes anti-cheat) and broadcasts `dice_rolled`.

7. **Pawn Position Stale Protection**:
   - Client merges `players` payload during turn changes while preserving active on-board positions (`position >= 0`), preventing pawns from resetting back to home base `-1`.

8. **Silent Opponent Action Audio Rules**:
   - Dice roll and pawn move step sounds play ONLY for local player's actions (`isMyTurn == true`). Opponent actions execute silently.

9. **Optional Registration Referral Code**:
   - `login_screen.dart` features optional `Referral Code (Optional)` text field sending `"refer_code"` to `POST /api/auth/register`.

10. **Single-Push Navigation & Active Match Rejoin Protection**:
   - `OnlineMatchmakingScreen` uses `_isGameNavigated = true` single-push guard, preventing duplicate `OnlineLudoScreen` pushes or frozen screens on game start.
   - `LudoTurboScreen` checks `profile.hasActiveMatch` before entry, showing interactive "MATCH IN PROGRESS" rejoin modal.

11. **Step 3: Disqualification Modal & Exit Transition**:
   - When a player reaches 3 missed chances, server broadcasts `player_eliminated`.
   - On disqualified player's device, `OnlineDisqualifiedModal` displays **"DISQUALIFIED FOR INACTIVITY"** before returning to Home. Opponents' avatar cards show `DISQUALIFIED` badge and skip turns.

12. **Step 4: Network Switch Recovery & Re-socketing**:
   - On WiFi ↔ 4G/5G switch, `SocketService` re-joins room via `player_reconnected` and restores board state with 0ms delay.

---

## 11. Production Roadmap Progress

- **Point 1**: Lag Compensation & Move ACK Guard (Done ✅)
- **Point 2**: Active Match Check & Reconnection State Sync (Done ✅)
- **Point 3**: Disqualification Modal & Exit Transition (Done ✅)
- **Point 4**: Network Switch Recovery & Re-socketing (Done ✅)
- **Point 5**: Server-Side Anti-Cheat Distance & Rules Validation (Next 🚀)

---

*Last Updated: February 2026*
