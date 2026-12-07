# Gamification

> Version 1.3

## XP & Points

- Points per module: word smashes in Read and Speak modes.
- Accumulated on `StudentProfile.points`.
- Updated only on new best score (not overwritten by retries).

## Levels

| Field | Track |
|---|---|
| `read_level` | Word module progression |
| `speak_level` | Paragraph module progression |

Sequential — must complete level N for N+1. 10 levels each (levels 1–10 are real
content; `level = 0` is the tutorial module). New students are created at
`read_level = 0` / `speak_level = 0` (the tutorial level) via
`TeacherController::persistStudent()`. Completing the tutorial module in a mode
advances that track to `1` through `ProgressService` (the tutorial module is the
only level-0 module, so the bump is `0 + 1 = 1`).

## Tutorial Isolation

Tutorial play (`is_tutorial=true` modules) is isolated from real game tracking:
- No points awarded — excluded from `StudentProfile.points` sum
- No accuracy/status recalculation on `students` table
- No `GameSession` logged
- No leaderboard impact
- Only "Tutorial Complete" badge can be earned (not gameplay badges)
- On completion the badge flashes via `BadgeUnlockModal`; dismissing it shows a congratulations `AvatarSpeechBubble` on the Dashboard (gated by the `tutorial-complete` flash badge)

## Badges

| Type | Trigger | Service |
|---|---|---|
| Onboarding | Complete tutorial / set avatar | `awardOnboardingBadge()` |
| Gameplay | Points / streak / accuracy thresholds | `checkGameplayBadges()` |

Badges defined in `badges` table (`metric`, `threshold_score` — `operator` dropped 2026-09-02, always `>=`). Unlock once per student via `student_badges` pivot. Streak/accuracy are tiered — only the highest threshold per metric is awarded per game (prevents 10/10 6-badge burst; `first-steps` + `word-master` still stack as different thresholds of same metric are progressive).

### Teacher Badges Page

The `/teacher/badges` page provides class-wide badge analytics. It first runs
`BadgeService::checkAllEligibleBadges()` for every student (idempotent catch-up), so
badges earned while a student was logged out still count. Props passed from `TeacherController::badges()`: `badges` (catalog with `earned_count`), `topEarners` (students with `badge_count` + `last_earned_at`), `totalStudents`, `totalBadges`, `totalEarned`, `mostEarnedBadge`, `sections`.

`mostEarnedBadge` only returns a badge if `earned_count >= 2`. If no badge reaches the 2-student threshold, it is `null` and the summary card displays `"N/A"`.

- **Summary cards**: total badges defined, total earned, most earned badge, students with zero badges (computed client-side from `topEarners`, not a separate controller query)
- **Badge catalog**: grid of all 11 badges with earn counts and percentage rates
- **Top earners table**: students ranked by badge count, with section filter and name search

### Full Badge Catalog

| Badge | Slug | Mode | Category | Metric | Threshold | Requirement |
|---|---|---|---|---|---|---|
| First Steps | `first-steps` | shared | Points | `total_points` | 5 | Reach 5 accumulated player points |
| Word Master | `word-master` | shared | Points | `total_points` | 50 | Reach 50 accumulated player points |
| Halfway Hero | `halfway-hero` | word | Completion | `word_completion` | 50 | Complete 50% of Word Blast |
| Story Explorer | `story-explorer` | paragraph | Completion | `paragraph_completion` | 50 | Complete 50% of Story Quest |
| Story Master | `story-master` | paragraph | Completion | `paragraph_completion` | 100 | Complete 100% of Story Quest |
| Word Blast Finisher | `word-blast-finisher` | word | Completion | `word_completion` | 100 | Complete 100% of Word Blast |
| Sentence Star | `sentence-star` | paragraph | Sentence | `best_sentence` | 4 | Get 4 correct in a single sentence |
| On Fire | `on-fire` | word | Streak | `streak` | 3 | Get 3 correct in a row (Word Blast sessions only) |
| Blazing Streak | `blazing-streak` | word | Streak | `streak` | 5 | Get 5 correct in a row (Word Blast sessions only) |
| Unstoppable | `unstoppable` | word | Streak | `streak` | 7 | Get 7 correct in a row (Word Blast sessions only) |
| Story Streak | `story-streak` | paragraph | Streak | `story_streak` | 3 | Get 3 correct words in a row while reading a story |
| Story Streaker | `story-streaker` | paragraph | Streak | `story_streak` | 5 | Get 5 correct words in a row while reading a story |
| Story Legend | `story-legend` | paragraph | Streak | `story_streak` | 7 | Get 7 correct words in a row while reading a story |
| Clear Speaker | `clear-speaker` | shared | Accuracy | `accuracy` | 80 | Get 80% accuracy in a single game (either mode) |
| Perfect Round | `perfect-round` | shared | Accuracy | `accuracy` | 100 | Get 100% accuracy in a single game (either mode) |
| Tutorial Complete | `tutorial-complete` | shared | Onboarding | `action` | — | Finish both tutorial modes |
| Profile Pioneer | `profile-pioneer` | shared | Onboarding | `action` | — | Set your profile avatar |

