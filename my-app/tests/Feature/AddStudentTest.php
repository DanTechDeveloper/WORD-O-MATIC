<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AddStudentTest extends TestCase
{
    use RefreshDatabase;

    private $teacher;

    protected function setUp(): void
    {
        parent::setUp();

        $this->teacher = User::factory()->create(['role' => 'teacher']);
    }

    private function validPayload(array $overrides = []): array
    {
        return array_merge([
            'fullName' => 'LEO JUPITER',
            'studentID' => '2023-000001',
            'section' => '6-STEM-B',
            'pin' => '1234',
            'gender' => 'male',
            'parent_email' => 'parent@example.com',
        ], $overrides);
    }

    public function test_teacher_can_create_student_and_profile(): void
    {
        $response = $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload());

        $response->assertRedirect();

        $user = User::where('role', 'student')->first();
        $this->assertNotNull($user);
        $this->assertEquals('LEO JUPITER', $user->name);
        $this->assertEquals('2023-000001', $user->student_id);
        $this->assertTrue(Hash::check('1234', $user->pin));

        $profile = $user->student;
        $this->assertNotNull($profile);
        $this->assertEquals('6-STEM-B', $profile->section);
        $this->assertEquals('male', $profile->gender);
        $this->assertEquals('parent@example.com', $profile->parent_email);
    }

    public function test_duplicate_student_id_is_rejected(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload());

        $response = $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload());

        $response->assertSessionHasErrors('studentID');
        $this->assertEquals(1, User::where('role', 'student')->count());
    }

    public function test_duplicate_student_id_with_trailing_space_is_rejected(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload());

        $response = $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'studentID' => '2023-000001 ',
        ]));

        $response->assertSessionHasErrors('studentID');
        $this->assertEquals(1, User::where('role', 'student')->count());
    }

    public function test_pin_must_be_four_digits(): void
    {
        foreach (['123', '12345', '12a4', ''] as $badPin) {
            $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
                'pin' => $badPin,
            ]))->assertSessionHasErrors('pin');
        }

        $this->assertEquals(0, User::where('role', 'student')->count());
    }

    public function test_whitespace_only_name_and_section_are_rejected(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'fullName' => '   ',
        ]))->assertSessionHasErrors('fullName');

        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'section' => '   ',
        ]))->assertSessionHasErrors('section');

        $this->assertEquals(0, User::where('role', 'student')->count());
    }

    public function test_overlong_name_is_rejected(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'fullName' => str_repeat('A', 256),
        ]))->assertSessionHasErrors('fullName');

        $this->assertEquals(0, User::where('role', 'student')->count());
    }

    public function test_inputs_are_normalized(): void
    {
        $response = $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'fullName' => '  LEO JUPITER  ',
            'studentID' => ' 2023-000002 ',
            'section' => ' 6-STEM-C ',
            'parent_email' => '  Parent@Example.COM  ',
        ]));

        $response->assertRedirect();

        $user = User::where('role', 'student')->first();
        $this->assertEquals('LEO JUPITER', $user->name);
        $this->assertEquals('2023-000002', $user->student_id);
        $this->assertEquals('6-STEM-C', $user->student->section);
        $this->assertEquals('parent@example.com', $user->student->parent_email);
    }

    public function test_blank_email_is_stored_as_null(): void
    {
        $response = $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'parent_email' => '   ',
        ]));

        $response->assertRedirect();
        $this->assertNull(User::where('role', 'student')->first()->student->parent_email);
    }

    public function test_email_and_gender_are_optional(): void
    {
        $response = $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'gender' => '',
            'parent_email' => '',
        ]));

        $response->assertRedirect();

        $profile = User::where('role', 'student')->first()->student;
        $this->assertNull($profile->gender);
        $this->assertNull($profile->parent_email);
    }

    public function test_students_page_exposes_existing_student_ids(): void
    {
        $this->actingAs($this->teacher)->get('/teacher/students')
            ->assertInertia(fn ($page) => $page
                ->component('Teacher/Students')
                ->has('existingStudentIds')
            );
    }

    public function test_students_list_can_sort_by_risk(): void
    {
        $low = User::factory()->create(['role' => 'student', 'name' => 'AA Low']);
        $low->student()->create(['wordBlastAcc' => 10, 'storyQuestAcc' => 10]);

        $high = User::factory()->create(['role' => 'student', 'name' => 'ZZ High']);
        $high->student()->create(['wordBlastAcc' => 90, 'storyQuestAcc' => 90]);

        $this->actingAs($this->teacher)
            ->get('/teacher/students?sort=risk')
            ->assertSuccessful()
            ->assertInertia(fn ($page) => $page
                ->component('Teacher/Students')
                ->where('data.data.0.fullName', 'ZZ High')
            );
    }

    public function test_student_cannot_add_students(): void
    {
        $student = User::factory()->create(['role' => 'student']);

        $response = $this->actingAs($student)->post('/teacher/addStudent', $this->validPayload());

        $response->assertRedirect(route('student.dashboard'));
        $this->assertEquals(0, User::where('role', 'student')->where('id', '!=', $student->id)->count());
    }

    public function test_updating_gender_switches_default_avatar(): void
    {
        $user = User::factory()->create(['role' => 'student']);
        $user->student()->create([
            'section' => '6-STEM-B',
            'gender' => 'male',
            'avatar' => '/images/boy.svg',
        ]);

        $this->actingAs($this->teacher)->put("/teacher/students/{$user->id}", [
            'fullName' => $user->name,
            'section' => '6-STEM-B',
            'gender' => 'female',
            'parent_email' => '',
        ])->assertRedirect();

        $profile = $user->fresh()->student;
        $this->assertEquals('female', $profile->gender);
        $this->assertEquals('/images/girl.svg', $profile->avatar);
    }

    public function test_updating_gender_preserves_custom_avatar(): void
    {
        $user = User::factory()->create(['role' => 'student']);
        $user->student()->create([
            'section' => '6-STEM-B',
            'gender' => 'male',
            'avatar' => '/images/avatars/ana/head.png',
        ]);

        $this->actingAs($this->teacher)->put("/teacher/students/{$user->id}", [
            'fullName' => $user->name,
            'section' => '6-STEM-B',
            'gender' => 'female',
            'parent_email' => '',
        ])->assertRedirect();

        $profile = $user->fresh()->student;
        $this->assertEquals('female', $profile->gender);
        $this->assertEquals('/images/avatars/ana/head.png', $profile->avatar);
    }

    public function test_store_rejects_duplicate_name_even_with_different_pin(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload());

        $response = $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'studentID' => '2023-000002',
            'pin' => '5678',
        ]));

        $response->assertSessionHasErrors('fullName');
        $this->assertEquals(1, User::where('role', 'student')->count());
    }

    public function test_update_student_rejects_rename_to_existing_name(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload());

        $target = User::factory()->create(['role' => 'student', 'name' => 'OTHER STUDENT']);
        $target->student()->create(['section' => '6-STEM-B', 'teacher_id' => $this->teacher->id]);

        $response = $this->actingAs($this->teacher)->put("/teacher/students/{$target->id}", [
            'fullName' => 'LEO JUPITER',
            'section' => '6-STEM-B',
            'pin' => '5678',
            'gender' => '',
            'parent_email' => '',
        ]);

        $response->assertSessionHasErrors('fullName');
    }

    public function test_update_rejects_rename_to_existing_name_with_trailing_space(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload());

        $target = User::factory()->create(['role' => 'student', 'name' => 'OTHER STUDENT']);
        $target->student()->create(['section' => '6-STEM-B', 'teacher_id' => $this->teacher->id]);

        $response = $this->actingAs($this->teacher)->put("/teacher/students/{$target->id}", [
            'fullName' => 'LEO JUPITER ',
            'section' => '6-STEM-B',
            'pin' => '5678',
            'gender' => '',
            'parent_email' => '',
        ]);

        $response->assertSessionHasErrors('fullName');
    }

    public function test_store_allows_same_pin_for_different_names(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload());

        $response = $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'fullName' => 'ANOTHER STUDENT',
            'studentID' => '2023-000002',
            'pin' => '1234',
        ]));

        $response->assertRedirect();
        $this->assertEquals(2, User::where('role', 'student')->count());
    }

    public function test_update_student_keeps_pin_when_blank(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload());
        $user = User::where('role', 'student')->first();

        $this->actingAs($this->teacher)->put("/teacher/students/{$user->id}", [
            'fullName' => 'NEW NAME',
            'section' => '6-STEM-B',
            'pin' => '',
            'gender' => '',
            'parent_email' => '',
        ])->assertRedirect();

        $fresh = $user->fresh();
        $this->assertEquals('NEW NAME', $fresh->name);
        $this->assertTrue(Hash::check('1234', $fresh->pin));
    }

    public function test_students_list_does_not_expose_pin(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload());

        $this->actingAs($this->teacher)->get('/teacher/students')
            ->assertInertia(fn ($page) => $page
                ->component('Teacher/Students')
                ->where('data', fn ($data) => ! array_key_exists('pin', $data['data'][0])));
    }

    public function test_store_rejects_invalid_email_and_gender(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'parent_email' => 'not-an-email',
        ]))->assertSessionHasErrors('parent_email');

        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'gender' => 'other',
        ]))->assertSessionHasErrors('gender');

        $this->assertEquals(0, User::where('role', 'student')->count());
    }

    public function test_store_requires_name_id_and_section(): void
    {
        foreach (['fullName', 'studentID', 'section'] as $field) {
            $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
                $field => '',
            ]))->assertSessionHasErrors($field);
        }

        $this->assertEquals(0, User::where('role', 'student')->count());
    }

    public function test_store_seeds_profile_defaults_and_avatar_by_gender(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'studentID' => 'ID-M', 'gender' => 'male',
        ]));
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'fullName' => 'FEM STUDENT', 'studentID' => 'ID-F', 'gender' => 'female',
        ]));
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'fullName' => 'NO GENDER', 'studentID' => 'ID-X', 'gender' => '',
        ]));

        $male = User::where('student_id', 'ID-M')->first()->student;
        $female = User::where('student_id', 'ID-F')->first()->student;
        $none = User::where('student_id', 'ID-X')->first()->student;

        $this->assertEquals('/images/boy.svg', $male->avatar);
        $this->assertEquals('/images/girl.svg', $female->avatar);
        $this->assertNull($none->avatar);

        foreach ([$male, $female, $none] as $profile) {
            $this->assertEquals(0, $profile->read_level);
            $this->assertEquals(0, $profile->speak_level);
            $this->assertEquals('notStarted', $profile->status);
            $this->assertEquals(0, $profile->points);
        }
    }

    public function test_guest_cannot_add_students(): void
    {
        $this->post('/teacher/addStudent', $this->validPayload())
            ->assertRedirect(route('teacher.login'));

        $this->assertEquals(0, User::where('role', 'student')->count());
    }

    public function test_duplicate_student_name_is_rejected_globally(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'fullName' => 'JUAN DELA CRUZ', 'studentID' => 'ID-1', 'pin' => '1111',
        ]));

        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'fullName' => 'JUAN DELA CRUZ', 'studentID' => 'ID-2', 'pin' => '2222',
        ]))->assertSessionHasErrors('fullName');

        $this->assertEquals(1, User::where('role', 'student')->count());
    }

    public function test_duplicate_student_name_is_case_insensitive_and_trimmed(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'fullName' => 'JUAN DELA CRUZ', 'studentID' => 'ID-1', 'pin' => '1111',
        ]));

        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'fullName' => '  juan dela cruz  ', 'studentID' => 'ID-2', 'pin' => '2222',
        ]))->assertSessionHasErrors('fullName');
    }

    public function test_duplicate_student_name_rejects_internal_whitespace_variants(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'fullName' => 'Dan Monsalve', 'studentID' => 'ID-1', 'pin' => '1111',
        ]));

        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'fullName' => 'Dan   Monsalve', 'studentID' => 'ID-2', 'pin' => '2222',
        ]))->assertSessionHasErrors('fullName');

        $this->assertEquals(1, User::where('role', 'student')->count());
    }

    public function test_update_student_keeps_own_name_but_rejects_other_existing_name(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'fullName' => 'ALPHA', 'studentID' => 'ID-1', 'pin' => '1111',
        ]));
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'fullName' => 'BRAVO', 'studentID' => 'ID-2', 'pin' => '2222',
        ]));

        $alpha = User::where('name', 'ALPHA')->first();
        $bravo = User::where('name', 'BRAVO')->first();

        // keep own name
        $this->actingAs($this->teacher)->put('/teacher/students/'.$alpha->id, [
            'fullName' => 'ALPHA', 'section' => 'X', 'gender' => 'male', 'parent_email' => null,
        ])->assertRedirect();

        // rename to existing
        $this->actingAs($this->teacher)->put('/teacher/students/'.$bravo->id, [
            'fullName' => 'ALPHA', 'section' => 'X', 'gender' => 'male', 'parent_email' => null,
        ])->assertSessionHasErrors('fullName');
    }

    public function test_store_bulk_rejects_duplicate_student_name_in_batch_or_db(): void
    {
        $this->actingAs($this->teacher)->post('/teacher/addStudent', $this->validPayload([
            'fullName' => 'EXISTING', 'studentID' => 'ID-0', 'pin' => '0000',
        ]));

        // duplicate inside batch
        $this->actingAs($this->teacher)->post('/teacher/addStudents', [
            'students' => [
                $this->validPayload(['fullName' => 'SAME', 'studentID' => 'ID-1', 'pin' => '1111']),
                $this->validPayload(['fullName' => 'same', 'studentID' => 'ID-2', 'pin' => '2222']),
            ],
        ])->assertSessionHasErrors('students.1.fullName');

        // duplicate against DB
        $this->actingAs($this->teacher)->post('/teacher/addStudents', [
            'students' => [
                $this->validPayload(['fullName' => 'EXISTING', 'studentID' => 'ID-3', 'pin' => '3333']),
            ],
        ])->assertSessionHasErrors('students.0.fullName');

        $this->assertEquals(1, User::where('role', 'student')->count());
    }
}
