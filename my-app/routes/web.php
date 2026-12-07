<?php

use App\Http\Controllers\ReportController;
use App\Http\Controllers\StudentController;
use App\Http\Controllers\TeacherController;
use App\Http\Controllers\UserController;
use App\Http\Middleware\CheckStudentOnboarding;
use Illuminate\Support\Facades\Route;
use Inertia\Inertia;

Route::middleware('guest')->group(function () {
    Route::get('/', [UserController::class, 'index'])->name('login');
    Route::post('/', [UserController::class, 'login'])->middleware('throttle:30,1');
    Route::get('/teacher/login', [UserController::class, 'teacherLogin'])->name('teacher.login');
    Route::post('/teacher/login', [UserController::class, 'teacherLoginPost'])->middleware('throttle:5,1');
    Route::get('/teacher/register', [UserController::class, 'teacherRegister'])->name('teacher.register');
    Route::post('/teacher/register', [UserController::class, 'teacherRegisterPost'])->middleware('throttle:10,1');
    Route::get('/teacher/forgot-password', [UserController::class, 'teacherForgotPassword'])->name('teacher.password.request');
    Route::post('/teacher/forgot-password', [UserController::class, 'teacherForgotPasswordPost'])->middleware('throttle:5,1')->name('teacher.password.email');
    Route::get('/teacher/reset-password/{token}', [UserController::class, 'teacherResetPassword'])->name('password.reset');
    Route::post('/teacher/reset-password', [UserController::class, 'teacherResetPasswordPost'])->middleware('throttle:5,1')->name('teacher.password.update');
});

// Public legal — guest and auth both can see, no role gate
Route::get('/privacy', fn () => Inertia::render('Legal/Privacy'))->name('privacy');
Route::get('/terms', fn () => Inertia::render('Legal/Terms'))->name('terms');
Route::get('/sitemap.xml', function () {
    return response()->file(public_path('sitemap.xml'));
})->name('sitemap');

// Manual mic/RNNoise A/B harness (no auth, no data — mic needs user gesture anyway)
Route::get('/testing/microphone', fn () => Inertia::render('Testing/Microphone'))->name('testing.microphone');