Mode lives in the `badges.mode` column (seed truth; `Badges.jsx` sections group by it). During tutorial the Badges page shows only the two onboarding badges (server-side filter; award-side was already isolated).

**The two streak ladders are separate metrics, not one shared one.** `streak` reads `module_type=word` sessions, `story_streak` reads `module_type=paragraph` — both via `BadgeService::bestSessionMetric($user, $column, $type)`. The isolation is the SQL `where()`, **not** a zeroed value: a 9-streak in Story Quest cannot award `Unstoppable`, and a 9-streak in Word Blast cannot award `Story Legend`, no matter how long either streak runs. Both ladders are simultaneously true.

**Do not reintroduce the forced-zero.** `StudentController::finishRound` used to write `streak = 0` for every paragraph round on the belief that Story Quest had no streak mechanic. It has one (`useStoryQuestEngine` `maxStreakRef`, which the header chip and shake tiers have driven for a while), so the zero silently discarded each round's peak. The clamp `min($request->streak, $wordsSmashed + 1)` now applies to **both** modes — the client is still never trusted.

Both ladders are capped by the curriculum: word 3/5/7 (10-word modules) and story 3/5/7 (the 7-word final paragraph). Sentence Star is 4 because the longest sentence is 4 words. `BadgeThresholdReachabilityTest` fails if a future content edit pushes a threshold above what the content can produce. The client's story shake tiers remain `>=2`/`>=5`/`>=8` — the intense tier is a feel signal, not a badge threshold.

**The header chip and the badge read the same value.** A streak's *display* and its *award* come from one source — the peak (`maxStreakRef` in SQ, `maxStreakRef` in core). Both mode engines hold the end-of-round chip off the peak, never off the running streak: a round that ran an 8-streak and then missed its last word resets the running streak to 0, so reading it would show "WARM!" for the one round that just earned a streak badge. `resetStreak()` must never clear the peak — that is what makes it a peak.

**SQ's resume is peak-only, and that asymmetry is deliberate.** Word Blast round-trips both `currentStreak` and `maxStreak` because core owns that streak and needs it to resume the header chip mid-round. SQ's streak lives in refs that cannot be seeded from a resume record the way `useState` can, and core reads neither for SQ — so it writes `currentStreak: 0` and the real peak in `maxStreak`. Nothing is lost: the peak is the only value the badge consumes. The cost is that SQ's header chip resumes at "no streak" rather than mid-shake. Restore the running streak only if that chip is worth re-seeding two refs.

**Never bind SQ's peak to core's streak.** `useStoryQuestEngine` returns `maxStreak: core.maxStreak` deliberately, even though its own `maxStreakRef` holds the real number — core's ref is Word Blast's, and core restores it on resume. SQ's peak travels via `persistExtra` (which spreads after core's `streak:` key) instead. Binding the returned `maxStreak` to SQ's ref is the one edit that would silently merge the two meters; `tests/Unit/storyQuestStreak.test.js` locks it. Tutorial exclusion and the `is_deadline_hit` filter are inherited from `bestSessionMetric`, so neither ladder can be earned from onboarding or a post-deadline round.

The results page's **Next badge** card is scoped to the mode just played: `getBadgeProgress()` ships `mode` verbatim, and `GameResults.jsx` keeps only `word`/`shared` after a Word Blast round, `paragraph`/`shared` after a Story Quest round — so a Word Blast round never points at Story Explorer. `shared` (points, accuracy) is either-mode by catalog design. Action badges (`threshold = null`, `tutorial-complete`/`profile-pioneer`) are excluded — they have no progress bar to draw. **Filter on the client, not in `getBadgeProgress()`**: that payload also feeds the burst modal's `newBadges` (GameResults.jsx:60), and `checkGameplayBadges()` awards cross-mode badges — server-filtering would silently drop a just-earned badge out of the celebration grid. No matching badge = no card, which is the honest outcome.

### Module Completion Metrics

Two metrics replace the old single `total_points` approach for finisher badges. Rather than
checking a fixed point threshold against accumulated player points (which vary by module word count
and mix read + speak modes), these compute **what percentage of the curriculum the student has
mastered**, dynamically:

| Metric | Numerator (earned) | Denominator (total) | Method |
|---|---|---|---|
| `paragraph_completion` | `student_paragraph_progress.words_smashed` (all records) | Sum of `words_count` across all non-tutorial `paragraph_modules` (`withCount('words')`) | `BadgeService::calculateModuleCompletion($user, 'paragraph')` |
| `word_completion` | `student_word_progress.words_smashed` (all records) | Sum of `words_count` across all non-tutorial `word_modules` (`withCount('words')`) | `BadgeService::calculateModuleCompletion($user, 'word')` |

- Returns a **percentage** (0–100.00), rounded to 2 decimal places.
- Badge awards when value `>= 100` (student has smashed all available words).
- Tutorial modules (`is_tutorial=true`, `level=0`) are **excluded** from both numerator and denominator.
- No fixed threshold number — adapts automatically when modules are added/removed/reshuffled.

