# Database

> Version 1.9

All migrations in `database/migrations/`. No raw SQL. All foreign keys on `user_id` use `cascadeOnDelete`.

## Tables

### Users & Auth

| Table | Key Fields | Notes |
|---|---|---|
| `users` | `id, student_id, name, email, password, pin, role` | role = teacher/student. `email` nullable; unique index pending via `2026_12_07_220433_add_unique_index_to_users_email.php` (migration exists, not applied by this change). `username` dropped (`2026_12_07_000003`). PIN is bcrypt-only (`pin`, unique per student, `pin_plain` dropped 2026-08-10) and reset-only — never readable back |
| `password_reset_tokens` | `email (PK), token, created_at` | Laravel teacher password-reset tokens (`2026_12_07_000002`) |
| `sessions` | Laravel session storage | |

### Student Data

| Table | Key Fields | Notes |
|---|---|---|
| `students` | `user_id, teacher_id, points, read_progress, avatar, speak_progress, status, wordBlastAcc, storyQuestAcc, read_level, speak_level, section, gender, parent_email, tutorial_completed_at, tutorial_skipped_at, report_sent_at` | Denormalized stats, best-score-only updates. `teacher_id` FK users (nullable, indexed) scopes ownership (`2026_12_07_000001`). `status` (values `notStarted`/`in_progress`/`support`/`atRisk`/`onTrack`) is a stored **read-SOT**, written only by `ProgressService::recalculateStatus()` via `classify()` — read paths never re-derive it. `tutorial_skipped_at` is set by `skipTutorial()` (refused once `tutorial_completed_at` exists) and gates the badge red dot. `report_sent_at` set when parent report email is queued. Cascade on `user_id`. (`words_smashed` dropped 2026-06-29). **Indexes** `students_status_section_index (status,section)` + `students_points_index (points)` added `06b648f` for `Teacher students` filter/sort (`sfo` 70ms). |
| `student_word_progress` | `user_id, word_module_id, status, words_smashed, accuracy` | Overwritten on best score. Cascade. |
| `student_paragraph_progress` | `user_id, paragraph_module_id, status, words_smashed, accuracy` | Overwritten on best score. Cascade. |
| `student_word_mastery` | `user_id, word_id, status` | Per-word mastery toggle. Word Blast stays word-based (10 unique words/level, no dedup). Cascade. |
| `student_paragraph_mastery` | `user_id, paragraph_word_id, status` | Per-word storage, sentence-based reporting — `ParagraphModule::buildLevels` derives `sentence_stats{ sentence, mastery=sum(all words mastered ? mastered:training), failed_attempts=sum(word)}` via `sentencesFromContent` (no `paragraph_sentences` table). Display via `utils/masteryLabels.js` `attemptsShown` (`mastered ? failed+1 : failed`) so `0` failures shows `1` when encountered. Cascade. |
| `student_badges` | `user_id, badge_id, earned_at, progress, status, unlocked_session_id` | Pivot with progress. Cascade. **Index** `student_badges_user_badge_index (user_id,badge_id)` added `06b648f`. |

### Modules

| Table | Key Fields | Notes |
|---|---|---|
| `word_modules` | `id, teacher_id, level, title, is_tutorial` | Per-teacher curriculum (`teacher_id` FK users, nullable; unique `(teacher_id,level)`, `2026_12_07_000001`). 11 modules (10 real + 1 tutorial). (`total_points`/`paragraph_modules.total_score` dropped 2026-06-28) |
| `words` | `id, word_module_id, word, position` | 10 words per module (5 for tutorial). `position` for teacher ordering, gameplay uses `inRandomOrder()`. (`points` dropped 2026-07-09) |
| `paragraph_modules` | `id, teacher_id, level, title, content, is_tutorial` | Per-teacher curriculum (`teacher_id` FK users, nullable; unique `(teacher_id,level)`). `content` is 2 short sentences ×3-5w (61 total words, was paragraph prose) — split by `sentencesFromContent` `(?<=[.!?])\s+`. |
| `paragraph_words` | `id, paragraph_module_id, word, position` | Words extracted via `preg_split \s+` (61 total, short seed). `position` 1..n drives `sentence_stats` slice. |

