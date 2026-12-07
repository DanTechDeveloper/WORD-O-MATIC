<?php

namespace App\Models;

use Carbon\Carbon;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

class WordModule extends Model
{
    protected $table = 'word_modules';

    protected $fillable = [
        'level',
        'title',
        'is_tutorial',
        'teacher_id',
    ];

    protected $appends = ['total_points'];

    // ponytail: request-scoped cache for finishRound hot path — was 6 value('id') per round
    private static ?int $tutorialIdCache = null;

    public static function tutorialId(): ?int
    {
        // ponytail: RefreshDatabase rolls back between tests — bypass cache there
        if (app()->runningUnitTests()) {
            return self::where('is_tutorial', true)->value('id');
        }
        if (self::$tutorialIdCache !== null) {
            return self::$tutorialIdCache;
        }

        return self::$tutorialIdCache = self::where('is_tutorial', true)->value('id');
    }

    public static function clearTutorialIdCache(): void
    {
        self::$tutorialIdCache = null;
        self::$tutorialCache = null;
    }

    private static ?self $tutorialCache = null;

    public static function tutorial(): ?self
    {
        if (app()->runningUnitTests()) {
            $id = self::where('is_tutorial', true)->value('id');
            return $id ? self::find($id) : null;
        }
        if (self::$tutorialCache !== null) {
            return self::$tutorialCache;
        }
        $id = self::tutorialId();
        return self::$tutorialCache = $id ? self::find($id) : null;
    }

    public function words(): HasMany
    {
        return $this->hasMany(Word::class)->orderBy('position');
    }

    public function getTotalPointsAttribute(): int
    {
        return $this->relationLoaded('words') ? $this->words->count() : $this->words()->count();
    }

    public static function trainingWordsForUsers(array $userIds, ?string $cutoff = null): Collection
    {
        return self::statusGroups($userIds, 'training', $cutoff);
    }

    public static function masteredWordsForUsers(array $userIds, ?string $cutoff = null): Collection
    {
        return self::statusGroups($userIds, 'mastered', $cutoff);
    }

    private static function masteryQuery(array $userIds, ?string $cutoff = null)
    {
        $query = DB::table('student_word_mastery')->whereIn('user_id', $userIds);

        if ($cutoff) {
            $query->where('created_at', '<=', Carbon::parse($cutoff)->format('Y-m-d H:i:s'));
        }

        return $query;
    }

    private static function modules(?int $teacherId = null): Collection
    {
        return self::with('words')
            ->where('is_tutorial', false)
            ->where(function ($q) use ($teacherId) {
                $teacherId
                    ? $q->where('teacher_id', $teacherId)
                    : $q->whereNull('teacher_id');
            })
            ->orderBy('level')
            ->get();
    }

    // The single traversal over modules × mastery that every public reader
    // projects from — curriculumForUser and the batched wrappers alike.
    // Mastery rows are keyed by word_id; one row per user+word by design.
    private static function buildLevels($modules, $mastery): array
    {
        return $modules->map(function ($module) use ($mastery) {
            return [
                'level' => "Level {$module->level}: {$module->title}",
                // Additive: lets ProgressService::hardestFrom() own the "Level N: T"
                // label instead of each caller re-composing it (the class-wide SQL
                // adapter must not CONCAT its own, or the two drift).
                'title' => $module->title,
                'level_num' => $module->level,
                'words_count' => $module->words->count(),
                'mastered' => $module->words->filter(function ($word) use ($mastery) {
                    return isset($mastery[$word->id]) && $mastery[$word->id]->status === 'mastered';
                })->pluck('word')->values()->all(),
                'training' => $module->words->filter(function ($word) use ($mastery) {
                    return isset($mastery[$word->id]) && $mastery[$word->id]->status === 'training';
                })->pluck('word')->values()->all(),
                'word_stats' => $module->words->map(function ($word) use ($mastery) {
                    $row = $mastery[$word->id] ?? null;

                    return [
                        'word' => $word->word,
                        'mastery' => $row?->status ?? 'unseen',
                        'failed_attempts' => $row->failed_attempts ?? 0,
                    ];
                })->values()->all(),
            ];
        })->toArray();
    }

