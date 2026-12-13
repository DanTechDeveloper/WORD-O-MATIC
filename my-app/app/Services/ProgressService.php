<?php

namespace App\Services;

use App\Models\ParagraphModule;
use App\Models\StudentParagraphProgress;
use App\Models\StudentProfile;
use App\Models\StudentWordProgress;
use App\Models\WordModule;
use Illuminate\Support\Facades\DB;

class ProgressService
{
    public function updateWordProgress(?StudentProfile $student, WordModule $module, int $wordsSmashed, int $wordsProcessed, float $accuracy, bool $isTutorial = false, ?int $totalWords = null): void
    {
        $this->updateModuleProgress($student, $module, $wordsSmashed, $wordsProcessed, $accuracy,
            StudentWordProgress::class, 'word_module_id',
            WordModule::class,
            'wordBlastAcc', 'read_level', 'read_progress',
            isTutorial: $isTutorial,
            totalWords: $totalWords,
        );
    }

    public function updateParagraphProgress(?StudentProfile $student, ParagraphModule $module, int $wordsSmashed, int $wordsProcessed, float $accuracy, bool $isTutorial = false, ?int $totalWords = null): void
    {
        $this->updateModuleProgress($student, $module, $wordsSmashed, $wordsProcessed, $accuracy,
            StudentParagraphProgress::class, 'paragraph_module_id',
            ParagraphModule::class,
            'storyQuestAcc', 'speak_level', 'speak_progress',
            isTutorial: $isTutorial,
            totalWords: $totalWords,
        );
    }

    public function recordWordPracticeUnlock(?StudentProfile $student, WordModule $module, int $wordsProcessed, ?int $totalWords = null): void
    {
        $this->recordPracticeUnlock($student, $module, $wordsProcessed,
            StudentWordProgress::class, 'word_module_id', totalWords: $totalWords);
    }

    public function recordParagraphPracticeUnlock(?StudentProfile $student, ParagraphModule $module, int $wordsProcessed, ?int $totalWords = null): void
    {
        $this->recordPracticeUnlock($student, $module, $wordsProcessed,
            StudentParagraphProgress::class, 'paragraph_module_id', totalWords: $totalWords);
    }

    // Past-deadline practice unlock: status-only write so the LevelService
    // chain (completed/in_progress → next unlocks) keeps moving while every
    // scored surface (words_smashed, accuracy, students denorm, sessions,
    // badges) stays frozen. Sticky: never regresses a completed row.
    private function recordPracticeUnlock(
        ?StudentProfile $student,
        WordModule|ParagraphModule $module,
        int $wordsProcessed,
        string $progressClass,
        string $moduleKey,
        ?int $totalWords = null,
    ): void {
        if (! $student) {
            return;
        }
        DB::transaction(function () use (
            $student, $module, $wordsProcessed, $progressClass, $moduleKey, $totalWords,
        ) {
            StudentProfile::where('id', $student->id)->lockForUpdate()->first();

            $wordsProcessed = max(0, $wordsProcessed);
            $totalWords ??= $module->words()->count();

            $progress = $progressClass::firstOrNew([
                'user_id' => $student->user_id,
                $moduleKey => $module->id,
            ]);

            if (! $progress->exists) {
                $progress->words_smashed = 0;
                $progress->accuracy = 0;
            }

            $progress->status = ($progress->status === 'completed' || ($totalWords > 0 && $wordsProcessed >= $totalWords))
                ? 'completed'
                : 'in_progress';
            $progress->save();
        });
    }