### Game Sessions (Append-Only)

| Table | Key Fields | Notes |
|---|---|---|
| `game_sessions` | `id, user_id, module_id, module_type, score, accuracy, streak, sentence_scores, is_deadline_hit, created_at` | Append-only. `module_id`/`module_type` are plain columns — no Eloquent relation (the morph map / `MorphTo` was removed 2026-08-13). Cascade on `user_id`. `is_deadline_hit` (boolean, default false) is a **legacy** flag: the old freeze model wrote it TRUE for post-deadline rounds; current practice rounds write no row at all. Flagged historical rows stay permanently excluded from badge/streak/accuracy metrics even if the deadline is later cleared. `sentence_scores` (JSON nullable) holds Story Quest per-sentence counts of correct words (`[3,4]`, sum === `score` validated, `NULL` for Word Blast), bucketed once at the end of the round from the client's verdict map — the Sentence Star badge reads it (`BadgeService::calculateBestSentence`), it is never recalculated, and the gameplay flow itself has NO sentence steps. `streak` holds a real value for BOTH modes (Story Quest tracks consecutive correct words; it used to be forced to 0, which discarded the round's peak) and is clamped to `words_smashed + 1` on write. It is read by two badge metrics that are scoped apart by `module_type` — `streak` reads word sessions, `story_streak` reads paragraph sessions (`BadgeService::bestSessionMetric`) — so a row's mode, not its value, decides which ladder it can move. |

### Badges & Practice

| Table | Key Fields | Notes |
|---|---|---|
| `badges` | `id, name, slug, description, icon, metric, threshold_score` | Pre-seeded (11 badges). `metric` ∈ {`total_points`, `paragraph_completion`, `word_completion`, `streak`, `story_streak`, `best_sentence`, `accuracy`, `action`} (`story_streak`/`best_sentence` read paragraph sessions only). `paragraph_completion`/`word_completion` award at `threshold_score=100` = 100% curriculum completion. `operator`/`requirement` dropped 2026-09-02 (was always `>=`, `requirement` never rendered). |

### Settings

| Table | Key Fields | Notes |
|---|---|---|
| `settings` | `id, teacher_id, key, value` | Per-teacher key-value (`teacher_id` FK users, nullable; unique `(teacher_id,key)`, `2026_12_07_000001`) — e.g. report deadlines |

## Morph Map

In `AppServiceProvider::boot()`:
- `'word' → WordModule`
- `'paragraph' → ParagraphModule`

## Cascade Delete Chain

```
User deleted → students cascade
             → game_sessions cascade
             → student_word_progress cascade
             → student_paragraph_progress cascade
             → student_word_mastery cascade
             → student_paragraph_mastery cascade
             → student_badges cascade
```

No orphan records. One `$user->delete()` cleans everything.

## Derived metrics (not columns)

`finalAverage` is **not stored** — it is an appended `StudentProfile` accessor
computing `round((wordBlastAcc + storyQuestAcc) / 2, 2)`, returning `null` until both
skills have a **started** signal (`accuracy > 0` OR a progress row on a non-empty
module — BF26; a one-sided `(80+0)/2=40` never renders). It mirrors
`ProgressService::finalAverage()` (the logical SOT, `app/Services/ProgressService.php`).

## Prod Notes

- **Aiven MySQL 8.4 `sfo` (San Francisco)** — `1 CPU / 1GB RAM / 1GB storage` free, `CA` `my-app/ca.pem` (`5cf09a70` 2026-2036), `ssl-mode=REQUIRED`, `MYSQL_ATTR_SSL_CA=/app/ca.pem`, `CACHE_STORE=array` (YAGNI for 100 rows, was `database` `5b38537`), `SESSION_DRIVER=cookie` (0 session queries), `QUEUE_CONNECTION=sync` (no worker on Vercel Hobby).
- **Indexes** `06b648f` live on `sfo` and local `word-o-matic` (`43ms local, 1s sfo`).
