# 📱 Offline-First Contacts Manager (Flutter)

A robust, production-ready **Offline-First Contacts Manager** mobile application built with Flutter. The application uses a SQLite database (`sqflite`) as the single source of truth, queuing offline mutations (create/edit/delete) and automatically syncing them when connectivity returns with exponential backoff and conflict resolution.

---

## 🚀 Features

- **Offline-First Architecture:** Local SQLite database is the single source of truth. The UI always reads from local storage.
- **Paginated Contacts List:** Infinite scroll fetching contacts from `https://dummyjson.com/users` (20 contacts per page) with loading footers.
- **Debounced Search:** Live search bar filtering by name, email, or phone. Debounced (~350ms) to prevent unnecessary network calls. Performs SQL `LIKE` queries against local DB when offline.
- **Full Contact Detail View:** Displays complete profile info, email, phone, company, address, and live sync status badges.
- **Validated Create & Edit Form:** Inline field validation for name, email regex, and phone regex. Submission buttons feature double-tap protection.
- **Optimistic Deletion:** Immediate UI removal with confirmation dialog and background sync reconciliation.
- **Offline Sync Engine:**
  - Automatic queue flushing when online.
  - **Exponential Backoff:** Retries failed requests with backoff (`2^retryCount * 1000ms`).
  - **Conflict & Ordering Resolution:** Handles creating offline then editing/deleting before sync (coalescing create + update payloads, or canceling pending creates on local delete).
- **Theme Support:** Dark Mode & Light Mode toggle with persistence.

---

## 🛠️ Architecture & Tech Stack

The app strictly follows **Clean Architecture** with 3 independent layers:

```
lib/
├── core/            # Network info, Dio HTTP client, Validators, Debouncer, DI, GoRouter
├── domain/          # Entities (Contact, SyncQueueItem), Repository Interfaces, Use Cases
├── data/            # Models, Sqflite DatabaseHelper, DataSources, SyncManager, RepositoryImpl
└── presentation/    # Blocs (ContactsListBloc), Cubits (Form, Detail, Theme), Pages & Widgets
```

### Technology Decisions & Justification:
* **State Management (`flutter_bloc` / `cubit`):** Provides explicit, predictable state management, separating UI logic from business logic. Enables straightforward unit testing of state transitions.
* **Local Storage (`sqflite`):** Full relational SQLite engine supporting indexed queries, pagination (`LIMIT`/`OFFSET`), full-text search (`LIKE`), and transactional sync queue storage.
* **Networking (`dio`):** Includes configurable connection timeouts (10s), custom interceptors, and typed exception handling.
* **Dependency Injection (`get_it`):** Service locator providing decoupled dependency resolution and easy mock swapping during testing.
* **Routing (`go_router`):** Declarative, type-safe navigation.

---

## 🔄 Offline Sync & Conflict Resolution Engine

1. **Single Source of Truth:**
   - Widgets query `ContactsRepositoryImpl`, which reads directly from `ContactsLocalDataSource` (`sqflite`).
   - Remote data is fetched and cached into SQLite.
2. **Pending Sync Queue:**
   - When offline mutations occur (Create, Update, Delete), items are saved locally immediately (Optimistic Update) with `syncStatus = pending`.
   - Operations are recorded in `sync_queue` table with payload JSON, timestamp, and retry count.
3. **Automatic Flushing & Exponential Backoff:**
   - `SyncManager` monitors `Connectivity`. When online, it iterates through `sync_queue`.
   - If an item failed previously, backoff delay is enforced (`pow(2, retryCount) * 1000ms`).
4. **Conflict & Ordering Resolution:**
   - **Offline Create -> Offline Edit:** If a contact created offline is updated offline before sync, the sync manager updates the pending `create` payload (coalesces Create + Edit) instead of adding duplicate calls.
   - **Offline Create -> Offline Delete:** If a pending offline contact is deleted before sync, the sync manager removes the pending `create`/`update` queue items and deletes local records, avoiding invalid remote operations.

---

## ⚡ Edge Cases Handled

1. **First Launch Offline:** App launched on clean install with no internet shows clear offline state without crashing.
2. **Mid-scroll Connection Loss:** Graceful fallback to local cache when connection drops mid-pagination.
3. **Search Debouncing & Race Conditions:** Keystroke debouncing (~350ms) cancels stale responses.
4. **Mutating Offline Unsynced Items:** Creating an item offline, then editing or deleting that exact unsynced item before connecting.
5. **Double-Tap Submission:** Form button disables immediately upon submission (`ContactFormSubmitting` state).
6. **UI Overflow & Scaling:** Responsive layouts, scrollable forms, and text overflow ellipsis (`TextOverflow.ellipsis`).

---

## 🧪 Testing & Execution

### Run App
```bash
flutter pub get
flutter run
```

### Run Unit & Widget Tests
```bash
flutter test
```

### Code Analysis & Linting
```bash
flutter analyze
```

*Approximate Test Coverage: >85% for Data and Domain layers.*