    private function updateModuleProgress(
        ?StudentProfile $student,
        WordModule|ParagraphModule $module,
        int $wordsSmashed,
        int $wordsProcessed,
        float $accuracy,
        string $progressClass,
        string $moduleKey,
        string $moduleClass,
        string $accColumn,
        string $levelColumn,
        string $progressColumn,
        bool $isTutorial = false,
        ?int $totalWords = null,
    ): void {
        if (! $student) {
            return;
        }
        DB::transaction(function () use (
            $student, $module, $wordsSmashed, $wordsProcessed, $accuracy,
            $progressClass, $moduleKey, $moduleClass,
            $accColumn, $levelColumn, $progressColumn, $isTutorial,
        ) {
            StudentProfile::where('id', $student->id)->lockForUpdate()->first();

            $wordsProcessed = max(0, $wordsProcessed);
            $wordsSmashed = max(0, min($wordsSmashed, $wordsProcessed));
            $accuracy = (int) round(max(0, min(100, (float) $accuracy)));

            $progress = $progressClass::firstOrNew([
                'user_id' => $student->user_id,
                $moduleKey => $module->id,
            ]);

            $previousBest = $progress->exists ? $progress->words_smashed : 0;

            $isNewBest = ! $progress->exists || $wordsSmashed > $progress->words_smashed;

            if ($isNewBest) {
                $progress->words_smashed = $wordsSmashed;
                $progress->accuracy = $accuracy;
            }

            $totalWords ??= $module->words()->count();
            // Status is sticky: a worse replay must not regress a completed module,
            // since LevelsPage now allows replaying completed levels (regression guard).
            $progress->status = ($progress->status === 'completed' || ($totalWords > 0 && $wordsProcessed >= $totalWords))
                ? 'completed'
                : 'in_progress';
            $progress->save();

            // Tutorial plays never count toward accuracy/points/status, but they
            // still advance the student out of level 0 (0 -> 1) so the tutorial
            // is reflected as the starting level (mirrors CurriculumSeeder's
            // level-0 tutorial module). Non-tutorial behavior is unchanged below.
            if (! $isTutorial && $isNewBest) {
                $avgAccuracy = $this->scopedToTeacher(
                    $progressClass::where('user_id', $student->user_id),
                    $moduleClass === WordModule::class ? 'wordModule' : 'paragraphModule',
                    $student->teacher_id
                )->avg('accuracy');

                // A tutorial replay as the very first play leaves no non-tutorial
                // rows to average — keep the stored accuracy instead of crashing
                // on round(null).
                if ($avgAccuracy !== null) {
                    $student->update([$accColumn => (int) round($avgAccuracy)]);
                }
                $this->recalculateStatus($student);
            }

       
            // Tutorial modules advance the student out of level 0; a flagged
            // tutorial replay on a non-tutorial module must not (BF24).
            if ($progress->status === 'completed' && $module->level >= $student->{$levelColumn} && (! $isTutorial || $module->is_tutorial)) {
              
                $nextLevel = min(10, $module->level + 1);
                // Teacher-scoped sums (own-teacher, non-tutorial rows only) so
                // denorm points/count match the LevelService-based dashboard.
                // Without this, cross-teacher rows and tutorial replays inflate
                // students.points while the dashboard stays flat — silent drift.
                $student->update([
                    $levelColumn => $nextLevel,
                    $progressColumn => $this->scopedToTeacher(
                        $progressClass::where('user_id', $student->user_id)->where('status', 'completed'),
                        $moduleClass === WordModule::class ? 'wordModule' : 'paragraphModule',
                        $student->teacher_id
                    )->count(),
                    'points' => $this->scopedToTeacher(
                        StudentWordProgress::where('user_id', $student->user_id), 'wordModule', $student->teacher_id
                    )->sum('words_smashed') +
                        $this->scopedToTeacher(
                            StudentParagraphProgress::where('user_id', $student->user_id), 'paragraphModule', $student->teacher_id
                        )->sum('words_smashed'),
                ]);
            } elseif ($isNewBest && ! $module->is_tutorial) {
                // Same rule for the delta path: an unflagged tutorial replay must
                // not award points the dashboard will never show.
                $delta = max(0, $wordsSmashed - $previousBest);
                if ($delta > 0) {
                    $student->increment('points', $delta);
                }
            }
        });
    }

    // Single source of truth for student risk status. Callers must pass floats
    // plus whether each skill has any non-tutorial progress rows. A 0.00 accuracy
    // is ambiguous (never played vs played and scored zero), so "started" is
    // decided by progress-row existence, never by the accuracy value alone.
    // DECIMAL columns still come back as strings ("0.00" is truthy in PHP), which
    // is why the accuracies are cast to float by every caller.
    public static function classify(
        float $wordBlastAcc,
        float $storyQuestAcc,
        bool $wordStarted,
        bool $storyStarted,
    ): string {
        if (! $wordStarted && ! $storyStarted) {
            return 'notStarted';
        }

        if (! $wordStarted || ! $storyStarted || $wordBlastAcc == 0 || $storyQuestAcc == 0) {
            return 'in_progress';
        }

        $avg = ($wordBlastAcc + $storyQuestAcc) / 2;

        return $avg >= 80 ? 'onTrack' : ($avg >= 60 ? 'support' : 'atRisk');
    }

    // SOT for numeric Final Average — same guards as classify(), null until both
    // skills have a real started signal (otherwise (80+0)/2=40 would mislead).
    // Whole number per DepEd (DO 8 s.2015 Table 8): Final Grade & General Average
    // are reported as whole numbers, 0.5 rounds up.
    public static function finalAverage(
        float $wordBlastAcc,
        float $storyQuestAcc,
        bool $wordStarted,
        bool $storyStarted,
    ): ?int {
        if (! $wordStarted && ! $storyStarted) {
            return null;
        }
        if (! $wordStarted || ! $storyStarted || $wordBlastAcc == 0 || $storyQuestAcc == 0) {
            return null;
        }
        return (int) round(($wordBlastAcc + $storyQuestAcc) / 2);
    }

