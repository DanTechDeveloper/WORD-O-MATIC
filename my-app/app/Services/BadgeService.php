<?php

namespace App\Services;

use App\Models\Badges;
use App\Models\GameSession;
use App\Models\ParagraphModule;
use App\Models\StudentParagraphProgress;
use App\Models\StudentWordProgress;
use App\Models\User;
use App\Models\WordModule;
use Illuminate\Support\Facades\DB;

class BadgeService
{
    public function __construct(private ?ReportService $reportService = null)
    {
    }

    private function cutoff(?int $teacherId): ?string
    {
        return ($this->reportService ?? app(ReportService::class))->cutoff($teacherId);
    }
    // ponytail: finishRound-only — badges are 11 static rows, cache per request (was 2 queries per round)
    private static ?\Illuminate\Support\Collection $allBadgesCache = null;

    private function allBadges(): \Illuminate\Support\Collection
    {
        // ponytail: RefreshDatabase truncates/re-seeds between tests — bypass cache there
        if (app()->runningUnitTests()) {
            return \App\Models\Badges::all();
        }
        if (self::$allBadgesCache !== null) {
            return self::$allBadgesCache;
        }
        return self::$allBadgesCache = \App\Models\Badges::all();
    }
    // Best streak/accuracy counts only non-deadline-hit sessions, so a post-deadline
    // round can't inflate badge progress — even if the deadline is later cleared
    // (doc: CAVEATS BF7/BF10). The flag is baked in at log time, so this is sticky.
    // ponytail: tutorial sessions excluded — streak/ON FIRE must not leak from onboarding (BadgesSeeder 19-21)
    //
    // $type scopes the metric to ONE mode. `streak` reads word sessions and
    // `story_streak` reads paragraph sessions — two separate meters, both true at
    // once. The isolation is the SQL where(), NOT a zeroed value: a Word Blast
    // round cannot move a Story Quest badge no matter how long its streak runs
    // (BadgeTest::test_streak_metrics_stay_scoped_per_mode locks both directions).
    private function bestSessionMetric(User $user, string $column, string $type = 'word'): int
    {
        $tutIds = array_filter([
            WordModule::tutorialId(),
            ParagraphModule::tutorialId(),
        ]);

        return (int) GameSession::where('user_id', $user->id)
            ->where('is_deadline_hit', false)
            ->when($tutIds, fn ($q) => $q->whereNotIn('module_id', $tutIds))
            ->where('module_type', $type)
            ->max($column) ?? 0;
    }

    // ponytail: Sentence Star metric — best single-sentence score across real
    // paragraph rounds. Null/empty arrays contribute nothing; tutorial and
    // deadline-hit sessions excluded like every other session metric.
    public function calculateBestSentence(User $user): int
    {
        // ponytail: request-scoped memo (request attributes, NOT a static prop —
        // statics survive across requests in FrankenPHP workers and would go stale).
        // Safe: the only session writer is finishRound, and every read here runs
        // after its logSession within the same request — no mid-request writer.
        $memoKey = "best_sentence.{$user->id}";
        $request = request();
        if ($request->attributes->has($memoKey)) {
            return (int) $request->attributes->get($memoKey);
        }

        $tutParaId = ParagraphModule::tutorialId();

        $best = GameSession::where('user_id', $user->id)
            ->where('module_type', 'paragraph')
            ->where('is_deadline_hit', false)
            ->when($tutParaId, fn ($q) => $q->where('module_id', '!=', $tutParaId))
            ->get(['sentence_scores'])
            ->flatMap(fn ($s) => (array) ($s->sentence_scores ?? []))
            ->map(fn ($v) => (int) $v)
            ->max();

        $best = (int) ($best ?? 0);
        $request->attributes->set($memoKey, $best);

        return $best;
    }
    public function awardOnboardingBadge(User $user, string $slug): ?array
    {
        if ($this->cutoff($user->student?->teacher_id)) {
            return null;
        }

        $badge = Badges::where('slug', $slug)->first();

        if (! $badge) {
            return null;
        }

        $changes = $user->badges()->syncWithoutDetaching([
            $badge->id => ['earned_at' => now(), 'status' => 'earned'],
        ]);

        if (empty($changes['attached'])) {
            return null;
        }

        return [
            'name' => $badge->name,
            'description' => $badge->description,
            'slug' => $badge->slug,
            'icon' => $badge->icon,
        ];
    }

