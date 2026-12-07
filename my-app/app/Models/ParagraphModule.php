<?php

namespace App\Models;

use Carbon\Carbon;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

class ParagraphModule extends Model
{
    use HasFactory;

    protected $fillable = [
        'level', 'title', 'content', 'is_tutorial', 'teacher_id',
    ];

    protected $appends = ['total_score'];

    protected $table = 'paragraph_modules';

    // ponytail: request-scoped cache — mirrors WordModule::tutorialId()
    private static ?int $tutorialIdCache = null;

    public static function tutorialId(): ?int
    {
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

    public function studentProgress(): HasMany
    {
        return $this->hasMany(StudentParagraphProgress::class, 'paragraph_module_id');
    }

    public function words(): HasMany
    {
        return $this->hasMany(ParagraphWord::class)->orderBy('position');
    }

    public function getTotalScoreAttribute(): int
    {
        return $this->relationLoaded('words')
            ? $this->words->count()
            : ($this->words_count ?? $this->words()->count());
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
        $query = DB::table('student_paragraph_mastery')->whereIn('user_id', $userIds);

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

    // Sentence split for Story Quest — keeps gameplay word-step, teacher
    // reporting becomes sentence-based (approach B: derived view, no migration).
    public static function sentencesFromContent(?string $content): array
    {
        $content = trim((string) $content);
        if ($content === '') {
            return [];
        }
        $parts = preg_split('/(?<=[.!?])\s+/u', $content, -1, PREG_SPLIT_NO_EMPTY);
        if (! $parts || count($parts) === 0) {
            return [$content];
        }
        return array_values(array_filter(array_map('trim', $parts), fn ($s) => $s !== ''));
    }

    // The single traversal over modules × mastery that every public reader
    // projects from — curriculumForUser and the batched wrappers alike.
    // Mastery rows are keyed by paragraph_word_id; one row per user+word by design.
    private static function buildLevels($modules, $mastery): array
    {
        return $modules->map(function ($module) use ($mastery) {
            $wordStats = $module->words->map(function ($word) use ($mastery) {
                $row = $mastery[$word->id] ?? null;

                return [
                    'word' => $word->word,
                    'mastery' => $row?->status ?? 'unseen',
                    'failed_attempts' => $row->failed_attempts ?? 0,
                ];
            })->values()->all();

            // Derived sentence layer — one sentence = one parallel mastery unit.
            // Sentence mastered iff every constituent word is mastered; else training.
            // Attempts = sum(word.failed_attempts) (reuses frozen per-word counter).
            $sentences = self::sentencesFromContent($module->content ?? '');
            $sentenceStats = [];
            $wordsByPos = $module->words->values();
            $cursor = 0;
            foreach ($sentences as $idx => $sentence) {
                $sentenceWordCount = $sentence === '' ? 0 : count(preg_split('/\s+/', trim($sentence), -1, PREG_SPLIT_NO_EMPTY));
                $slice = $wordsByPos->slice($cursor, $sentenceWordCount);
                $cursor += $sentenceWordCount;

                $sliceStats = $slice->map(fn ($w) => $wordStats[$w->position - 1] ?? ['word' => $w->word, 'mastery' => 'unseen', 'failed_attempts' => 0])->values()->all();
                // Fallback when position indexing drifts (e.g. punctuation): use slice order.
                if (count($sliceStats) !== $slice->count()) {
                    $sliceStats = $slice->values()->map(function ($w) use ($mastery) {
                        $row = $mastery[$w->id] ?? null;
                        return ['word' => $w->word, 'mastery' => $row?->status ?? 'unseen', 'failed_attempts' => $row->failed_attempts ?? 0];
                    })->all();
                }

                $allMastered = count($sliceStats) > 0 && collect($sliceStats)->every(fn ($s) => $s['mastery'] === 'mastered');
                $hasTraining = collect($sliceStats)->contains(fn ($s) => $s['mastery'] === 'training');
                $hasUnseen = collect($sliceStats)->contains(fn ($s) => $s['mastery'] === 'unseen');
                $sentenceMastery = $allMastered ? 'mastered' : ($hasTraining || $hasUnseen ? 'training' : 'unseen');
                $attempts = collect($sliceStats)->sum('failed_attempts');

                $sentenceStats[] = [
                    'sentence' => $sentence,
                    'sentence_index' => $idx,
                    'mastery' => $sentenceMastery,
                    'failed_attempts' => (int) $attempts,
                    'words' => $sliceStats,
                    'word_ids' => $slice->pluck('id')->values()->all(),
                ];
            }

            // Content-less or unsplit modules (e.g. legacy): treat whole module as one sentence.
            if (empty($sentenceStats) && $module->words->count() > 0) {
                $allMastered = collect($wordStats)->every(fn ($s) => $s['mastery'] === 'mastered');
                $sentenceStats[] = [
                    'sentence' => $module->content ?? $module->words->pluck('word')->implode(' '),
                    'sentence_index' => 0,
                    'mastery' => $allMastered ? 'mastered' : 'training',
                    'failed_attempts' => collect($wordStats)->sum('failed_attempts'),
                    'words' => $wordStats,
                    'word_ids' => $module->words->pluck('id')->values()->all(),
                ];
                $sentences = [$sentenceStats[0]['sentence']];
            }

            return [
                'level' => "Level {$module->level}: {$module->title}",
                // Additive — mirrors WordModule::buildLevels; see the note there.
                'title' => $module->title,
                'level_num' => $module->level,
                'words_count' => $module->words->count(),
                'mastered' => $module->words->filter(function ($word) use ($mastery) {
                    return isset($mastery[$word->id]) && $mastery[$word->id]->status === 'mastered';
                })->pluck('word')->values()->all(),
                'training' => $module->words->filter(function ($word) use ($mastery) {
                    return isset($mastery[$word->id]) && $mastery[$word->id]->status === 'training';
                })->pluck('word')->values()->all(),
                'word_stats' => $wordStats,
                // Sentence layer (Story Quest sentence % / chips)
                'sentences' => $sentences,
                'total_sentences' => count($sentences) ?: (count($sentenceStats) ?: 0),
                'mastered_sentences' => collect($sentenceStats)->where('mastery', 'mastered')->count(),
                'sentence_stats' => $sentenceStats,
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
            $id => collect(self::buildLevels($modules, ($masteryByUser->get($id) ?? collect())->keyBy('paragraph_word_id')))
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
            $id => self::buildLevels($modules, ($masteryByUser->get($id) ?? collect())->keyBy('paragraph_word_id')),
        ])->all();
    }

    public static function saveWithContent(array $data): void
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
            $module->update(['title' => $data['title'], 'content' => $data['content'] ?? '', 'teacher_id' => $teacherId ?? $module->teacher_id]);
        } else {
            $module = self::create(['level' => $data['level'], 'teacher_id' => $teacherId, 'title' => $data['title'], 'content' => $data['content'] ?? '']);
        }

        // ponytail: reuse by position — mirrors WordModule::saveWithWords, same
        // reason. The old words()->delete() + recreate gave every paragraph_word
        // a fresh id on every save, so the student_paragraph_mastery cascade
        // wiped the class's record even for a save that changed nothing, and
        // mid-round updateParagraphMastery POSTs 422'd on the dead ids.
        //
        // CASE-SENSITIVE compare, unlike Word Blast: content is stored verbatim
        // (test_update_paragraph_module_preserves_case_as_entered locks this).
        // Positions are never renumbered, which is what keeps
        // buildLevels()'s `$wordStats[$w->position - 1]` slice aligned with
        // sentencesFromContent() — renumbering would silently misreport every
        // sentence's mastery in the teacher report.
        $contentWords = ! empty(trim($data['content'] ?? ''))
            ? preg_split('/\s+/', trim($data['content']), -1, PREG_SPLIT_NO_EMPTY)
            : [];

        $existing = $module->words()->get()->keyBy('position');

        foreach ($contentWords as $pos => $word) {
            $position = $pos + 1;
            $row = $existing->get($position);

            if ($row) {
                if ($row->word !== $word) {
                    $row->update(['word' => $word]);
                }
            } else {
                $module->words()->create([
                    'word' => $word,
                    'position' => $position,
                ]);
            }
        }

        $total = count($contentWords);
        $existing->each(function ($row, $position) use ($total) {
            if ($position > $total) {
                $row->delete();
            }
        });
    }
}
