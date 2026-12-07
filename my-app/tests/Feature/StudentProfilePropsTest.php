<?php

namespace Tests\Feature;

use App\Models\StudentProfile;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class StudentProfilePropsTest extends TestCase
{
    use RefreshDatabase;

    public function test_student_shared_props_include_section(): void
    {
        $student = User::factory()->create(['role' => 'student']);
        StudentProfile::factory()->for($student)->create([
            'section' => 'Grade 4 - A',
            'avatar' => '/images/avatars/leo/head.png',
        ]);

        $this->actingAs($student)
            ->get('/student/dashboard')
            ->assertInertia(fn ($page) => $page
                ->where('auth.user.student.section', 'Grade 4 - A')
            );
    }
}
