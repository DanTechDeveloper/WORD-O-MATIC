# Rules

> Version 1.3

## Code

- No comments. Explain _why_ only when necessary.
- Prefer extending existing implementations.
- Follow Laravel naming conventions.
- One responsibility per method and per file.
- Frontend: plain JSX, local state, reuse components.

## Architecture

- Thin controllers. Business logic in Services when reused.
- Validation: inline `$request->validate()` in controllers.
- Auth: middleware-based (`EnsureUserRole`), no Policy files.
- Notifications: Laravel Mail, queued (`->queue()`).
- `StudentProfile` stats denormalized — recalculated on new best score only.
- Progress overwritten in place. Only `game_sessions` is append-only.
- Global data shared via `HandleInertiaRequests::share()`.

## Database

- New field: migration → `$fillable` → controller response array.
- Laravel migrations only. No raw SQL.
- All `user_id` foreign keys: `cascadeOnDelete`.
- Morph maps in `AppServiceProvider`: `'word' → WordModule`, `'paragraph' → ParagraphModule`.

## Testing

- `RefreshDatabase` trait — all tests in transactions.
- SQLite in-memory — no MySQL-specific features in tests.
- Mail driver: `array`.
- Run both gates before commit: `composer run test` (PHP) and `npm run test` (vitest).

## Inertia

- Pages: `resources/js/Pages/{Student,Teacher}/`. Hooks: `resources/js/hooks/`. Components: `resources/js/Components/`.
- Form submissions: `router.post` / `router.put`. JSON endpoints (mastery): axios + `noContent()`.

## Reporting

- Deadline stored in `settings` table.
- Before deadline: checkboxes disabled, Send locked, deadline save locked; student gameplay open.
- After deadline: all enabled; student gameplay is practice — progress POSTs advance only the level-unlock status, scores/badges/points frozen (see CAVEATS.md BF7).
- Emails queued, not synchronous.

## Student Deletion

- One `$user->delete()` cascade-removes all related records.
- Irreversible — no soft deletes.
