<?php

namespace Database\Seeders;

use App\Models\User;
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
        (new CurriculumSeeder)->seedTutorial();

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
