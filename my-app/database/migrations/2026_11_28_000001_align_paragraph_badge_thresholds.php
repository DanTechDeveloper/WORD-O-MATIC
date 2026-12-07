<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    /**
     * The seeded curriculum maxes out at 7 words per paragraph and 4 words per
     * sentence, so the old 8/5 thresholds could never be reached. Production
     * never seeds, so the row update must ride a migration.
     */
    public function up(): void
    {
        DB::table('badges')->where('slug', 'story-legend')->update([
            'threshold_score' => 7,
            'description' => 'Incredible! Got 7 correct words in a row while reading a story.',
        ]);

        DB::table('badges')->where('slug', 'sentence-star')->update([
            'threshold_score' => 4,
            'description' => 'Brilliant! Got 4 correct in a single sentence.',
        ]);
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        DB::table('badges')->where('slug', 'story-legend')->update([
            'threshold_score' => 8,
            'description' => 'Incredible! Got 8 correct words in a row while reading a story.',
        ]);

        DB::table('badges')->where('slug', 'sentence-star')->update([
            'threshold_score' => 5,
            'description' => 'Brilliant! Got 5 correct in a single sentence.',
        ]);
    }
};
