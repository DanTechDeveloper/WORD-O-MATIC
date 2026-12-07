<?php

namespace Tests\Feature;

use App\Models\Badges;
use App\Models\ParagraphModule;
use App\Models\WordModule;
use Database\Seeders\BadgesSeeder;
use Database\Seeders\CurriculumSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

// A badge whose threshold exceeds the curriculum's maximum is unearnable —
// silently, with no error anywhere. Story Legend (8) and Sentence Star (5)
// were both above the seeded content's ceiling (7-word paragraph, 4-word
// sentence), so a perfect final chapter still left them locked.
class BadgeThresholdReachabilityTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(CurriculumSeeder::class);
        $this->seed(BadgesSeeder::class);
    }

    public function test_story_streak_thresholds_fit_the_longest_paragraph(): void
    {
        $longest = ParagraphModule::where('is_tutorial', false)
            ->withCount('words')
            ->get()
            ->max('words_count');

        $threshold = (int) Badges::where('metric', 'story_streak')->max('threshold_score');

        $this->assertGreaterThanOrEqual(
            $threshold,
            $longest,
            "Story streak badge needs {$threshold} in a row, but the longest paragraph has {$longest} words."
        );
    }

    public function test_best_sentence_threshold_fits_the_longest_sentence(): void
    {
        $longest = ParagraphModule::where('is_tutorial', false)
            ->pluck('content')
            ->flatMap(fn ($content) => preg_split('/(?<=[.!?])\s+/', trim($content)))
            ->filter()
            ->map(fn ($sentence) => count(preg_split('/\s+/', trim($sentence))))
            ->max();

        $threshold = (int) Badges::where('metric', 'best_sentence')->max('threshold_score');

        $this->assertGreaterThanOrEqual(
            $threshold,
            $longest,
            "Sentence Star needs {$threshold} correct in one sentence, but the longest sentence has {$longest} words."
        );
    }

    public function test_word_streak_thresholds_fit_the_longest_word_module(): void
    {
        $longest = WordModule::where('is_tutorial', false)
            ->withCount('words')
            ->get()
            ->max('words_count');

        $threshold = (int) Badges::where('metric', 'streak')->max('threshold_score');

        $this->assertGreaterThanOrEqual(
            $threshold,
            $longest,
            "Word streak badge needs {$threshold} in a row, but the longest module has {$longest} words."
        );
    }
}
