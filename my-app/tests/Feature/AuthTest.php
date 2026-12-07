<?php

namespace Tests\Feature;

use App\Models\StudentProfile;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    // ─── TEACHER LOGIN ──────────────────────────────────────────────

    public function test_teacher_login_successful(): void
    {
        // Arrange: gumawa ng teacher account
        User::factory()->create([
            'email' => 'admin@example.com',
            'password' => 'password',
            'role' => 'teacher',
        ]);

        // Act: i-submit ang login form — email is normalized before lookup
        $response = $this->post('/teacher/login', [
            'email' => 'ADMIN@Example.com',
            'password' => 'password',
        ]);

        // Assert: na-redirect sa dashboard at naka-login
        $response->assertRedirect(route('teacher.dashboard'));
        $response->assertSessionHas('success', 'Logged in successfully.');
        $this->assertAuthenticated();
    }

    public function test_teacher_login_fails_with_wrong_password(): void
    {
        User::factory()->create([
            'email' => 'admin@example.com',
            'password' => 'password',
            'role' => 'teacher',
        ]);

        $response = $this->post('/teacher/login', [
            'email' => 'admin@example.com',
            'password' => 'wrongpass',
        ]);

        // Dapat hindi na-authenticate at may error
        $response->assertSessionHasErrors('email');
        $this->assertGuest();
    }

    public function test_teacher_logout_redirects_to_teacher_login(): void
    {
        $teacher = User::factory()->create(['role' => 'teacher']);

        $this->actingAs($teacher)->post('/logout')
            ->assertRedirect(route('teacher.login'));

        $this->assertGuest();
    }

    // ─── STUDENT LOGIN ──────────────────────────────────────────────

    public function test_student_can_login_with_name_and_pin(): void
    {
        // Arrange: student + profile na may avatar
        $user = User::factory()->create([
            'name' => 'Test Student',
            'pin' => '1234',
            'role' => 'student',
        ]);
        StudentProfile::factory()->for($user)->create([
            'avatar' => '/images/avatars/juan/head.png',
        ]);

        // Act: mag-login
        $response = $this->post('/', [
            'name' => 'Test Student',
            'pin' => '1234',
        ]);

        // May avatar → diretso dashboard
        $response->assertRedirect(route('student.dashboard'));
        $this->assertAuthenticated();
    }

    public function test_student_redirected_to_onboarding_when_no_avatar(): void
    {
        $user = User::factory()->create([
            'name' => 'Newbie',
            'pin' => '1234',
            'role' => 'student',
        ]);
        StudentProfile::factory()->for($user)->create([
            'avatar' => null,
        ]);

        $response = $this->post('/', [
            'name' => 'Newbie',
            'pin' => '1234',
        ]);

        // Walang avatar → onboarding muna
        $response->assertRedirect(route('student.splashScreen'));
    }

    public function test_student_logout_redirects_to_homepage(): void
    {
        $student = User::factory()->create(['role' => 'student']);

        $this->actingAs($student)->post('/logout')
            ->assertRedirect(route('login'));

        $this->assertGuest();
    }

    // ─── ROLE-BASED ACCESS ──────────────────────────────────────────

    public function test_student_cannot_access_teacher_page(): void
    {
        $user = User::factory()->create([
            'role' => 'student',
        ]);
        StudentProfile::factory()->for($user)->create([
            'avatar' => '/images/avatars/juan/head.png',
        ]);

        // Login as student
        $this->actingAs($user);

        // Subukan pumasok sa teacher reports
        $response = $this->get(route('teacher.reports'));

        // Dapat ma-redirect sa student dashboard (hindi 403)
        $response->assertRedirect(route('student.dashboard'));
    }

    public function test_teacher_cannot_access_student_page(): void
    {
        $teacher = User::factory()->create([
            'role' => 'teacher',
        ]);

        $this->actingAs($teacher);

        $response = $this->get(route('student.dashboard'));

        $response->assertRedirect(route('teacher.dashboard'));
    }

    public function test_guest_is_redirected_to_login(): void
    {
        // Hindi naka-login, diretso sa student login page
        $response = $this->get('/student/dashboard');

        $response->assertRedirect('/');
    }

    public function test_logged_in_users_always_land_on_their_dashboard(): void
    {
        $teacher = User::factory()->create(['role' => 'teacher']);

        $this->actingAs($teacher)->get('/')->assertRedirect(route('teacher.dashboard'));
        $this->actingAs($teacher)->get('/teacher/login')->assertRedirect(route('teacher.dashboard'));

        $student = User::factory()->create(['role' => 'student']);
        StudentProfile::factory()->for($student)->create([
            'avatar' => '/images/avatars/juan/head.png',
        ]);

        $this->actingAs($student)->get('/')->assertRedirect(route('student.dashboard'));
    }

    public function test_session_lifetime_is_effectively_until_logout(): void
    {
        $this->assertGreaterThanOrEqual(525600, (int) config('session.lifetime'));
    }
}