    public function checkAllEligibleBadges(User $user): array
    {
        $student = $user->student;

        if (! $student) {
            return [];
        }

        if ($this->cutoff($student->teacher_id)) {
            return [];
        }

        $awarded = [];
        $earnedBadgeIds = $user->badges()->pluck('badges.id')->toArray();

        $actionBadges = [
            'profile-pioneer' => $student->avatar && ! in_array($student->avatar, ['/images/boy.svg', '/images/girl.svg']),
            // skipped users cannot claim until both tutorials replayed and skipped cleared
            'tutorial-complete' => ! is_null($student->tutorial_completed_at) && is_null($student->tutorial_skipped_at),
        ];

        foreach ($actionBadges as $slug => $satisfied) {
            if (! $satisfied) {
                continue;
            }

            $badge = Badges::where('slug', $slug)->whereNotIn('id', $earnedBadgeIds)->first();

            if (! $badge) {
                continue;
            }

            $user->badges()->syncWithoutDetaching([
                $badge->id => ['earned_at' => now(), 'status' => 'earned'],
            ]);

            $awarded[] = [
                'name' => $badge->name,
                'description' => $badge->description,
                'slug' => $badge->slug,
                'icon' => $badge->icon,
            ];
        }

        $earnedBadgeIds = $user->badges()->pluck('badges.id')->toArray();

        $badgesToCheck = $this->allBadges()
            ->whereNotIn('id', $earnedBadgeIds)
            ->whereIn('metric', ['total_points', 'streak', 'story_streak', 'accuracy', 'paragraph_completion', 'word_completion', 'best_sentence'])
            ->groupBy('metric');

        foreach ($badgesToCheck as $metric => $group) {
            $currentValue = match ($metric) {
                'total_points' => $student->points,
                'streak' => $this->bestSessionMetric($user, 'streak'),
                'story_streak' => $this->bestSessionMetric($user, 'streak', 'paragraph'),
                'accuracy' => max((float) $student->wordBlastAcc, (float) $student->storyQuestAcc),
                'paragraph_completion' => $this->calculateModuleCompletion($user, 'paragraph'),
                'word_completion' => $this->calculateModuleCompletion($user, 'word'),
                'best_sentence' => $this->calculateBestSentence($user),
                default => 0,
            };

            // ponytail: cumulative — award every threshold <= currentValue so 7/5 can't stay locked when 7/7 just earned
            foreach ($group->sortBy('threshold_score') as $badge) {
                if (! $this->meetsThreshold($currentValue, $badge->threshold_score)) {
                    continue;
                }
                $user->badges()->attach($badge->id, [
                    'earned_at' => now(),
                    'progress' => $currentValue,
                    'status' => 'earned',
                    'unlocked_session_id' => null,
                ]);
                $awarded[] = [
                    'name' => $badge->name,
                    'description' => $badge->description,
                    'slug' => $badge->slug,
                    'icon' => $badge->icon,
                ];
            }
        }

        return $awarded;
    }

    public function checkGameplayBadges(User $user, int $sessionId, float $accuracy): array
    {
        $student = $user->student;

        if (! $student) {
            return [];
        }

        if ($this->cutoff($student->teacher_id)) {
            return [];
        }

        $earnedBadgeIds = $user->badges()->pluck('badges.id')->toArray();

        $badgesToCheck = $this->allBadges()
            ->whereNotIn('id', $earnedBadgeIds)
            ->whereIn('metric', ['total_points', 'streak', 'story_streak', 'accuracy', 'paragraph_completion', 'word_completion', 'best_sentence']);

        if ($badgesToCheck->isEmpty()) {
            return [];
        }

        $awarded = [];
        $grouped = $badgesToCheck->groupBy('metric');

        foreach ($grouped as $metric => $group) {
            $currentValue = match ($metric) {
                'total_points' => $student->points,
                'streak' => $this->bestSessionMetric($user, 'streak'),
                'story_streak' => $this->bestSessionMetric($user, 'streak', 'paragraph'),
                'accuracy' => $accuracy,
                'paragraph_completion' => $this->calculateModuleCompletion($user, 'paragraph'),
                'word_completion' => $this->calculateModuleCompletion($user, 'word'),
                'best_sentence' => $this->calculateBestSentence($user),
                default => 0,
            };

            // ponytail: cumulative — same as checkAllEligibleBadges, prevents 7/5 locked sibling
            foreach ($group->sortBy('threshold_score') as $badge) {
                if (! $this->meetsThreshold($currentValue, $badge->threshold_score)) {
                    continue;
                }
                $user->badges()->attach($badge->id, [
                    'earned_at' => now(),
                    'progress' => $currentValue,
                    'status' => 'earned',
                    'unlocked_session_id' => $sessionId,
                ]);
                $awarded[] = $badge;
            }
        }

        return $awarded;
    }