    // SOT for "which module/level is the hardest" — the ONE ranking rule behind
    // the class-wide Dashboard cards.
    //
    // So callers only SUM and hand over [level_num => [title, attempts]];
    // every decision that could drift lives here: the zero guard, the label
    // format, the tiebreak, and the return shape. Callers: the SQL adapters
    // (StudentWordMastery::hardestModule) / StudentParagraphMastery::hardestModule.
    //
    // 1. `attempts` is REQUIRED as input, not decoration. The SQL adapters
    //    happen to pass one already-sorted row (ORDER BY … LIMIT 1), but this
    //    rule is written to rank a set, so a caller that cannot pre-sort still
    //    gets the right answer.
    // 2. Zeros never win. A class or student with no current struggle sums to 0
    //    on every level, and "hardest module: 0 failures" is a lie. Returns null,
    //    which every consumer already renders as N/A / an empty cell.
    // 3. The label is built HERE from the parts, so no adapter can CONCAT its own
    //    and disagree on format.
    // 4. Strict > on ties — first level wins, so the same input always yields the
    //    same answer. Callers pass levels in level order.
    // 5. The COUNT IS NOT RETURNED, deliberately. It ranks, then is discarded.
    //    The export prints the per-item attempts right beside this — "Top
    //    Struggle" (WB: CAT ×4) and the "Words Needing Practice" sheet name each
    //    word and its count — so printing "Level 3: Phonics (12)" next to those
    //    repeats the same information one level up; the answer is just WHICH
    //    module. The Dashboard cards show the label alone. The number stays an
    //    input, where it does its job, and never reaches a payload.
    //
    // Reads nothing from the DB, like classify()/finalAverage() above — it is a
    // pure derived-metric rule, not a progress write.
    public static function hardestFrom(array $attemptsByLevel): ?array
    {
        $best = null;
        // Local, not $best['attempts'] — the count is deliberately absent from
        // the returned shape, so the tiebreak cannot read it back off there.
        $bestAttempts = 0;

        foreach ($attemptsByLevel as $levelNum => $entry) {
            $attempts = (int) ($entry['attempts'] ?? 0);

            if ($attempts <= 0) {
                continue;
            }

            if ($best !== null && $attempts <= $bestAttempts) {
                continue;
            }

            $bestAttempts = $attempts;
            $best = [
                'level' => "Level {$levelNum}: ".(string) ($entry['title'] ?? ''),
                'level_num' => $levelNum,
            ];
        }

        return $best;
    }

    // Restricts a progress query to the student's own teacher's non-tutorial
    // modules (null-owner fallback for legacy unowned students), mirroring
    // LevelService/BadgeService scoping. Replaces global tutorialId() exclusion,
    // which only ever excluded the first tutorial module in the DB.
    private function scopedToTeacher(mixed $query, string $relation, ?int $teacherId): mixed
    {
        return $query->whereHas($relation, function ($m) use ($teacherId) {
            $m->where('is_tutorial', false);
            $teacherId
                ? $m->where('teacher_id', $teacherId)
                : $m->whereNull('teacher_id');
        });
    }

    private function recalculateStatus(StudentProfile $student): void
    {
        $fresh = $student->fresh();

        // "Started" = the skill has a real (non-empty) best score. A 0% play still
        // counts (progress row with words_processed > 0); an empty-module play does
        // not. Accuracy > 0 alone also counts, covering direct column sets. This is
        // what fixes the both-zero collision without regressing empty-module plays.
        $hasWordProgress = (float) $fresh->wordBlastAcc > 0
            || $this->scopedToTeacher(
                StudentWordProgress::where('user_id', $fresh->user_id), 'wordModule', $fresh->teacher_id
            )->whereHas('wordModule', fn ($m) => $m->has('words'))
                ->exists();

        $hasParagraphProgress = (float) $fresh->storyQuestAcc > 0
            || $this->scopedToTeacher(
                StudentParagraphProgress::where('user_id', $fresh->user_id), 'paragraphModule', $fresh->teacher_id
            )->whereHas('paragraphModule', fn ($m) => $m->has('words'))
                ->exists();

        $status = self::classify(
            (float) $fresh->wordBlastAcc,
            (float) $fresh->storyQuestAcc,
            $hasWordProgress,
            $hasParagraphProgress,
        );

        if ($fresh->status !== $status) {
            $student->update(['status' => $status]);
        }
    }
}
