<?php

namespace Tests\Feature;

use App\Models\Badges;
use App\Models\StudentBadges;
use App\Models\StudentProfile;
use App\Models\StudentWordMastery;
use App\Models\User;
use App\Models\Word;
use App\Models\WordModule;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class TeacherDataIsolationTest extends TestCase
{
    use RefreshDatabase;

    private function makeTeacher(string $name = 'Teacher A'): User
    {
        return User::factory()->create(['role' => 'teacher', 'name' => $name]);
    }

    private function makeStudent(User $teacher, string $name = 'Student A'): User
    {
        $student = User::factory()->create(['role' => 'student', 'name' => $name]);
        StudentProfile::factory()->for($student)->create(['teacher_id' => $teacher->id]);
        return $student;
    }

    public function test_teacher_sees_only_own_students_in_students_list(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $this->makeStudent($a, 'Alice Own');
        $this->makeStudent($b, 'Bob Other');

        $res = $this->actingAs($a)->get('/teacher/students');
        $res->assertOk();
        $res->assertInertia(fn ($page) => $page
            ->component('Teacher/Students')
            ->has('data.data', 1)
            ->where('data.data.0.fullName', 'Alice Own')
        );
    }

    public function test_teacher_cannot_view_other_teachers_student_details(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $sb = $this->makeStudent($b, 'Bob Other');

        $res = $this->actingAs($a)->get('/teacher/studentDetails/' . $sb->id);
        $res->assertNotFound();
    }

    public function test_teacher_cannot_update_other_teachers_student(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $sb = $this->makeStudent($b, 'Bob Other');

        $res = $this->actingAs($a)->put('/teacher/students/' . $sb->id, [
            'name' => 'Hacked',
        ]);
        $res->assertNotFound();
        $this->assertDatabaseHas('users', ['id' => $sb->id, 'name' => 'Bob Other']);
    }

    public function test_teacher_cannot_delete_other_teachers_student(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $sb = $this->makeStudent($b, 'Bob Other');

        $res = $this->actingAs($a)->delete('/teacher/students/' . $sb->id);
        $res->assertNotFound();
        $this->assertDatabaseHas('users', ['id' => $sb->id]);
    }

    public function test_new_student_is_owned_by_current_teacher(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $res = $this->actingAs($a)->post('/teacher/addStudent', [
            'fullName' => 'New Kid',
            'studentID' => 'STU-001',
            'pin' => '1234',
            'section' => 'Grade 3',
        ]);
        $res->assertRedirect();
        $student = User::where('name', 'New Kid')->firstOrFail();
        $this->assertEquals($a->id, $student->student->teacher_id);
    }

    public function test_teacher_leaderboard_shows_only_own_students(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $this->makeStudent($a, 'Alice Own');
        $this->makeStudent($b, 'Bob Other');

        $res = $this->actingAs($a)->get('/teacher/leaderboards');
        $res->assertOk();
        $res->assertInertia(fn ($page) => $page
            ->component('Teacher/Leaderboards')
            ->has('leaderboard.points', 1)
            ->where('leaderboard.points.0.name', 'Alice Own')
            ->where('totalStudents', 1)
            ->has('sections', 1)
        );
    }

    public function test_student_leaderboard_shows_only_own_teacher_class(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $sa = $this->makeStudent($a, 'Alice Own');
        $this->makeStudent($a, 'Alicia Same');
        $this->makeStudent($b, 'Bob Other');

        $res = $this->actingAs($sa)->get('/student/leaderboards');
        $res->assertOk();
        $res->assertInertia(fn ($page) => $page
            ->component('Student/Leaderboards')
            ->has('leaderboard', 2)
            ->where('totalStudents', 2)
        );
    }

    public function test_dashboard_hardest_cards_ignore_other_teachers_students(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $sa = $this->makeStudent($a, 'Alice Own');
        $sb = $this->makeStudent($b, 'Bob Other');

        $ma = WordModule::create(['teacher_id' => $a->id, 'level' => 2, 'title' => 'A Mod', 'is_tutorial' => false]);
        $wa = $ma->words()->create(['word' => 'ALPHA', 'position' => 1]);
        $mb = WordModule::create(['teacher_id' => $b->id, 'level' => 5, 'title' => 'B Mod', 'is_tutorial' => false]);
        $wb = $mb->words()->create(['word' => 'BRAVO', 'position' => 1]);

        StudentWordMastery::create(['user_id' => $sa->id, 'word_id' => $wa->id, 'status' => 'training', 'failed_attempts' => 1]);
        StudentWordMastery::create(['user_id' => $sb->id, 'word_id' => $wb->id, 'status' => 'training', 'failed_attempts' => 9]);

        $res = $this->actingAs($a)->get('/teacher/dashboard');
        $res->assertOk();
        $res->assertInertia(fn ($page) => $page
            ->where('hardestWordModule.level', 'Level 2: A Mod')
            ->where('hardestWord.word', 'ALPHA')
        );
    }

    public function test_badges_page_counts_only_own_students(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $sa = $this->makeStudent($a, 'Alice Own');
        $sb = $this->makeStudent($b, 'Bob Other');

        $badge = Badges::create(['name' => 'First Step', 'slug' => 'first-step', 'icon' => 'star', 'description' => 'x']);
        StudentBadges::create(['user_id' => $sa->id, 'badge_id' => $badge->id, 'status' => 'earned', 'earned_at' => now()]);
        StudentBadges::create(['user_id' => $sb->id, 'badge_id' => $badge->id, 'status' => 'earned', 'earned_at' => now()]);

        $res = $this->actingAs($a)->get('/teacher/badges');
        $res->assertOk();
        $res->assertInertia(fn ($page) => $page
            ->where('badges.0.earned_count', 1)
            ->where('totalEarned', 1)
        );
    }

    public function test_live_watermark_ignores_other_teachers_students(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $sa = $this->makeStudent($a, 'Alice Own');
        $sb = $this->makeStudent($b, 'Bob Other');

        $since = $this->actingAs($a)->getJson('/teacher/live-stats')->json('watermark');

        DB::table('students')->where('user_id', $sb->id)->update(['updated_at' => now()->addMinute()]);
        $res = $this->actingAs($a)->getJson('/teacher/live-stats?since=' . urlencode($since));
        $this->assertFalse($res->json('changed'), 'Other teacher activity must not move this teacher\'s watermark.');

        DB::table('students')->where('user_id', $sa->id)->update(['updated_at' => now()->addMinutes(2)]);
        $res = $this->actingAs($a)->getJson('/teacher/live-stats?since=' . urlencode($since));
        $this->assertTrue($res->json('changed'), 'Own student activity must move the watermark.');
    }

    public function test_live_watermark_ignores_other_teachers_mastery_writes(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $this->makeStudent($a, 'Alice Own');
        $sb = $this->makeStudent($b, 'Bob Other');

        $module = WordModule::create(['teacher_id' => $b->id, 'level' => 1, 'title' => 'B Mod', 'is_tutorial' => false]);
        $word = Word::create(['word_module_id' => $module->id, 'word' => 'cat', 'position' => 1]);
        $mastery = StudentWordMastery::create([
            'user_id' => $sb->id,
            'word_id' => $word->id,
            'status' => 'training',
            'failed_attempts' => 0,
        ]);

        $sinceA = $this->actingAs($a)->getJson('/teacher/live-stats')->json('watermark');
        $sinceB = $this->actingAs($b)->getJson('/teacher/live-stats')->json('watermark');

        $this->travel(2)->seconds();
        $mastery->increment('failed_attempts');

        $this->assertFalse(
            $this->actingAs($a)->getJson('/teacher/live-stats?since=' . urlencode($sinceA))->json('changed'),
            "Other teacher's mastery must not move this teacher's watermark."
        );
        $this->assertTrue(
            $this->actingAs($b)->getJson('/teacher/live-stats?since=' . urlencode($sinceB))->json('changed'),
            'Own mastery must move the watermark — proves the write is non-vacuous.'
        );
    }

    public function test_dashboard_counts_only_own_students(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $this->makeStudent($a, 'Alice Own');
        $this->makeStudent($b, 'Bob Other');

        $res = $this->actingAs($a)->get('/teacher/dashboard');
        $res->assertOk();
        $res->assertInertia(fn ($page) => $page
            ->component('Teacher/Dashboard')
            ->where('totalStudents', 1)
        );
    }

    public function test_teacher_cannot_update_parent_email_for_other_teachers_student(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $sb = $this->makeStudent($b, 'Bob Other');

        $res = $this->actingAs($a)->put('/teacher/reports/parent-email/' . $sb->id, [
            'parent_email' => 'hack@example.com',
        ]);
        $res->assertNotFound();
        $this->assertDatabaseMissing('students', ['user_id' => $sb->id, 'parent_email' => 'hack@example.com']);
    }

    public function test_reports_page_shows_only_own_students(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $this->makeStudent($a, 'Alice Own');
        $this->makeStudent($b, 'Bob Other');

        $res = $this->actingAs($a)->get('/teacher/reports');
        $res->assertOk();
        $res->assertInertia(fn ($page) => $page
            ->component('Teacher/Reports')
            ->has('grouped.notStarted', 1)
            ->where('grouped.notStarted.0.name', 'Alice Own')
            ->has('grouped.atRisk', 0)
            ->has('grouped.support', 0)
            ->has('grouped.onTrack', 0)
            ->has('grouped.in_progress', 0)
        );
    }

    public function test_deadline_is_per_teacher(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $this->makeStudent($a, 'Alice Own');
        $this->makeStudent($b, 'Bob Other');

        $this->actingAs($a)->post('/teacher/reports/deadline', [
            'deadline' => now()->addDay()->format('Y-m-d\TH:i'),
        ])->assertRedirect();

        $resA = $this->actingAs($a)->get('/teacher/reports');
        $resA->assertOk();
        $resA->assertInertia(fn ($page) => $page->where('deadline', fn ($v) => !empty($v)));

        $resB = $this->actingAs($b)->get('/teacher/reports');
        $resB->assertOk();
        $resB->assertInertia(fn ($page) => $page->where('deadline', null));
    }

    public function test_student_cannot_save_progress_for_other_teachers_module(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $studentA = $this->makeStudent($a, 'Alice Own');
        $moduleB = \App\Models\WordModule::create([
            'teacher_id' => $b->id,
            'level' => 1,
            'title' => 'B Module',
        ]);
        // need a word so module is valid-ish; progress uses module_id only
        $res = $this->actingAs($studentA)->post('/student/saveWordProgress', [
            'module_id' => $moduleB->id,
            'words_smashed' => 0,
            'words_processed' => 0,
        ]);
        $res->assertNotFound();
    }

    public function test_student_cannot_update_mastery_for_other_teachers_word(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $studentA = $this->makeStudent($a, 'Alice Own');
        $moduleB = \App\Models\WordModule::create([
            'teacher_id' => $b->id,
            'level' => 1,
            'title' => 'B Module',
        ]);
        $word = $moduleB->words()->create(['word' => 'ALIEN', 'position' => 1]);

        $res = $this->actingAs($studentA)->post('/student/updateWordMastery', [
            'word_id' => $word->id,
            'status' => 'mastered',
        ]);
        $res->assertNotFound();
        $this->assertDatabaseMissing('student_word_mastery', ['user_id' => $studentA->id, 'word_id' => $word->id]);
    }

    public function test_teachers_have_independent_modules_and_student_loads_own(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $sa = $this->makeStudent($a, 'Alice Own');
        $sb = $this->makeStudent($b, 'Bob Other');
        $sa->student->update(['tutorial_completed_at' => now()]);
        $sb->student->update(['tutorial_completed_at' => now()]);

        $ma = \App\Models\WordModule::create(['teacher_id' => $a->id, 'level' => 1, 'title' => 'A Mod', 'is_tutorial' => false]);
        $ma->words()->create(['word' => 'ALPHA', 'position' => 1]);
        $mb = \App\Models\WordModule::create(['teacher_id' => $b->id, 'level' => 1, 'title' => 'B Mod', 'is_tutorial' => false]);
        $mb->words()->create(['word' => 'BRAVO', 'position' => 1]);

        $ra = $this->actingAs($a)->get('/teacher/wordModules');
        $ra->assertOk();
        $ra->assertInertia(fn ($p) => $p->component('Teacher/Word')->has('modules', 1)->where('modules.0.title', 'A Mod'));

        $rb = $this->actingAs($b)->get('/teacher/wordModules');
        $rb->assertOk();
        $rb->assertInertia(fn ($p) => $p->component('Teacher/Word')->has('modules', 1)->where('modules.0.title', 'B Mod'));

        $this->assertNotEquals($ma->id, $mb->id);
        $this->assertEquals($a->id, $ma->teacher_id);
        $this->assertEquals($b->id, $mb->teacher_id);
    }

    public function test_student_can_access_global_tutorial(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $sa = $this->makeStudent($a, 'Alice Own');

        $tutorial = \App\Models\WordModule::create([
            'teacher_id' => null, 'level' => 0, 'title' => 'Tutorial', 'is_tutorial' => true,
        ]);
        $tutorial->words()->create(['word' => 'HELLO', 'position' => 1]);

        $this->actingAs($sa)->get('/student/gameplayReadMode/0')->assertOk();
    }

    public function test_student_cannot_access_null_nontutorial_module(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $sa = $this->makeStudent($a, 'Alice Own');

        $orphan = \App\Models\WordModule::create([
            'teacher_id' => null, 'level' => 2, 'title' => 'Orphan', 'is_tutorial' => false,
        ]);
        $orphan->words()->create(['word' => 'ORPHAN', 'position' => 1]);

        $this->actingAs($sa)->get('/student/gameplayReadMode/2')->assertNotFound();
    }

    public function test_legacy_unowned_student_can_access_unowned_nontutorial_module(): void
    {
        // Pre-migration row: no teacher_id. The legacy branch must keep it reachable.
        $student = User::factory()->create(['role' => 'student', 'name' => 'Legacy Student']);
        StudentProfile::factory()->for($student)->create([
            'teacher_id' => null,
            'tutorial_completed_at' => now(),
            'read_level' => 3,
        ]);

        $orphan = WordModule::create([
            'teacher_id' => null, 'level' => 2, 'title' => 'Legacy', 'is_tutorial' => false,
        ]);
        $orphan->words()->create(['word' => 'LEGACY', 'position' => 1]);

        $this->actingAs($student)->get('/student/gameplayReadMode/2')->assertOk();
    }

    public function test_teacher_search_results_do_not_leak_other_teachers_students(): void
    {
        $a = $this->makeTeacher('Teacher A');
        $b = $this->makeTeacher('Teacher B');
        $maria = $this->makeStudent($a, 'Maria Santos');
        $this->makeStudent($b, 'Marco Other');

        $this->actingAs($b)
            ->get('/teacher/students?searchBar=Mar')
            ->assertOk()
            ->assertInertia(fn ($page) => $page
                ->component('Teacher/Students')
                ->where('teacher.searchResults', fn ($results) => collect($results)->pluck('name')->contains('Marco Other')
                    && ! collect($results)->pluck('name')->contains('Maria Santos'))
            );

        $this->actingAs($a)
            ->get('/teacher/students?searchBar=Mar')
            ->assertOk()
            ->assertInertia(fn ($page) => $page
                ->component('Teacher/Students')
                ->where('teacher.searchResults', fn ($results) => collect($results)->pluck('name')->contains('Maria Santos')
                    && ! collect($results)->pluck('name')->contains('Marco Other'))
            );
    }
}