    public function getBadgeProgress(User $user, GameSession $session): array
    {
        $student = $user->student;
        $earnedBadgeIds = $user->badges()->pluck('badges.id')->toArray();

        $badges = Badges::whereIn('metric', ['total_points', 'streak', 'story_streak', 'accuracy', 'paragraph_completion', 'word_completion', 'best_sentence', 'action'])->get();

        // ponytail: compute once per metric, not per badge — was re-running
        // the full curriculum build / session scan for every badge sharing
        // a metric. Loop below keeps original badge order for the UI.
        $values = [];
        foreach ($badges->groupBy('metric') as $metric => $group) {
            $values[$metric] = match ($metric) {
                'total_points' => $student ? $student->points : 0,
                'streak' => $this->bestSessionMetric($user, 'streak'),
                'story_streak' => $this->bestSessionMetric($user, 'streak', 'paragraph'),
                'accuracy' => (int) round((float) $session->accuracy),
                'paragraph_completion' => $this->calculateModuleCompletion($user, 'paragraph'),
                'word_completion' => $this->calculateModuleCompletion($user, 'word'),
                'best_sentence' => $this->calculateBestSentence($user),
                'action' => null,
                default => 0,
            };
        }

        $progress = [];

        foreach ($badges as $badge) {
            $currentValue = $values[$badge->metric] ?? 0;

            $progress[] = [
                'name' => $badge->name,
                'description' => $badge->description,
                'slug' => $badge->slug,
                'icon' => $badge->icon,
                'metric' => $badge->metric,
                // ponytail: the results page needs mode to pick a next badge that
                // is claimable from the round just played (word vs paragraph).
                // Same column Badges.jsx groups by — never re-derived from metric.
                'mode' => $badge->mode,
                'threshold' => $badge->threshold_score,
                'current_value' => $currentValue,
                'is_earned' => in_array($badge->id, $earnedBadgeIds),
            ];
        }

        return $progress;
    }

    public function calculateModuleCompletion(User $user, string $type): float
    {
        $teacherId = $user->student?->teacher_id;

        if ($type === 'paragraph') {
            // Sentence-based for Story Quest — aligns badge `story-finisher` with teacher
            // reporting `sentenceCurriculumPercent` (20 sents, 2/level uniform). Word Blast stays word-based.
            // Scoped to the student's own teacher curriculum (badges are unified, progress is not).
            $curriculum = ParagraphModule::curriculumForUser($user->id, null, $teacherId);
            $mastered = 0;
            $total = 0;
            foreach ($curriculum as $level) {
                $mastered += $level['mastered_sentences'] ?? collect($level['sentence_stats'] ?? [])->where('mastery', 'mastered')->count();
                $total += $level['total_sentences'] ?? count($level['sentence_stats'] ?? []);
            }
            if ($total === 0) return 0;
            return (int) round(min(100, ($mastered / $total) * 100));
        }

        $tutWordId = WordModule::tutorialId();
        // ponytail: finishRound lean — single COUNT(*) vs withCount get()->sum (was loading 10 modules)
        $total = (int) DB::table('words')
            ->join('word_modules', 'words.word_module_id', '=', 'word_modules.id')
            ->where('word_modules.is_tutorial', false)
            ->where(function ($q) use ($teacherId) {
                $teacherId ? $q->where('word_modules.teacher_id', $teacherId) : $q->whereNull('word_modules.teacher_id');
            })
            ->count();
        if ($total === 0) return 0;
        $earned = (int) StudentWordProgress::where('student_word_progress.user_id', $user->id)
            ->join('word_modules', 'student_word_progress.word_module_id', '=', 'word_modules.id')
            ->where('word_modules.is_tutorial', false)
            ->where(function ($q) use ($teacherId) {
                $teacherId ? $q->where('word_modules.teacher_id', $teacherId) : $q->whereNull('word_modules.teacher_id');
            })
            ->when($tutWordId, fn ($q) => $q->where('student_word_progress.word_module_id', '!=', $tutWordId))
            ->sum('student_word_progress.words_smashed');
        return (int) round(min(100, ($earned / $total) * 100));
    }

    private function meetsThreshold($value, $threshold): bool
    {
        return $value >= $threshold;
    }
}
