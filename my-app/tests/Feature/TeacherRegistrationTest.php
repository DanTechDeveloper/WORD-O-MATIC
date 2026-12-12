<?php

namespace Tests\Feature;

use App\Models\Badges;
use App\Models\ParagraphModule;
use App\Models\User;
use App\Models\WordModule;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class TeacherRegistrationTest extends TestCase
{
    use RefreshDatabase;

    public function test_guest_can_view_teacher_register_page(): void
    {
        $this->get('/teacher/register')->assertOk();
    }

    public function test_teacher_can_register_and_get_own_workspace(): void
    {
        $res = $this->post('/teacher/register', [
            'name' => 'Teacher One',
            'email' => 'one@example.com',
            'password' => 'Password123!',
            'password_confirmation' => 'Password123!',
        ]);

        $res->assertRedirect(route('teacher.dashboard'));
        $res->assertSessionHas('success', 'Account created successfully.');
        $this->assertAuthenticated();
        $user = User::where('email', 'one@example.com')->first();
        $this->assertNotNull($user);
        $this->assertSame('teacher', $user->role);
        $this->assertSame('one@example.com', $user->email);
        $this->assertSame(10, WordModule::where('teacher_id', $user->id)->where('is_tutorial', false)->count());
        $this->assertSame(17, Badges::count());
        $this->assertSame(6, Badges::where('mode', 'shared')->count());
        $this->assertSame(1, WordModule::where('is_tutorial', true)->whereNull('teacher_id')->count());
        $this->assertSame(1, ParagraphModule::where('is_tutorial', true)->whereNull('teacher_id')->count());
        $this->assertSame(5, WordModule::where('is_tutorial', true)->first()->words()->count());
    }

    public function test_registration_requires_email_name_and_valid_password(): void
    {
        $this->post('/teacher/register', [])->assertSessionHasErrors(['name','email','password']);

        $this->post('/teacher/register', [
            'name' => 'T', 'email' => 'bad', 'password' => 'short', 'password_confirmation' => 'short',
        ])->assertSessionHasErrors(['email','password']);
    }

    public function test_registration_rejects_duplicate_email_and_ignores_role(): void
    {
        User::factory()->create(['role' => 'teacher', 'email' => 'taken@example.com']);

        $this->post('/teacher/register', [
            'name' => 'T2', 'email' => 'TAKEN@example.com',
            'password' => 'Password123!', 'password_confirmation' => 'Password123!', 'role' => 'student',
        ])->assertSessionHasErrors(['email']);

        $this->assertDatabaseMissing('users', ['name' => 'T2']);
    }

    public function test_authenticated_teacher_is_redirected_from_register(): void
    {
        $teacher = User::factory()->create(['role' => 'teacher']);
        $this->actingAs($teacher)->get('/teacher/register')->assertRedirect();
    }
}