## Leaderboards

Available at `/student/leaderboards` and `/teacher/leaderboards`. **Best-score based** — retries don't overwrite higher existing scores.

### Teacher Leaderboards

The `/teacher/leaderboards` page shows class-wide rankings with three switchable metric tabs:

- **Points** — total accumulated student points (`students.points`)
- **Word Blast** — average word recognition accuracy (`students.wordBlastAcc`)
- **Story Quest** — average speaking/story accuracy (`students.storyQuestAcc`)

Each tab displays a full ranked list (all students) with section filter dropdown and name search. Top 3 ranked students receive medal indicators (gold/silver/bronze). Data fetched from `students` table joined with `users`, sorted by the selected metric. Props passed from `TeacherController::leaderboards()`: `leaderboard` (3 sorted arrays keyed by metric), `sections`.

## Status Categories

| Status | Meaning |
|---|---|
| Not Started | No activity |
| In Progress | Working through modules |
| At Risk | Behind expected pace |
| Needs Support | Low accuracy |
| On Track | Meeting expectations |

Computed by `ProgressService::recalculateStatus()`, which delegates to the shared static classifier `ProgressService::classify(float $wordBlastAcc, float $storyQuestAcc, bool $wordStarted, bool $storyStarted)` — the single source of truth for these thresholds. The teacher dashboard (`TeacherController::dashboardStats`) and `StudentSeeder` call the same method, and the dashboard payload uses the DB vocabulary (`support`, not a separate `needsSupport` key). The related **Final Average** metric (`round((wb+sq)/2,2)`) shares `classify`'s started guards via `ProgressService::finalAverage()` and the `StudentProfile::finalAverage` accessor — null until both skills started.

## Word Attempt Analytics

Per-word attempt tracking lives on `student_word_mastery` / `student_paragraph_mastery`
(`failed_attempts`, default 0) — storage stays per-word, reporting diverges. Deliberately kept distinct from module/student Status —
three concepts, never collapsed:

| Concept | Answers | Where |
|---|---|---|
| Status | How is the student performing overall? | `students.status` (accuracy-based) |
| Mastery | Has the student recognized this word/sentence at least once? | Word Blast: `student_word_mastery.status` per word (sticky); Story Quest: sentence `mastered` iff every word `mastered` else `training` (`ParagraphModule::buildLevels` derives `sentence_stats`) |
| Attempts | Which words/sentences required repeated attempts? | Word Blast: `student_word_mastery.failed_attempts` per word; Story Quest: `sentence.failed_attempts = sum(word.failed_attempts)` |

Semantics:

- Every unsuccessful attempt (wrong transcript **or** ASR timeout) increments
  `failed_attempts` while the word is still `training` (`StudentController::updateMastery`).
- First mastery **freezes** the counter forever — it reads as "unsuccessful attempts
  needed to master"; replays can never move it (same sticky guard).
- The threshold lives server-side as `ReportService::NEEDS_ATTENTION_ATTEMPTS = 3`
  (single source of truth, no DB storage); the teacher UI receives it via the
  `teacher.attention_threshold` shared prop (`HandleInertiaRequests`, JSX falls
  back to 3):
  - `training` + ≥3 → **Needs Attention** (unresolved struggle — act)
  - `mastered` + ≥3 → **Recovered** (was difficult, overcome — history only)
  - else → no flag rendered (Normal is the absence of a flag, not a label)
- Surfaced in the Word Analysis tables on `Teacher/StudentDetails.jsx`: Word Blast via `word_stats` (`aggregateZoneRows` now direct, no dedup — 10 unique words/level, YAGNI), Story Quest via `sentence_stats`, now **per word**: the verdict comes from each word's own `status`/`failed_attempts`, the sentence `failed_attempts` sum is display-only, and duplicate texts inside a sentence are merged. Unseen words still show at 0 at sentence level only. Email ↔ StudentDetails parity locked by `ReportTest::test_email_payload_matches_student_details_view_data` (now sentence-aware for Story Quest).
- Story Quest no longer merges duplicate word texts — sentences are unique (`The game will start. Now we play.` vs `A frog can swim. Milo sees a crab.`); the old per-word dedup (`aggregateWordStats` `normalizeWord` `BF25`) was Word Blast legacy and has been removed (now direct `word_stats` iteration).
- Also surfaced in parent emails: the Training Zones group training words/sentences into
  **Still Practicing** (< threshold) and **Needs More Practice** (≥ threshold,
  amber, "Not yet mastered") with `N recorded attempt(s)` (Story Quest `N=sum(word)` ) metas — counts framed
  as recorded history, not recommended repetitions. Recovered stays teacher-only;
  email ↔ StudentDetails parity locked by
  `ReportTest::test_email_payload_matches_student_details_view_data`.

## Student Deletion

Deleting a student (Teacher → Students → Delete) cascade-removes all related records: progress, mastery, game sessions, badges, and profile. Irreversible.
