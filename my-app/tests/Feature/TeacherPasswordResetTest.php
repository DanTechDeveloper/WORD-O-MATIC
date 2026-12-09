<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Auth\Notifications\ResetPassword;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Notification;
use Illuminate\Support\Facades\Password;
use Tests\TestCase;

class TeacherPasswordResetTest extends TestCase
{
    use RefreshDatabase;

    public function test_forgot_password_page_loads(): void
    {
        $this->get('/teacher/forgot-password')->assertOk();
    }

    public function test_reset_link_is_sent_for_known_email_and_unknown_email_is_neutral(): void
    {
        Notification::fake();
        $user = User::factory()->create(['role' => 'teacher', 'email' => 't@example.com']);

        $this->post('/teacher/forgot-password', ['email' => 't@example.com'])
            ->assertSessionHas('success', 'If that email exists, a password reset link has been sent.');

        Notification::assertSentTo($user, ResetPassword::class);

        Notification::fake();
        $this->post('/teacher/forgot-password', ['email' => 'missing@example.com'])
            ->assertSessionHas('success', 'If that email exists, a password reset link has been sent.'); // neutral, no enumeration
    }

    public function test_password_can_be_reset_with_valid_token(): void
    {
        $user = User::factory()->create(['role' => 'teacher', 'email' => 't@example.com', 'password' => 'oldpass123']);
        $token = Password::createToken($user);

        $this->get(route('password.reset', ['token' => $token, 'email' => 't@example.com']))
            ->assertOk()
            ->assertInertia(fn ($page) => $page
                ->component('Auth/ResetPassword')
                ->where('valid', true)
                ->where('email', 't@example.com')
                ->where('token', $token)
            );

        $this->post('/teacher/reset-password', [
            'token' => $token,
            'email' => 't@example.com',
            'password' => 'NewPass123!',
            'password_confirmation' => 'NewPass123!',
        ])->assertRedirect(route('teacher.login'));

        $this->assertTrue(Hash::check('NewPass123!', $user->fresh()->password));
    }

    public function test_invalid_token_or_bad_input_is_rejected(): void
    {
        $user = User::factory()->create(['role' => 'teacher', 'email' => 't@example.com', 'password' => 'oldpass123']);

        $this->get(route('password.reset', ['token' => 'bad-token', 'email' => 't@example.com']))
            ->assertOk()
            ->assertInertia(fn ($page) => $page
                ->component('Auth/ResetPassword')
                ->where('valid', false)
            );

        $this->post('/teacher/reset-password', [
            'token' => 'bad-token',
            'email' => 't@example.com',
            'password' => 'NewPass123!',
            'password_confirmation' => 'NewPass123!',
        ])->assertSessionHasErrors();

        $this->assertTrue(Hash::check('oldpass123', $user->fresh()->password));

        $this->post('/teacher/forgot-password', ['email' => 'not-an-email'])->assertSessionHasErrors('email');
    }

    public function test_expired_or_used_reset_link_is_invalid(): void
    {
        $user = User::factory()->create(['role' => 'teacher', 'email' => 't@example.com', 'password' => 'oldpass123']);
        $token = Password::createToken($user);

        DB::table('password_reset_tokens')->where('email', 't@example.com')->update([
            'created_at' => now()->subMinutes(config('auth.passwords.users.expire', 60) + 1),
        ]);

        $this->get(route('password.reset', ['token' => $token, 'email' => 't@example.com']))
            ->assertOk()
            ->assertInertia(fn ($page) => $page
                ->component('Auth/ResetPassword')
                ->where('valid', false)
            );

        // Used token: reset succeeds, then the same link is dead.
        DB::table('password_reset_tokens')->where('email', 't@example.com')->update(['created_at' => now()]);
        $freshToken = Password::createToken($user);
        $this->post('/teacher/reset-password', [
            'token' => $freshToken,
            'email' => 't@example.com',
            'password' => 'NewPass123!',
            'password_confirmation' => 'NewPass123!',
        ])->assertRedirect(route('teacher.login'));

        $this->get(route('password.reset', ['token' => $freshToken, 'email' => 't@example.com']))
            ->assertOk()
            ->assertInertia(fn ($page) => $page
                ->component('Auth/ResetPassword')
                ->where('valid', false)
            );
    }
}
