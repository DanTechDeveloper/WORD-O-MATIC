<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Services\BadgeService;
use Database\Seeders\BadgesSeeder;
use Database\Seeders\CurriculumSeeder;
use Illuminate\Auth\Events\PasswordReset;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Password as PasswordBroker;
use Illuminate\Validation\Rules\Password;
use Inertia\Inertia;
use Inertia\Response as InertiaResponse;
use Symfony\Component\HttpFoundation\Response;

class UserController extends Controller
{
    public function __construct(
        protected BadgeService $badgeService,
    ) {}

    public function logout(Request $request)
    {
        $isTeacher = $request->user()->role === 'teacher';

        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route($isTeacher ? 'teacher.login' : 'login');
    }

    public function index(): InertiaResponse
    {
        return Inertia::render('Auth/Homepage');
    }

    public function teacherLogin(Request $request): Response
    {
        // ponytail: X-Robots-Tag header is belt to <meta robots> suspenders — both cover crawler variants
        $inertia = Inertia::render('Auth/TeacherLogin');
        $response = $inertia->toResponse($request);
        $response->headers->set('X-Robots-Tag', 'noindex, nofollow, noarchive');

        return $response;
    }

    public function teacherLoginPost(Request $request)
    {
        $request->merge(['email' => strtolower(trim((string) $request->input('email', '')))]);

        $request->validate([
            'email' => 'required|email|max:255',
            'password' => 'required|string',
        ]);

        $user = User::where('email', $request->email)
            ->where('role', 'teacher')
            ->first();

        if (! $user || ! Hash::check($request->password, $user->password)) {
            return back()->withErrors([
                'email' => 'Invalid teacher credentials',
            ]);
        }

        Auth::login($user);
        $request->session()->regenerate();

        return redirect()->route('teacher.dashboard')->with('success', 'Logged in successfully.');
    }

    public function teacherRegister(Request $request): Response
    {
        $response = Inertia::render('Auth/TeacherRegister')->toResponse($request);
        $response->headers->set('X-Robots-Tag', 'noindex, nofollow, noarchive');

        return $response;
    }

    public function teacherRegisterPost(Request $request)
    {
        $request->merge([
            'name' => trim((string) $request->input('name', '')),
            'email' => strtolower(trim((string) $request->input('email', ''))),
        ]);

        $data = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|max:255|unique:users,email',
            'password' => ['required', 'confirmed', Password::min(8)],
        ]);

        $user = User::create([
            'name' => trim($data['name']),
            'email' => strtolower(trim($data['email'])),
            'password' => $data['password'], // hashed by model cast
            'role' => 'teacher',
        ]);

        // ponytail: global tutorial (shared level 0) — ensure it exists on fresh envs, same guarantee as badges below
        (new CurriculumSeeder)->seedTutorial();
        (new CurriculumSeeder)->seedForTeacher($user->id, 'A');
        // ponytail: badges are a global catalog (no teacher_id) — ensure the fixed list exists so fresh envs render claimable badges without a manual seed
        (new BadgesSeeder)->run();

        Auth::login($user);
        $request->session()->regenerate();

        return redirect()->route('teacher.dashboard')->with('success', 'Account created successfully.');
    }

    public function teacherForgotPassword(): InertiaResponse
    {
        return Inertia::render('Auth/ForgotPassword');
    }

    public function teacherForgotPasswordPost(Request $request)
    {
        $request->validate(['email' => 'required|email|max:255']);
        $email = strtolower(trim((string) $request->input('email')));

        // Neutral response to avoid account enumeration.
        $user = User::where('email', $email)->where('role', 'teacher')->first();
        if ($user) {
            PasswordBroker::sendResetLink(['email' => $email]);
        }

        return back()->with('success', 'If that email exists, a password reset link has been sent.');
    }

    public function teacherResetPassword(Request $request, string $token): InertiaResponse
    {
        $email = strtolower(trim((string) $request->query('email', '')));
        $user = $email !== ''
            ? User::where('email', $email)->where('role', 'teacher')->first()
            : null;

        return Inertia::render('Auth/ResetPassword', [
            'token' => $token,
            'email' => $email,
            'valid' => $user ? PasswordBroker::tokenExists($user, $token) : false,
        ]);
    }

    public function teacherResetPasswordPost(Request $request)
    {
        $request->merge(['email' => strtolower(trim((string) $request->input('email', '')))]);
        $request->validate([
            'token' => 'required',
            'email' => 'required|email|max:255',
            'password' => ['required', 'confirmed', Password::min(8)],
        ]);

        $status = PasswordBroker::reset(
            $request->only('email', 'password', 'password_confirmation', 'token'),
            function (User $user, string $password) {
                $user->forceFill([
                    'password' => $password, // hashed by model cast
                ])->save();
                event(new PasswordReset($user));
            }
        );

        if ($status === PasswordBroker::PASSWORD_RESET) {
            return redirect()->route('teacher.login')->with('status', __($status));
        }

        return back()->withErrors(['email' => __($status)]);
    }

    public function login(Request $request)
    {
        $request->validate([
            'name' => 'required|string',
            'pin' => 'required|string',
        ]);

        $user = User::where('name', $request->name)
            ->where('role', 'student')
            ->first();

        if (! $user || ! Hash::check($request->pin, $user->pin)) {
            return back()->withErrors([
                'name' => 'Invalid student credentials.',
            ]);
        }

        Auth::login($user);
        $request->session()->regenerate();

        $avatar = $user->student?->avatar;
        $hasAvatar = $avatar && ! in_array($avatar, ['/images/boy.svg', '/images/girl.svg']);

        $awarded = $hasAvatar ? $this->badgeService->checkAllEligibleBadges($user) : [];

        if (! empty($awarded)) {
            return $hasAvatar
                ? redirect()->route('student.dashboard')->with('new_badges', $awarded)
                : redirect()->route('student.splashScreen')->with('new_badges', $awarded);
        }

        return $hasAvatar
            ? redirect()->route('student.dashboard')
            : redirect()->route('student.splashScreen');
    }
}
