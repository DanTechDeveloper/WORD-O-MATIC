<?php

namespace Database\Seeders;

use App\Models\ParagraphModule;
use App\Models\ParagraphWord;
use App\Models\User;
use App\Models\Word;
use App\Models\WordModule;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        User::create([
            'name' => 'Admin Teacher',
            'username' => 'admin',
            'email' => null,
            'password' => bcrypt('password'),
            'role' => 'teacher',
        ]);

        $this->call([
            CurriculumSeeder::class,
            BadgesSeeder::class,
            StudentSeeder::class
        ]);

        // Content stays in CurriculumSeeder's static providers — CurriculumStrictTest
        // reads them directly as the SSOT, even when the curriculum seeder is disabled.
        $tutorialWords = CurriculumSeeder::tutorialWords();
        $tutorialContent = CurriculumSeeder::paragraphsByLevel()[0];

        // Tutorial rows seed once (firstOrCreate + wasRecentlyCreated) — a wording
        // change only applies on migrate:fresh --seed.
        //
        // ponytail: deliberately NOT routed through saveWithWords/
        // saveWithContent. Those do updateOrCreate on `level` alone and do
        // not carry `is_tutorial`, whose column default is FALSE — routing
        // level 0 through them would create a non-tutorial row and
        // WordModule::tutorial() would return null, breaking onboarding.
        // The wasRecentlyCreated gate also means a re-seed never touches
        // the tutorial words at all, so there is no cascade to avoid here.
        $tutorialWordModule = WordModule::firstOrCreate(
            ['level' => 0],
            ['title' => 'Tutorial', 'is_tutorial' => true],
        );
        if ($tutorialWordModule->wasRecentlyCreated) {
            foreach ($tutorialWords as $pos => $word) {
                Word::create([
                    'word_module_id' => $tutorialWordModule->id,
                    'word' => $word,
                    'position' => $pos + 1,
                ]);
            }
        }

        $tutorialParaModule = ParagraphModule::firstOrCreate(
            ['level' => 0],
            ['title' => 'Tutorial', 'content' => $tutorialContent, 'is_tutorial' => true],
        );
        if ($tutorialParaModule->wasRecentlyCreated) {
            $contentWords = preg_split('/\s+/', trim($tutorialContent), -1, PREG_SPLIT_NO_EMPTY);
            foreach ($contentWords as $pos => $word) {
                ParagraphWord::create([
                    'paragraph_module_id' => $tutorialParaModule->id,
                    'word' => $word,
                    'position' => $pos + 1,
                ]);
            }
        }
    }
}
