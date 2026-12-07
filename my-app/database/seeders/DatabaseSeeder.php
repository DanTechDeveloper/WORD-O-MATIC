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
        $isProd = app()->environment('production');

        $teacherA = User::firstOrCreate(
            ['name' => env('TEACHER_A_NAME', 'Teacher Alpha'), 'role' => 'teacher'],
            [
                'email' => env('TEACHER_A_EMAIL', 'teacher.a@example.test'),
                'password' => env('TEACHER_A_PASSWORD', 'TeacherA!123'),
            ]
        );

        $teacherB = User::firstOrCreate(
            ['name' => env('TEACHER_B_NAME', 'Teacher Bravo'), 'role' => 'teacher'],
            [
                'email' => env('TEACHER_B_EMAIL', 'teacher.b@example.test'),
                'password' => env('TEACHER_B_PASSWORD', 'TeacherB!123'),
            ]
        );

        // Tutorial is GLOBAL/shared (teacher_id = null).
        $tutorialWords = CurriculumSeeder::tutorialWords();
        $tutorialContent = CurriculumSeeder::paragraphsByLevel()[0];

        $tutorialWordModule = WordModule::firstOrCreate(
            ['level' => 0, 'teacher_id' => null],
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
            ['level' => 0, 'teacher_id' => null],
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

        $this->call([
            BadgesSeeder::class,
        ]);

        // Per-teacher templates (A for first, B for second).
        (new CurriculumSeeder)->seedForTeacher($teacherA->id, 'A');
        (new CurriculumSeeder)->seedForTeacher($teacherB->id, 'B');

        // Demo students (MySQL-only seeder). Skip in prod and non-MySQL test envs.
        if (! $isProd && \Illuminate\Support\Facades\DB::getDriverName() === 'mysql') {
            $this->call([StudentSeeder::class]);
        }

        $this->command->info('Seeding complete: 2 teachers, global tutorial, per-teacher modules.');
    }
}