    // Batched multi-user read; projects one status out of buildLevels().
    // ponytail: modules hoisted — was re-fetched per user (N×2 queries).
    private static function statusGroups(array $userIds, string $status, ?string $cutoff, ?int $teacherId = null): Collection
    {
        $modules = self::modules($teacherId);
        $masteryByUser = self::masteryQuery($userIds, $cutoff)->get()->groupBy('user_id');

        return collect($userIds)->mapWithKeys(fn ($id) => [
            $id => collect(self::buildLevels($modules, ($masteryByUser->get($id) ?? collect())->keyBy('word_id')))
                ->filter(fn ($level) => $level[$status] !== [])
                ->mapWithKeys(fn ($level) => [$level['level'] => $level[$status]])
                ->all(),
        ]);
    }

    public static function curriculumForUser(int $userId, ?string $cutoff = null, ?int $teacherId = null): array
    {
        return self::curriculumForUsers([$userId], $cutoff, $teacherId)[$userId] ?? [];
    }

    public static function curriculumForUsers(array $userIds, ?string $cutoff = null, ?int $teacherId = null): array
    {
        $modules = self::modules($teacherId);
        $masteryByUser = self::masteryQuery($userIds, $cutoff)->get()->groupBy('user_id');

        return collect($userIds)->mapWithKeys(fn ($id) => [
            $id => self::buildLevels($modules, ($masteryByUser->get($id) ?? collect())->keyBy('word_id')),
        ])->all();
    }

    public static function saveWithWords(array $data): void
    {
        $teacherId = $data['teacher_id'] ?? null;
        $module = self::where('level', $data['level'])
            ->where(function ($q) use ($teacherId) {
                if ($teacherId !== null) {
                    $q->where('teacher_id', $teacherId)->orWhereNull('teacher_id');
                } else {
                    $q->whereNull('teacher_id');
                }
            })->first();
        if ($module) {
            $module->update(['title' => $data['title'], 'teacher_id' => $teacherId ?? $module->teacher_id]);
        } else {
            $module = self::create(['level' => $data['level'], 'teacher_id' => $teacherId, 'title' => $data['title']]);
        }

        // ponytail: reuse rows by position, delete only what disappeared.
        //
        // This used to be words()->delete() then create() for all 10 — which
        // meant EVERY save gave 10 fresh ids, and the student_word_mastery FK
        // cascade wiped the class's record for that module every time. A save
        // that changed NOTHING still destroyed it, and a mid-round student's
        // updateWordMastery POST 422'd on the dead ids. Reusing the row when
        // (position, word) is unchanged keeps ids stable, so mastery survives a
        // no-op re-save and a one-word fix, and updateWordModule's "no force
        // needed when nothing changed" escape hatch is actually true.
        //
        // ponytail: still no id stability when two words are SWAPPED — both
        // positions change. Content hashing if that ever matters.
        $existing = $module->words()->get()->keyBy('position');
        $written = [];

        foreach ($data['words'] as $index => $wordData) {
            $wordText = strtoupper(trim($wordData['word'] ?? ''));

            if ($wordText === '') {
                continue;
            }

            $position = $index + 1;
            $written[] = $position;
            $row = $existing->get($position);

            if ($row) {
                if ($row->word !== $wordText) {
                    $row->update(['word' => $wordText]);
                }
            } else {
                $module->words()->create([
                    'word' => $wordText,
                    'position' => $position,
                ]);
            }
        }

        $existing->each(function ($row, $position) use ($written) {
            if (! in_array($position, $written, true)) {
                $row->delete();
            }
        });
    }
}