Route::middleware(['auth'])->group(function () {
    Route::get('/auth/check', function (Illuminate\Http\Request $request) {
        return response()->json(['role' => $request->user()->role]);
    })->name('auth.check');
    Route::post('/logout', [UserController::class, 'logout'])->name('logout');

    Route::prefix('teacher')
        ->name('teacher.')
        ->middleware('role:teacher')
        ->group(function () {
            Route::post('/addStudent', [TeacherController::class, 'store'])->name('addStudent.store');
            Route::post('/addStudents', [TeacherController::class, 'storeBulk'])->name('addStudents.store');

            Route::get('/wordModules', [TeacherController::class, 'wordModules'])->name('wordModules');
            Route::put('/wordModules', [TeacherController::class, 'updateWordModule'])->name('wordModules.update');

            Route::get('/paragraphModules', [TeacherController::class, 'paragraphModules'])->name('paragraphModules');

            Route::put('/paragraphModules', [TeacherController::class, 'updateParagraphModule'])->name('paragraphModules.update');

            Route::get('/dashboard', [TeacherController::class, 'dashboard'])->name('dashboard');
            // ponytail: 10s poll targets for the live teacher views, consumed by
            // hooks/Teacher/useLiveStats.js. All five are watermark-gated, so an
            // unchanged tick costs two cheap queries and returns a tiny
            // {"changed":false}. JSON, not Inertia — a router.get here would
            // replace page props and reset DashboardLayout's search selection on
            // every tick. The hook forwards window.location.search, so these
            // honour the same filters the page rendered.
            Route::get('/live-stats', [TeacherController::class, 'liveStats'])->name('liveStats');
            Route::get('/live-students', [TeacherController::class, 'liveStudents'])->name('liveStudents');
            Route::get('/live-student/{student}', [TeacherController::class, 'liveStudent'])->name('liveStudent');
            Route::get('/live-leaderboards', [TeacherController::class, 'liveLeaderboards'])->name('liveLeaderboards');
            Route::get('/live-badges', [TeacherController::class, 'liveBadges'])->name('liveBadges');
            Route::get('/students', [TeacherController::class, 'students'])->name('students');
            Route::get('/studentDetails/{student}', [TeacherController::class, 'show'])->name('studentDetails.show');
            Route::get('/reports', [ReportController::class, 'reports'])->name('reports');
            Route::post('/reports/send-emails', [ReportController::class, 'sendReportEmails'])->name('reports.sendEmails');
            Route::post('/reports/deadline', [ReportController::class, 'saveDeadline'])->name('reports.deadline');
            Route::put('/reports/parent-email/{id}', [ReportController::class, 'updateParentEmail'])->name('reports.parentEmail');
            Route::get('/reports/export', [ReportController::class, 'exportReports'])->name('reports.export');
            Route::get('/leaderboards', [TeacherController::class, 'leaderboards'])->name('leaderboards');
            Route::get('/badges', [TeacherController::class, 'badges'])->name('badges');
            Route::get('/reports/thank-you', fn () => Inertia::render('Teacher/Thanks'))->name('reports.thanks');
            Route::put('/students/{student}', [TeacherController::class, 'updateStudent'])->name('students.update');
            Route::delete('/students/{student}', [TeacherController::class, 'destroy'])->name('students.destroy');
            Route::get('/settings', [TeacherController::class, 'settings'])->name('settings');
            Route::put('/settings/sender', [TeacherController::class, 'updateSender'])->name('settings.sender');
            Route::put('/settings/password', [TeacherController::class, 'updatePassword'])->name('settings.password');
        });

    Route::prefix('student')
        ->name('student.')
        ->middleware(['role:student', CheckStudentOnboarding::class])
        ->group(function () {
            // Onboarding Routes (now protected by the same middleware to prevent re-entry)
            Route::get('/splashScreen', [StudentController::class, 'splashScreen'])->name('splashScreen');
            Route::get('/avatarSelection', [StudentController::class, 'avatarSelection'])->name('avatarSelection');
            Route::post('/avatar', [StudentController::class, 'updateAvatar'])->name('updateAvatar');
            // Main Application Routes
            Route::get('/dashboard', [StudentController::class, 'dashboard'])->name('dashboard');
            Route::get('/tutorial', [StudentController::class, 'tutorialPage'])->name('tutorial');
            Route::post('/tutorial/skip', [StudentController::class, 'skipTutorial'])->name('tutorial.skip');
            Route::get('/leaderboards', [StudentController::class, 'leaderboards'])->name('leaderboards');
            Route::get('/badges', [StudentController::class, 'badges'])->name('badges');
            Route::get('/readModeLevels', [StudentController::class, 'readModeLevels'])->name('readModeLevels');
            Route::get('/speakModeLevels', [StudentController::class, 'speakModeLevels'])->name('speakModeLevels');
            Route::get('/gameplaySpeakMode/{level}', [StudentController::class, 'gameplaySpeakMode'])->name('gameplaySpeakMode');
            Route::get('/gameplayReadMode/{level}', [StudentController::class, 'gameplayReadMode'])->name('gameplayReadMode');
            Route::post('/saveParagraphProgress', [StudentController::class, 'saveParagraphProgress'])->name('saveParagraphProgress');
            Route::post('/saveWordProgress', [StudentController::class, 'saveWordProgress'])->name('saveWordProgress');
            Route::post('/updateWordMastery', [StudentController::class, 'updateWordMastery'])->name('updateWordMastery');
            Route::post('/updateParagraphMastery', [StudentController::class, 'updateParagraphMastery'])->name('updateParagraphMastery');
            Route::get('/results/{id}', [StudentController::class, 'results'])->name('results');
            Route::get('/deepgram-token', [StudentController::class, 'deepgramToken'])->name('deepgramToken');
        });
});

// ponytail: fallback renders 404 within web middleware so auth()->user()/request()->user() is available — fixes false Go to login
Route::fallback(function (Illuminate\Http\Request $request) {
    return response()->view('errors.404', [], 404);
});
