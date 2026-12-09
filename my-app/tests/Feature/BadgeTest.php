<?php

namespace Tests\Feature;

use App\Models\Badges;
use App\Models\GameSession;
use App\Models\ParagraphModule;
use App\Models\ParagraphWord;
use App\Models\Setting;
use App\Models\StudentBadges;
use App\Models\StudentParagraphMastery;
use App\Models\StudentParagraphProgress;
use App\Models\StudentProfile;
use App\Models\StudentWordProgress;
use App\Models\User;
use App\Models\Word;
use App\Models\WordModule;
use App\Services\BadgeService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class BadgeTest extends TestCase
{
    use RefreshDatabase;

    private function seedBadges(): void
    {
        $badges = [
            [
                'name' => 'Profile Pioneer',
                'slug' => 'profile-pioneer',
                'description' => 'Looking sharp! Awarded for successfully personalizing your profile with an avatar.',
                'requirement' => 'Upload your first profile avatar.',
                'metric' => 'action',
                'operator' => '=',
                'threshold_score' => null,
                'icon' => 'person',
            ],
            [
                'name' => 'Tutorial Complete',
                'slug' => 'tutorial-complete',
                'description' => 'Welcome aboard! Awarded for successfully completing the introductory guide.',
                'requirement' => 'Finish the student tutorial guide.',
                'metric' => 'action',
                'operator' => '=',
                'threshold_score' => null,
                'icon' => 'rocket_launch',
            ],
            [
                'name' => 'First Steps',
                'slug' => 'first-steps',
                'description' => 'Great start! You have accumulated your first 5 total points.',
                'requirement' => 'Reach 5 total points.',
                'metric' => 'total_points',
                'operator' => '>=',
                'threshold_score' => 5,
                'icon' => 'eco',
            ],
            [
                'name' => 'Word Master',
                'slug' => 'word-master',
                'description' => 'Recognized for mastering words across modules by earning 30 total points.',
                'requirement' => 'Reach 30 total points.',
                'metric' => 'total_points',
                'operator' => '>=',
                'threshold_score' => 30,
                'icon' => 'emoji_events',
            ],
        ];

        foreach ($badges as $badge) {
            Badges::create($badge);
        }
    }

    private function hasBadge(User $user, string $slug): bool
    {
        return StudentBadges::where('user_id', $user->id)
            ->whereHas('badge', fn ($q) => $q->where('slug', $slug))
            ->exists();
    }

    public function test_student_with_avatar_gets_profile_pioneer_on_login(): void
    {
        $this->seedBadges();

        $user = User::factory()->create([
            'name' => 'Test Student',
            'pin' => '1234',
            'role' => 'student',
        ]);
        StudentProfile::factory()->for($user)->create([
            'avatar' => '/images/avatars/juan/head.png',
        ]);

        $this->post('/', [
            'name' => 'Test Student',
            'pin' => '1234',
        ]);

        $this->assertTrue($this->hasBadge($user, 'profile-pioneer'));
    }

    public function test_student_without_custom_avatar_does_not_get_badge(): void
    {
        $this->seedBadges();

        $user = User::factory()->create([
            'name' => 'No Avatar',
            'pin' => '1234',
            'role' => 'student',
        ]);
        StudentProfile::factory()->for($user)->create([
            'avatar' => null,
        ]);

        $this->post('/', [
            'name' => 'No Avatar',
            'pin' => '1234',
        ]);

        $this->assertFalse($this->hasBadge($user, 'profile-pioneer'));
    }

    public function test_profile_pioneer_badge_not_duplicated_on_relogin(): void
    {
        $this->seedBadges();

        $user = User::factory()->create([
            'name' => 'Repeat Login',
            'pin' => '1234',
            'role' => 'student',
        ]);
        StudentProfile::factory()->for($user)->create([
            'avatar' => '/images/avatars/kyle/head.png',
        ]);

        $this->post('/', ['name' => 'Repeat Login', 'pin' => '1234']);
        $this->post('/', ['name' => 'Repeat Login', 'pin' => '1234']);

        $this->assertSame(1, StudentBadges::where('user_id', $user->id)->count());
    }

    public function test_student_gets_tutorial_complete_on_login(): void
    {
        $this->seedBadges();

        $user = User::factory()->create([
            'name' => 'Tutorial Done',
            'pin' => '1234',
            'role' => 'student',
        ]);
        StudentProfile::factory()->for($user)->create([
            'avatar' => '/images/avatars/ana/head.png',
            'tutorial_completed_at' => now(),
        ]);

        $this->post('/', [
            'name' => 'Tutorial Done',
            'pin' => '1234',
        ]);

        $this->assertTrue($this->hasBadge($user, 'tutorial-complete'));
    }

    public function test_student_does_not_get_tutorial_complete_on_login_after_deadline(): void
    {
        $this->seedBadges();
        Setting::setValue('report_deadline', now()->subMinute()->format('Y-m-d H:i:s'));

        $user = User::factory()->create([
            'name' => 'Tutorial Late',
            'pin' => '1234',
            'role' => 'student',
        ]);
        StudentProfile::factory()->for($user)->create([
            'avatar' => '/images/avatars/ana/head.png',
            'tutorial_completed_at' => now(),
        ]);

        $this->post('/', [
            'name' => 'Tutorial Late',
            'pin' => '1234',
        ]);

        $this->assertFalse($this->hasBadge($user, 'tutorial-complete'));
    }

    public function test_student_with_avatar_does_not_get_profile_pioneer_on_login_after_deadline(): void
    {
        $this->seedBadges();
        Setting::setValue('report_deadline', now()->subMinute()->format('Y-m-d H:i:s'));

        $user = User::factory()->create([
            'name' => 'Avatar Late',
            'pin' => '1234',
            'role' => 'student',
        ]);
        StudentProfile::factory()->for($user)->create([
            'avatar' => '/images/avatars/juan/head.png',
        ]);

        $this->post('/', [
            'name' => 'Avatar Late',
            'pin' => '1234',
        ])->assertSessionMissing('new_badges');

        $this->assertFalse($this->hasBadge($user, 'profile-pioneer'));
    }

    public function test_student_gets_first_steps_on_login(): void
    {
        $this->seedBadges();

        $user = User::factory()->create([
            'name' => 'Point Earner',
            'pin' => '1234',
            'role' => 'student',
        ]);
        StudentProfile::factory()->for($user)->create([
            'avatar' => '/images/avatars/leo/head.png',
            'points' => 10,
        ]);

        $this->post('/', [
            'name' => 'Point Earner',
            'pin' => '1234',
        ]);

        $this->assertTrue($this->hasBadge($user, 'first-steps'));
    }

    public function test_student_gets_word_master_on_login(): void
    {
        $this->seedBadges();

        $user = User::factory()->create([
            'name' => 'Word Master',
            'pin' => '1234',
            'role' => 'student',
        ]);
        StudentProfile::factory()->for($user)->create([
            'avatar' => '/images/avatars/zoe/head.png',
            'points' => 55,
            'wordBlastAcc' => 85,
            'storyQuestAcc' => 0,
        ]);

        $this->post('/', [
            'name' => 'Word Master',
            'pin' => '1234',
        ]);

        $this->assertTrue($this->hasBadge($user, 'word-master'));
        $this->assertTrue($this->hasBadge($user, 'first-steps'));
    }

    public function test_student_gets_clear_speaker_on_login(): void
    {
        $this->seedBadges();

        Badges::create([
            'name' => 'Clear Speaker',
            'slug' => 'clear-speaker',
            'description' => 'Earned by achieving 80% accuracy in a single game.',
            'requirement' => 'Get 80% accuracy or higher.',
            'metric' => 'accuracy',
            'operator' => '>=',
            'threshold_score' => 80,
            'icon' => 'mic',
        ]);

        $user = User::factory()->create([
            'name' => 'High Accuracy',
            'pin' => '1234',
            'role' => 'student',
        ]);
        StudentProfile::factory()->for($user)->create([
            'avatar' => '/images/avatars/sam/head.png',
            'points' => 0,
            'wordBlastAcc' => 82,
            'storyQuestAcc' => 70,
        ]);

        $this->post('/', [
            'name' => 'High Accuracy',
            'pin' => '1234',
        ]);

        $this->assertTrue($this->hasBadge($user, 'clear-speaker'));
    }

    public function test_update_avatar_awards_profile_pioneer(): void
    {
        $this->seedBadges();

        $user = User::factory()->create([
            'name' => 'Avatar Changer',
            'pin' => '1234',
            'role' => 'student',
        ]);
        StudentProfile::factory()->for($user)->create([
            'avatar' => '/images/boy.svg',
        ]);

        $this->actingAs($user)
            ->post(route('student.updateAvatar'), [
                'avatar_url' => '/images/avatars/sam/head.png',
            ]);

        $this->assertTrue($this->hasBadge($user, 'profile-pioneer'));
    }

    private function seedGameplayBadges(): void
    {
        $extra = [
            ['name' => 'On Fire', 'slug' => 'on-fire', 'description' => 'Got 3 correct in a row.', 'requirement' => 'Get a 3-game streak.', 'metric' => 'streak', 'operator' => '>=', 'threshold_score' => 3, 'icon' => 'local_fire_department'],
            ['name' => 'Blazing Streak', 'slug' => 'blazing-streak', 'description' => 'Got 5 correct in a row.', 'requirement' => 'Get a 5-game streak.', 'metric' => 'streak', 'operator' => '>=', 'threshold_score' => 5, 'icon' => 'whatshot'],
            ['name' => 'Unstoppable', 'slug' => 'unstoppable', 'description' => 'Got 10 correct in a row.', 'requirement' => 'Get a 10-game streak.', 'metric' => 'streak', 'operator' => '>=', 'threshold_score' => 10, 'icon' => 'bolt'],
            ['name' => 'Clear Speaker', 'slug' => 'clear-speaker', 'description' => 'Achieved 80% accuracy.', 'requirement' => 'Get 80% accuracy or higher.', 'metric' => 'accuracy', 'operator' => '>=', 'threshold_score' => 80, 'icon' => 'mic'],
            ['name' => 'Perfect Round', 'slug' => 'perfect-round', 'description' => 'Flawless 100% accuracy.', 'requirement' => 'Get 100% accuracy.', 'metric' => 'accuracy', 'operator' => '>=', 'threshold_score' => 100, 'icon' => 'workspace_premium'],
        ];

        foreach ($extra as $badge) {
            Badges::create($badge);
        }
    }

    private function makeWordModule(int $level = 1, int $words = 10, ?int $teacherId = null): WordModule
    {
        $module = WordModule::create(['level' => $level, 'title' => "Level {$level}", 'teacher_id' => $teacherId]);
        foreach (range(1, $words) as $i) {
            Word::create(['word_module_id' => $module->id, 'word' => "w{$i}", 'position' => $i]);
        }

        return $module;
    }

    private function makeStudent(string $name): array
    {
        $user = User::factory()->create(['name' => $name, 'pin' => '1234', 'role' => 'student']);
        StudentProfile::factory()->for($user)->create([
            'avatar' => '/images/avatars/sam/head.png',
            'points' => 0,
            'wordBlastAcc' => 0,
            'storyQuestAcc' => 0,
        ]);

        return [$user, $user->student];
    }

    // ponytail: cumulative — 10/10 now awards every tier <= value so 7/5 can't stay locked
    public function test_perfect_first_level_awards_expected_badge_set(): void
    {
        $this->seedBadges();
        $this->seedGameplayBadges();

        $module = $this->makeWordModule(1, 10);
        [$user] = $this->makeStudent('Perfect First Level');

        $student = $user->student;
        $student->update(['points' => 10, 'wordBlastAcc' => 100, 'read_level' => 2, 'status' => 'onTrack']);

        $session = GameSession::create([
            'user_id' => $user->id,
            'module_id' => $module->id,
            'module_type' => 'word',
            'score' => 10,
            'accuracy' => 100,
            'streak' => 10,
        ]);

        $badgeService = new BadgeService;
        $awarded = $badgeService->checkGameplayBadges($user, $session->id, 100.0);

        $slugs = collect($awarded)->map(fn ($b) => $b->slug)->sort()->values()->all();

        $this->assertSame(
            ['blazing-streak', 'clear-speaker', 'first-steps', 'on-fire', 'perfect-round', 'unstoppable'],
            $this->normalize($slugs),
            'A perfect 10/10 first level should award every tier <= value (cumulative fix for 7/5 locked).'
        );
    }

    public function test_partial_streak_only_awards_lower_tier_badges(): void
    {
        $this->seedBadges();
        $this->seedGameplayBadges();

        $module = $this->makeWordModule(1, 10);
        [$user] = $this->makeStudent('Partial Streak');

        $student = $user->student;
        $student->update(['points' => 5, 'wordBlastAcc' => 90, 'read_level' => 1, 'status' => 'in_progress']);

        $session = GameSession::create([
            'user_id' => $user->id,
            'module_id' => $module->id,
            'module_type' => 'word',
            'score' => 10,
            'accuracy' => 90,
            'streak' => 5,
        ]);

        $badgeService = new BadgeService;
        $awarded = $badgeService->checkGameplayBadges($user, $session->id, 90.0);

        $this->assertCount(4, $awarded);
        $this->assertTrue($this->hasBadge($user, 'on-fire'));
        $this->assertTrue($this->hasBadge($user, 'blazing-streak'));
        $this->assertTrue($this->hasBadge($user, 'clear-speaker'));
        $this->assertTrue($this->hasBadge($user, 'first-steps'));
        $this->assertFalse($this->hasBadge($user, 'unstoppable'));
        $this->assertFalse($this->hasBadge($user, 'perfect-round'));
    }

    private function normalize(array $slugs): array
    {
        $sorted = $slugs;
        sort($sorted);

        return array_values($sorted);
    }

    private function seedCompletionBadges(): void
    {
        foreach ([
            ['name' => 'Word Blast Finisher', 'slug' => 'word-blast-finisher', 'description' => 'All word modules done.', 'requirement' => 'Complete 100% of word modules.', 'metric' => 'word_completion', 'operator' => '>=', 'threshold_score' => 100, 'icon' => 'sports_esports'],
            ['name' => 'Story Quest Finisher', 'slug' => 'story-finisher', 'description' => 'All paragraph modules done.', 'requirement' => 'Complete 100% of paragraph modules.', 'metric' => 'paragraph_completion', 'operator' => '>=', 'threshold_score' => 100, 'icon' => 'auto_stories'],
        ] as $badge) {
            Badges::create($badge);
        }
    }

    public function test_award_onboarding_badge_returns_badge_shape(): void
    {
        $this->seedBadges();
        [$user] = $this->makeStudent('Onboarding Shape');

        $awarded = (new BadgeService)->awardOnboardingBadge($user, 'profile-pioneer');

        $this->assertSame('Profile Pioneer', $awarded['name']);
        $this->assertSame('profile-pioneer', $awarded['slug']);
        $this->assertSame('person', $awarded['icon']);
        $this->assertNotEmpty($awarded['description']);
        $this->assertTrue($this->hasBadge($user, 'profile-pioneer'));
        $this->assertNotNull(StudentBadges::where('user_id', $user->id)->first()->earned_at);
    }

    public function test_award_onboarding_badge_unknown_slug_returns_null(): void
    {
        [$user] = $this->makeStudent('Onboarding Unknown');

        $this->assertNull((new BadgeService)->awardOnboardingBadge($user, 'does-not-exist'));
    }

    public function test_award_onboarding_badge_already_earned_returns_null(): void
    {
        $this->seedBadges();
        [$user] = $this->makeStudent('Onboarding Repeat');

        $service = new BadgeService;
        $service->awardOnboardingBadge($user, 'profile-pioneer');

        $this->assertNull($service->awardOnboardingBadge($user, 'profile-pioneer'));
        $this->assertSame(1, StudentBadges::where('user_id', $user->id)->count());
    }

    public function test_check_all_eligible_no_student_profile_returns_empty(): void
    {
        $this->seedBadges();
        $user = User::factory()->create(['name' => 'No Profile', 'role' => 'student']);

        $this->assertSame([], (new BadgeService)->checkAllEligibleBadges($user));
    }

    public function test_check_all_eligible_awards_action_badges(): void
    {
        $this->seedBadges();
        [$user] = $this->makeStudent('Action Badges');
        $user->student->update(['tutorial_completed_at' => now()]);

        $awarded = (new BadgeService)->checkAllEligibleBadges($user);
        $slugs = collect($awarded)->pluck('slug')->sort()->values()->all();

        $this->assertSame(['profile-pioneer', 'tutorial-complete'], $slugs);
    }

    public function test_check_all_eligible_does_not_award_tutorial_complete_after_deadline(): void
    {
        $this->seedBadges();
        Setting::setValue('report_deadline', now()->subMinute()->format('Y-m-d H:i:s'));
        [$user] = $this->makeStudent('Late Tutorial');
        $user->student->update(['tutorial_completed_at' => now()]);

        $awarded = (new BadgeService)->checkAllEligibleBadges($user);
        $slugs = collect($awarded)->pluck('slug')->all();

        $this->assertNotContains('tutorial-complete', $slugs);
        $this->assertFalse($this->hasBadge($user, 'tutorial-complete'));
        $this->assertNotContains('profile-pioneer', $slugs);
        $this->assertFalse($this->hasBadge($user, 'profile-pioneer'));
    }

    public function test_check_all_eligible_does_not_award_any_badges_after_deadline(): void
    {
        $this->seedBadges();
        Setting::setValue('report_deadline', now()->subMinute()->format('Y-m-d H:i:s'));
        [$user] = $this->makeStudent('All Frozen');
        $user->student->update([
            'points' => 100,
            'tutorial_completed_at' => now(),
            'wordBlastAcc' => 100,
            'storyQuestAcc' => 100,
        ]);

        $awarded = (new BadgeService)->checkAllEligibleBadges($user);

        $this->assertSame([], $awarded);
        $this->assertSame(0, StudentBadges::where('user_id', $user->id)->count());
    }

    public function test_award_onboarding_badge_returns_null_after_deadline(): void
    {
        $this->seedBadges();
        Setting::setValue('report_deadline', now()->subMinute()->format('Y-m-d H:i:s'));
        [$user] = $this->makeStudent('Pioneer Late');

        $result = (new BadgeService)->awardOnboardingBadge($user, 'profile-pioneer');

        $this->assertNull($result);
        $this->assertFalse($this->hasBadge($user, 'profile-pioneer'));
    }

    public function test_check_gameplay_badges_returns_empty_after_deadline(): void
    {
        $this->seedBadges();
        Setting::setValue('report_deadline', now()->subMinute()->format('Y-m-d H:i:s'));
        [$user] = $this->makeStudent('Gameplay Late');
        $user->student->update(['points' => 100, 'wordBlastAcc' => 100, 'storyQuestAcc' => 100]);

        $awarded = (new BadgeService)->checkGameplayBadges($user, 999, 100.0);

        $this->assertSame([], $awarded);
        $this->assertSame(0, StudentBadges::where('user_id', $user->id)->count());
    }

    public function test_check_all_eligible_default_avatar_does_not_award_profile_pioneer(): void
    {
        $this->seedBadges();
        $user = User::factory()->create(['name' => 'Default Avatar', 'role' => 'student']);
        StudentProfile::factory()->for($user)->create([
            'avatar' => '/images/boy.svg',
            'tutorial_completed_at' => now(),
        ]);

        $awarded = (new BadgeService)->checkAllEligibleBadges($user);
        $slugs = collect($awarded)->pluck('slug')->all();

        $this->assertNotContains('profile-pioneer', $slugs);
        $this->assertContains('tutorial-complete', $slugs);
        $this->assertFalse($this->hasBadge($user, 'profile-pioneer'));
    }

    public function test_check_all_eligible_awards_points_badges(): void
    {
        $this->seedBadges();
        [$user] = $this->makeStudent('Point Badges');
        $user->student->update(['points' => 55]);

        $awarded = (new BadgeService)->checkAllEligibleBadges($user);
        $slugs = collect($awarded)->pluck('slug')->sort()->values()->all();

        $this->assertSame(['first-steps', 'profile-pioneer', 'word-master'], $slugs);
    }

    public function test_check_all_eligible_accuracy_uses_max_of_both_accuracies(): void
    {
        $this->seedBadges();
        $this->seedGameplayBadges();
        [$user] = $this->makeStudent('Max Accuracy');
        $user->student->update(['wordBlastAcc' => 70, 'storyQuestAcc' => 90]);

        (new BadgeService)->checkAllEligibleBadges($user);

        $this->assertTrue($this->hasBadge($user, 'clear-speaker'));
    }

    public function test_check_all_eligible_streak_ignores_deadline_hit_sessions(): void
    {
        $this->seedBadges();
        $this->seedGameplayBadges();
        $module = $this->makeWordModule(1, 10);
        [$user] = $this->makeStudent('Streak Excl');

        GameSession::create([
            'user_id' => $user->id, 'module_id' => $module->id, 'module_type' => 'word',
            'score' => 8, 'accuracy' => 80, 'streak' => 6, 'is_deadline_hit' => false,
        ]);
        GameSession::create([
            'user_id' => $user->id, 'module_id' => $module->id, 'module_type' => 'word',
            'score' => 12, 'accuracy' => 100, 'streak' => 12, 'is_deadline_hit' => true,
        ]);

        (new BadgeService)->checkAllEligibleBadges($user);

        $this->assertTrue($this->hasBadge($user, 'on-fire'));
        $this->assertTrue($this->hasBadge($user, 'blazing-streak'));
        $this->assertFalse($this->hasBadge($user, 'unstoppable'));
    }

    public function test_check_all_eligible_word_finisher_requires_full_completion(): void
    {
        $this->seedBadges();
        $this->seedCompletionBadges();
        [$user] = $this->makeStudent('Word Finisher');

        $module1 = $this->makeWordModule(1, 5);
        $module2 = $this->makeWordModule(2, 5);

        StudentWordProgress::create([
            'user_id' => $user->id, 'word_module_id' => $module1->id, 'words_smashed' => 5, 'status' => 'completed',
        ]);
        StudentWordProgress::create([
            'user_id' => $user->id, 'word_module_id' => $module2->id, 'words_smashed' => 3, 'status' => 'in_progress',
        ]);

        (new BadgeService)->checkAllEligibleBadges($user);
        $this->assertFalse($this->hasBadge($user, 'word-blast-finisher'));

        StudentWordProgress::where('user_id', $user->id)->where('word_module_id', $module2->id)
            ->update(['words_smashed' => 5, 'status' => 'completed']);

        (new BadgeService)->checkAllEligibleBadges($user);
        $this->assertTrue($this->hasBadge($user, 'word-blast-finisher'));
    }

    public function test_check_all_eligible_paragraph_finisher(): void
    {
        $this->seedBadges();
        $this->seedCompletionBadges();
        [$user] = $this->makeStudent('Para Finisher');

        $module = ParagraphModule::create(['level' => 1, 'title' => 'Level 1', 'content' => 'a b c d e']);
        foreach (['a', 'b', 'c', 'd', 'e'] as $i => $w) {
            $pw = ParagraphWord::create(['paragraph_module_id' => $module->id, 'word' => $w, 'position' => $i + 1]);
            \App\Models\StudentParagraphMastery::create(['user_id' => $user->id, 'paragraph_word_id' => $pw->id, 'status' => 'mastered', 'failed_attempts' => 0]);
        }

        (new BadgeService)->checkAllEligibleBadges($user);

        $this->assertTrue($this->hasBadge($user, 'story-finisher'));
    }

    public function test_check_all_eligible_tutorial_does_not_count_toward_completion(): void
    {
        $this->seedBadges();
        $this->seedCompletionBadges();
        [$user] = $this->makeStudent('Tutorial Excl');

        $tutorial = WordModule::create(['level' => 0, 'title' => 'Tutorial', 'is_tutorial' => true]);
        foreach (range(1, 5) as $i) {
            Word::create(['word_module_id' => $tutorial->id, 'word' => "t{$i}", 'position' => $i]);
        }
        $module = $this->makeWordModule(1, 10);

        StudentWordProgress::create([
            'user_id' => $user->id, 'word_module_id' => $tutorial->id, 'words_smashed' => 10, 'status' => 'completed',
        ]);

        $service = new BadgeService;
        $this->assertSame(0.0, $service->calculateModuleCompletion($user, 'word'));

        $service->checkAllEligibleBadges($user);
        $this->assertFalse($this->hasBadge($user, 'word-blast-finisher'));

        StudentWordProgress::create([
            'user_id' => $user->id, 'word_module_id' => $module->id, 'words_smashed' => 10, 'status' => 'completed',
        ]);

        $service->checkAllEligibleBadges($user);
        $this->assertTrue($this->hasBadge($user, 'word-blast-finisher'));
    }

    public function test_check_all_eligible_no_duplicates_on_second_call(): void
    {
        $this->seedBadges();
        [$user] = $this->makeStudent('No Dup');
        $user->student->update(['points' => 55]);

        (new BadgeService)->checkAllEligibleBadges($user);
        $second = (new BadgeService)->checkAllEligibleBadges($user);

        $this->assertSame([], $second);
        $this->assertSame(3, StudentBadges::where('user_id', $user->id)->count());
    }

    // ponytail: regression lock for BF15 — an empty non-tutorial curriculum
    // must NOT award the finisher badges (was 100% completion, free badges).
    public function test_check_all_eligible_empty_curriculum_does_not_award_finishers(): void
    {
        $this->seedBadges();
        $this->seedCompletionBadges();
        [$user] = $this->makeStudent('Empty Curriculum');

        (new BadgeService)->checkAllEligibleBadges($user);

        $this->assertFalse($this->hasBadge($user, 'word-blast-finisher'));
        $this->assertFalse($this->hasBadge($user, 'story-finisher'));
    }

    public function test_meets_threshold_operator_variants(): void
    {
        // ponytail C+D: operator dropped + tier (highest per metric) — only highest qualifies per metric
        Badges::create(['name' => 'GT Five', 'slug' => 'gt-five', 'description' => 'd', 'metric' => 'total_points', 'threshold_score' => 5, 'icon' => 'x']);
        Badges::create(['name' => 'EQ Ten', 'slug' => 'eq-ten', 'description' => 'd', 'metric' => 'total_points', 'threshold_score' => 10, 'icon' => 'x']);
        Badges::create(['name' => 'LTE Twelve', 'slug' => 'lte-twelve', 'description' => 'd', 'metric' => 'total_points', 'threshold_score' => 12, 'icon' => 'x']);
        Badges::create(['name' => 'Weird Op', 'slug' => 'weird-op', 'description' => 'd', 'metric' => 'total_points', 'threshold_score' => 1, 'icon' => 'x']);

        foreach ([
            ['points' => 5, 'expected' => ['gt-five', 'weird-op']],
            ['points' => 6, 'expected' => ['gt-five', 'weird-op']],
            ['points' => 10, 'expected' => ['eq-ten', 'gt-five', 'weird-op']],
            ['points' => 12, 'expected' => ['eq-ten', 'gt-five', 'lte-twelve', 'weird-op']],
            ['points' => 13, 'expected' => ['eq-ten', 'gt-five', 'lte-twelve', 'weird-op']],
        ] as $case) {
            [$user] = $this->makeStudent('Operator '.$case['points']);
            $user->student->update(['points' => $case['points']]);

            (new BadgeService)->checkAllEligibleBadges($user);

            $slugs = StudentBadges::where('user_id', $user->id)->with('badge')->get()
                ->map(fn ($sb) => $sb->badge->slug)->sort()->values()->all();

            $this->assertSame($case['expected'], $slugs);
        }
    }

    public function test_check_gameplay_no_student_returns_empty(): void
    {
        $this->seedBadges();
        $this->seedGameplayBadges();
        $user = User::factory()->create(['name' => 'No Profile Game', 'role' => 'student']);

        $this->assertSame([], (new BadgeService)->checkGameplayBadges($user, 1, 100.0));
    }

    public function test_check_gameplay_all_earned_returns_empty(): void
    {
        $this->seedBadges();
        $this->seedGameplayBadges();
        $module = $this->makeWordModule(1, 10);
        [$user] = $this->makeStudent('All Earned');
        $user->student->update(['points' => 100]);

        $session = GameSession::create([
            'user_id' => $user->id, 'module_id' => $module->id, 'module_type' => 'word',
            'score' => 10, 'accuracy' => 100, 'streak' => 10, 'is_deadline_hit' => false,
        ]);

        $service = new BadgeService;
        // ponytail tier: 100 pts/10 streak/100 acc now needs 3 calls to drain all tiers (was 1 burst)
        $service->checkGameplayBadges($user, $session->id, 100.0);
        $service->checkGameplayBadges($user, $session->id, 100.0);
        $service->checkGameplayBadges($user, $session->id, 100.0);
        $second = $service->checkGameplayBadges($user, $session->id, 100.0);

        $this->assertSame([], $second);
    }

    public function test_check_gameplay_accuracy_uses_passed_accuracy(): void
    {
        $this->seedBadges();
        $this->seedGameplayBadges();
        $module = $this->makeWordModule(1, 10);
        [$user] = $this->makeStudent('Accuracy Param');

        $session = GameSession::create([
            'user_id' => $user->id, 'module_id' => $module->id, 'module_type' => 'word',
            'score' => 9, 'accuracy' => 95, 'streak' => 0, 'is_deadline_hit' => false,
        ]);

        (new BadgeService)->checkGameplayBadges($user, $session->id, 95.0);

        $this->assertTrue($this->hasBadge($user, 'clear-speaker'));
        $this->assertFalse($this->hasBadge($user, 'perfect-round'));
    }

    public function test_check_gameplay_streak_uses_db_best_not_session_streak(): void
    {
        $this->seedBadges();
        $this->seedGameplayBadges();
        $module = $this->makeWordModule(1, 10);
        [$user] = $this->makeStudent('DB Best Streak');

        GameSession::create([
            'user_id' => $user->id, 'module_id' => $module->id, 'module_type' => 'word',
            'score' => 5, 'accuracy' => 50, 'streak' => 5, 'is_deadline_hit' => false,
        ]);
        $session = GameSession::create([
            'user_id' => $user->id, 'module_id' => $module->id, 'module_type' => 'word',
            'score' => 2, 'accuracy' => 20, 'streak' => 2, 'is_deadline_hit' => false,
        ]);

        (new BadgeService)->checkGameplayBadges($user, $session->id, 20.0);

        $this->assertTrue($this->hasBadge($user, 'on-fire'));
        $this->assertTrue($this->hasBadge($user, 'blazing-streak'));
        $this->assertFalse($this->hasBadge($user, 'unstoppable'));
    }

    public function test_check_gameplay_deadline_hit_streak_ignored(): void
    {
        $this->seedBadges();
        $this->seedGameplayBadges();
        $module = $this->makeWordModule(1, 10);
        [$user] = $this->makeStudent('Deadline Streak');

        $session = GameSession::create([
            'user_id' => $user->id, 'module_id' => $module->id, 'module_type' => 'word',
            'score' => 10, 'accuracy' => 100, 'streak' => 10, 'is_deadline_hit' => true,
        ]);

        (new BadgeService)->checkGameplayBadges($user, $session->id, 100.0);

        $this->assertFalse($this->hasBadge($user, 'on-fire'));
        $this->assertFalse($this->hasBadge($user, 'unstoppable'));
    }

    public function test_check_gameplay_pivot_metadata(): void
    {
        $this->seedBadges();
        $this->seedGameplayBadges();
        $module = $this->makeWordModule(1, 10);
        [$user] = $this->makeStudent('Pivot Meta');
        $user->student->update(['points' => 35]);

        $session = GameSession::create([
            'user_id' => $user->id, 'module_id' => $module->id, 'module_type' => 'word',
            'score' => 10, 'accuracy' => 100, 'streak' => 10, 'is_deadline_hit' => false,
        ]);

        (new BadgeService)->checkGameplayBadges($user, $session->id, 100.0);

        $pivot = StudentBadges::where('user_id', $user->id)
            ->whereHas('badge', fn ($q) => $q->where('slug', 'word-master'))
            ->first();

        $this->assertNotNull($pivot);
        $this->assertSame('earned', $pivot->status);
        $this->assertEquals(35, (float) $pivot->progress);
        $this->assertSame($session->id, $pivot->unlocked_session_id);
    }

    public function test_get_badge_progress_fields_and_current_values(): void
    {
        $this->seedBadges();
        $this->seedGameplayBadges();
        $module = $this->makeWordModule(1, 10);
        [$user] = $this->makeStudent('Progress Fields');
        $user->student->update(['points' => 10]);

        $session = GameSession::create([
            'user_id' => $user->id, 'module_id' => $module->id, 'module_type' => 'word',
            'score' => 4, 'accuracy' => 90, 'streak' => 4, 'is_deadline_hit' => false,
        ]);

        $progress = (new BadgeService)->getBadgeProgress($user, $session);

        $this->assertNotEmpty($progress);
        foreach ($progress as $entry) {
            $this->assertArrayHasKey('name', $entry);
            $this->assertArrayHasKey('description', $entry);
            $this->assertArrayHasKey('slug', $entry);
            $this->assertArrayHasKey('icon', $entry);
            $this->assertArrayHasKey('metric', $entry);
            $this->assertArrayHasKey('mode', $entry);
            $this->assertArrayHasKey('threshold', $entry);
            $this->assertArrayHasKey('current_value', $entry);
            $this->assertArrayHasKey('is_earned', $entry);
        }

        $firstSteps = collect($progress)->firstWhere('slug', 'first-steps');
        $this->assertEquals(10, $firstSteps['current_value']);

        $accuracyEntry = collect($progress)->firstWhere('metric', 'accuracy');
        $this->assertEquals(90.0, $accuracyEntry['current_value']);

        $streakEntry = collect($progress)->firstWhere('metric', 'streak');
        $this->assertEquals(4, $streakEntry['current_value']);
    }

    // The results page filters its "next badge" card by mode, so the payload
    // must carry badges.mode verbatim. Without this the card points a Word Blast
    // round at Story Explorer — the exact confusion it is supposed to prevent.
    public function test_get_badge_progress_carries_mode_per_badge(): void
    {
        $module = $this->makeWordModule(1, 10);
        [$user] = $this->makeStudent('Mode Carrier');

        foreach ([['halfway-hero', 'word', 'word_completion'], ['story-explorer', 'paragraph', 'paragraph_completion']] as [$slug, $mode, $metric]) {
            Badges::create([
                'name' => $slug, 'slug' => $slug, 'description' => 'd',
                'metric' => $metric, 'mode' => $mode, 'threshold_score' => 50, 'icon' => 'x',
            ]);
        }
        // No `mode` passed — the column default must carry the value through.
        Badges::create([
            'name' => 'Shared One', 'slug' => 'shared-one', 'description' => 'd',
            'metric' => 'total_points', 'threshold_score' => 50, 'icon' => 'x',
        ]);

        $session = GameSession::create([
            'user_id' => $user->id, 'module_id' => $module->id, 'module_type' => 'word',
            'score' => 4, 'accuracy' => 90, 'streak' => 4, 'is_deadline_hit' => false,
        ]);

        $progress = collect((new BadgeService)->getBadgeProgress($user, $session));

        $this->assertSame('word', $progress->firstWhere('slug', 'halfway-hero')['mode']);
        $this->assertSame('paragraph', $progress->firstWhere('slug', 'story-explorer')['mode']);
        $this->assertSame('shared', $progress->firstWhere('slug', 'shared-one')['mode']);
    }

    public function test_get_badge_progress_is_earned_flag(): void
    {
        $this->seedBadges();
        $module = $this->makeWordModule(1, 10);
        [$user] = $this->makeStudent('Earned Flag');
        $user->student->update(['points' => 10]);

        (new BadgeService)->checkAllEligibleBadges($user);

        $session = GameSession::create([
            'user_id' => $user->id, 'module_id' => $module->id, 'module_type' => 'word',
            'score' => 1, 'accuracy' => 10, 'streak' => 1, 'is_deadline_hit' => false,
        ]);

        $progress = (new BadgeService)->getBadgeProgress($user, $session);

        $this->assertTrue(collect($progress)->firstWhere('slug', 'first-steps')['is_earned']);
        $this->assertFalse(collect($progress)->firstWhere('slug', 'word-master')['is_earned']);
    }

    public function test_get_badge_progress_accuracy_rounded_and_no_student_points_zero(): void
    {
        $this->seedBadges();
        $this->seedGameplayBadges();
        $module = $this->makeWordModule(1, 10);
        [$user] = $this->makeStudent('Acc From Session');

        $session = GameSession::create([
            'user_id' => $user->id, 'module_id' => $module->id, 'module_type' => 'word',
            'score' => 9, 'accuracy' => 87.345, 'streak' => 3, 'is_deadline_hit' => false,
        ]);

        $progress = (new BadgeService)->getBadgeProgress($user, $session);
        $accuracyEntry = collect($progress)->firstWhere('metric', 'accuracy');
        $this->assertEquals(87, $accuracyEntry['current_value']);

        $noProfile = User::factory()->create(['name' => 'No Profile Progress', 'role' => 'student']);
        $progress2 = (new BadgeService)->getBadgeProgress($noProfile, $session);
        $this->assertSame(0, collect($progress2)->firstWhere('metric', 'total_points')['current_value']);
    }

    public function test_calculate_completion_word_and_paragraph_percent(): void
    {
        [$user] = $this->makeStudent('Completion Percent');

        $module1 = $this->makeWordModule(1, 5);
        $module2 = $this->makeWordModule(2, 5);
        StudentWordProgress::create([
            'user_id' => $user->id, 'word_module_id' => $module1->id, 'words_smashed' => 5, 'status' => 'completed',
        ]);

        $service = new BadgeService;
        $this->assertEquals(50.0, $service->calculateModuleCompletion($user, 'word'));

        StudentWordProgress::create([
            'user_id' => $user->id, 'word_module_id' => $module2->id, 'words_smashed' => 5, 'status' => 'completed',
        ]);
        $this->assertEquals(100.0, $service->calculateModuleCompletion($user, 'word'));

        $paragraph = ParagraphModule::create(['level' => 1, 'title' => 'P1', 'content' => 'a b c d e.']);
        foreach (['a', 'b', 'c', 'd', 'e'] as $i => $w) {
            $pw = ParagraphWord::create(['paragraph_module_id' => $paragraph->id, 'word' => $w, 'position' => $i + 1]);
            \App\Models\StudentParagraphMastery::create(['user_id' => $user->id, 'paragraph_word_id' => $pw->id, 'status' => 'mastered', 'failed_attempts' => 0]);
        }
        $this->assertEquals(100.0, $service->calculateModuleCompletion($user, 'paragraph'));
    }

    public function test_calculate_completion_rounding(): void
    {
        [$user] = $this->makeStudent('Rounding');
        $module = $this->makeWordModule(1, 15);
        StudentWordProgress::create([
            'user_id' => $user->id, 'word_module_id' => $module->id, 'words_smashed' => 7, 'status' => 'in_progress',
        ]);

        $this->assertEquals(47, (new BadgeService)->calculateModuleCompletion($user, 'word'));
    }

    // ponytail: regression lock for BF15 — zero non-tutorial modules is 0%.
    public function test_calculate_completion_empty_curriculum_returns_zero(): void
    {
        [$user] = $this->makeStudent('Empty Curriculum');

        $this->assertEquals(0.0, (new BadgeService)->calculateModuleCompletion($user, 'word'));
        $this->assertEquals(0.0, (new BadgeService)->calculateModuleCompletion($user, 'paragraph'));
    }

    // ponytail: regression lock for BF15 — a module shrunk after completion must
    // not report completion above 100%.
    public function test_calculate_completion_after_module_shrink_is_capped_at_100(): void
    {
        [$user] = $this->makeStudent('Shrunk Module');

        $module = $this->makeWordModule(1, 10);
        StudentWordProgress::create([
            'user_id' => $user->id, 'word_module_id' => $module->id, 'words_smashed' => 10, 'status' => 'completed',
        ]);

        Word::where('word_module_id', $module->id)->where('position', '>', 5)->delete();

        $this->assertEquals(100.0, (new BadgeService)->calculateModuleCompletion($user, 'word'));
    }

    // ponytail: regression lock for BF17 — onboarding/action badges must attach
    // the pivot as 'earned', matching metric badges (was default 'in_progress').
    public function test_action_badge_pivot_status_is_earned(): void
    {
        $this->seedBadges();
        [$user] = $this->makeStudent('Pivot Status');
        $user->student->update(['tutorial_completed_at' => now()]);

        (new BadgeService)->checkAllEligibleBadges($user);

        $rows = StudentBadges::where('user_id', $user->id)->get();
        $this->assertCount(2, $rows);
        foreach ($rows as $row) {
            $this->assertSame('earned', $row->status);
        }
    }

    public function test_paragraph_sessions_never_feed_word_streak_badges(): void
    {
        // SQ now HAS a streak, but a paragraph session must NEVER award the
        // Word Blast streak ladder — `streak` is scoped to module_type=word by
        // SQL, not by a zeroed value. This is the isolation guard.
        $this->seedBadges();
        $this->seedGameplayBadges();
        $wordModule = $this->makeWordModule(1, 10);
        $paraModule = ParagraphModule::create([
            'level' => 1, 'title' => 'Para', 'content' => 'The cat naps.', 'is_tutorial' => false,
        ]);
        [$user] = $this->makeStudent('SQ Streak');

        $paraSession = GameSession::create([
            'user_id' => $user->id, 'module_id' => $paraModule->id, 'module_type' => 'paragraph',
            'score' => 10, 'accuracy' => 100, 'streak' => 10, 'is_deadline_hit' => false,
        ]);

        (new BadgeService)->checkGameplayBadges($user, $paraSession->id, 100.0);

        $this->assertFalse($this->hasBadge($user, 'on-fire'));
        $this->assertFalse($this->hasBadge($user, 'blazing-streak'));
        $this->assertFalse($this->hasBadge($user, 'unstoppable'));

        // Word Blast streaks still award — the metric is word-scoped, not dead.
        $wordSession = GameSession::create([
            'user_id' => $user->id, 'module_id' => $wordModule->id, 'module_type' => 'word',
            'score' => 3, 'accuracy' => 30, 'streak' => 3, 'is_deadline_hit' => false,
        ]);

        (new BadgeService)->checkGameplayBadges($user, $wordSession->id, 30.0);

        $this->assertTrue($this->hasBadge($user, 'on-fire'));
    }

    public function test_streak_metrics_stay_scoped_per_mode(): void
    {
        // The other half of the isolation guard: a long WORD streak must never
        // award a STORY badge. Both directions can be true at once because
        // `streak` reads module_type=word and `story_streak` reads paragraph.
        $this->seed(\Database\Seeders\BadgesSeeder::class);
        $wordModule = $this->makeWordModule(1, 10);
        $paraModule = ParagraphModule::create([
            'level' => 1, 'title' => 'Para', 'content' => 'The cat naps.', 'is_tutorial' => false,
        ]);
        [$user] = $this->makeStudent('Mode Isolation');

        $wordSession = GameSession::create([
            'user_id' => $user->id, 'module_id' => $wordModule->id, 'module_type' => 'word',
            'score' => 10, 'accuracy' => 100, 'streak' => 9, 'is_deadline_hit' => false,
        ]);

        (new BadgeService)->checkGameplayBadges($user, $wordSession->id, 100.0);

        // streak 9 clears every Word Blast tier...
        $this->assertTrue($this->hasBadge($user, 'unstoppable'));
        // ...and touches NO Story Quest tier, despite beating all three thresholds.
        $this->assertFalse($this->hasBadge($user, 'story-legend'));
        $this->assertFalse($this->hasBadge($user, 'story-streaker'));
        $this->assertFalse($this->hasBadge($user, 'story-streak'));
    }

    public function test_paragraph_session_awards_story_streak_badges(): void
    {
        // The payoff test: a real SQ round claims the Story Quest ladder.
        $this->seed(\Database\Seeders\BadgesSeeder::class);
        $paraModule = ParagraphModule::create([
            'level' => 1, 'title' => 'Para', 'content' => 'The cat naps the dog.', 'is_tutorial' => false,
        ]);
        [$user] = $this->makeStudent('SQ Claims');

        $session = GameSession::create([
            'user_id' => $user->id, 'module_id' => $paraModule->id, 'module_type' => 'paragraph',
            'score' => 6, 'accuracy' => 100, 'streak' => 5, 'is_deadline_hit' => false,
        ]);

        (new BadgeService)->checkGameplayBadges($user, $session->id, 100.0);

        // Cumulative ladder: 5 clears the 3 and 5 tiers, not the 7.
        $this->assertTrue($this->hasBadge($user, 'story-streak'));
        $this->assertTrue($this->hasBadge($user, 'story-streaker'));
        $this->assertFalse($this->hasBadge($user, 'story-legend'));
        // Word Blast ladder untouched.
        $this->assertFalse($this->hasBadge($user, 'on-fire'));
    }

    public function test_story_legend_awards_at_the_seeded_seven_threshold(): void
    {
        // The curriculum's longest paragraph is 7 words (Chapter 10), so the
        // top story badge must be reachable at 7 — not 8.
        $this->seed(\Database\Seeders\BadgesSeeder::class);
        $paraModule = ParagraphModule::create([
            'level' => 1, 'title' => 'Para', 'content' => 'The cat naps the dog.', 'is_tutorial' => false,
        ]);
        [$user] = $this->makeStudent('SQ Legend');

        $session = GameSession::create([
            'user_id' => $user->id, 'module_id' => $paraModule->id, 'module_type' => 'paragraph',
            'score' => 7, 'accuracy' => 100, 'streak' => 7, 'is_deadline_hit' => false,
        ]);

        (new BadgeService)->checkGameplayBadges($user, $session->id, 100.0);

        $this->assertTrue($this->hasBadge($user, 'story-legend'));
        $this->assertTrue($this->hasBadge($user, 'story-streaker'));
    }

    public function test_sentence_star_awards_at_the_seeded_four_threshold(): void
    {
        // The longest sentence is 4 words (Chapter 10), so 4 must earn it.
        $this->seed(\Database\Seeders\BadgesSeeder::class);
        $paraModule = $this->makeParagraphModuleWithWords(1, ['Camp', 'fire', 'burns', 'We', 'drop', 'the', 'gear']);
        [$user] = $this->makeStudent('Sentence Star Seeded');

        $session = GameSession::create([
            'user_id' => $user->id, 'module_id' => $paraModule->id, 'module_type' => 'paragraph',
            'score' => 7, 'accuracy' => 100, 'streak' => 7, 'is_deadline_hit' => false,
            'sentence_scores' => [3, 4],
        ]);

        (new BadgeService)->checkGameplayBadges($user, $session->id, 100.0);

        $this->assertTrue($this->hasBadge($user, 'sentence-star'));
    }

    public function test_story_streak_ignores_deadline_hit_sessions(): void
    {
        // Streak/ON FIRE must not leak from onboarding — same guard as the word
        // metric, inherited from bestSessionMetric's tutorial + deadline filters.
        $this->seed(\Database\Seeders\BadgesSeeder::class);
        $paraModule = ParagraphModule::create([
            'level' => 1, 'title' => 'Para', 'content' => 'The cat naps the dog.', 'is_tutorial' => false,
        ]);
        [$user] = $this->makeStudent('SQ Deadline');

        GameSession::create([
            'user_id' => $user->id, 'module_id' => $paraModule->id, 'module_type' => 'paragraph',
            'score' => 10, 'accuracy' => 100, 'streak' => 9, 'is_deadline_hit' => true,
        ]);

        (new BadgeService)->checkAllEligibleBadges($user);

        $this->assertFalse($this->hasBadge($user, 'story-legend'));
    }

    public function test_story_streak_excludes_tutorial_sessions(): void
    {
        // Tutorial isolation: a tutorial paragraph round must never feed the
        // Story Quest ladder.
        $this->seed(\Database\Seeders\BadgesSeeder::class);
        $tutParaId = ParagraphModule::tutorialId();
        $paraModule = ParagraphModule::create([
            'level' => 0, 'title' => 'Tut', 'content' => 'The cat naps the dog.', 'is_tutorial' => true,
        ]);
        [$user] = $this->makeStudent('SQ Tutorial Streak');

        GameSession::create([
            'user_id' => $user->id, 'module_id' => $tutParaId ?? $paraModule->id, 'module_type' => 'paragraph',
            'score' => 10, 'accuracy' => 100, 'streak' => 9, 'is_deadline_hit' => false,
        ]);

        (new BadgeService)->checkAllEligibleBadges($user);

        $this->assertFalse($this->hasBadge($user, 'story-legend'));
        $this->assertFalse($this->hasBadge($user, 'story-streaker'));
    }

    public function test_seeder_assigns_mode_per_badge(): void
    {
        $this->seed(\Database\Seeders\BadgesSeeder::class);

        $modes = Badges::pluck('mode', 'slug')->all();
        $this->assertSame('word', $modes['halfway-hero']);
        $this->assertSame('word', $modes['on-fire']);
        $this->assertSame('paragraph', $modes['story-explorer']);
        $this->assertSame('paragraph', $modes['story-master']);
        $this->assertSame('paragraph', $modes['sentence-star']);
        $this->assertSame('shared', $modes['first-steps']);
        $this->assertSame('shared', $modes['clear-speaker']);
        $this->assertSame('shared', $modes['tutorial-complete']);
    }

    private function makeParagraphModuleWithWords(int $level, array $words, bool $tutorial = false, ?int $teacherId = null): ParagraphModule
    {
        $module = ParagraphModule::create([
            'level' => $level, 'title' => "P{$level}",
            'content' => implode(' ', $words), 'is_tutorial' => $tutorial,
            'teacher_id' => $teacherId,
        ]);
        foreach ($words as $i => $w) {
            ParagraphWord::create(['paragraph_module_id' => $module->id, 'word' => $w, 'position' => $i + 1]);
        }

        return $module;
    }

    public function test_sentence_star_awards_on_best_sentence(): void
    {
        Badges::create(['name' => 'Sentence Star', 'slug' => 'sentence-star', 'description' => 'd', 'metric' => 'best_sentence', 'threshold_score' => 5, 'icon' => 'x']);
        $module = $this->makeParagraphModuleWithWords(1, ['The', 'cat', 'naps', 'here', 'today']);
        [$user] = $this->makeStudent('Sentence Star');

        $session = GameSession::create([
            'user_id' => $user->id, 'module_id' => $module->id, 'module_type' => 'paragraph',
            'score' => 7, 'accuracy' => 80, 'streak' => 0, 'is_deadline_hit' => false,
            'sentence_scores' => [5, 2],
        ]);

        (new BadgeService)->checkGameplayBadges($user, $session->id, 80.0);

        $this->assertTrue($this->hasBadge($user, 'sentence-star'));
    }

    public function test_sentence_star_ignores_tutorial_deadline_and_null_scores(): void
    {
        Badges::create(['name' => 'Sentence Star', 'slug' => 'sentence-star', 'description' => 'd', 'metric' => 'best_sentence', 'threshold_score' => 5, 'icon' => 'x']);
        $tutPara = $this->makeParagraphModuleWithWords(0, ['A', 'puppy', 'naps', 'here', 'now'], true);
        $realPara = $this->makeParagraphModuleWithWords(1, ['The', 'cat', 'naps', 'here', 'today']);
        [$user] = $this->makeStudent('Sentence Excl');

        GameSession::create([
            'user_id' => $user->id, 'module_id' => $tutPara->id, 'module_type' => 'paragraph',
            'score' => 5, 'accuracy' => 100, 'streak' => 0, 'is_deadline_hit' => false,
            'sentence_scores' => [5],
        ]);
        GameSession::create([
            'user_id' => $user->id, 'module_id' => $realPara->id, 'module_type' => 'paragraph',
            'score' => 5, 'accuracy' => 100, 'streak' => 0, 'is_deadline_hit' => true,
            'sentence_scores' => [5],
        ]);
        $nullSession = GameSession::create([
            'user_id' => $user->id, 'module_id' => $realPara->id, 'module_type' => 'paragraph',
            'score' => 3, 'accuracy' => 60, 'streak' => 0, 'is_deadline_hit' => false,
            'sentence_scores' => null,
        ]);

        (new BadgeService)->checkGameplayBadges($user, $nullSession->id, 60.0);

        $this->assertFalse($this->hasBadge($user, 'sentence-star'));
        $this->assertSame(0, (new BadgeService)->calculateBestSentence($user));
    }

    public function test_story_master_awards_at_full_paragraph_completion(): void
    {
        Badges::create(['name' => 'Story Master', 'slug' => 'story-master', 'description' => 'd', 'metric' => 'paragraph_completion', 'threshold_score' => 100, 'icon' => 'x']);
        $module = $this->makeParagraphModuleWithWords(1, ['The', 'cat']);
        [$user] = $this->makeStudent('Story Master');

        $words = ParagraphWord::where('paragraph_module_id', $module->id)->get();
        foreach ($words as $w) {
            StudentParagraphMastery::create([
                'user_id' => $user->id, 'paragraph_word_id' => $w->id,
                'status' => 'mastered', 'failed_attempts' => 0,
            ]);
        }

        $session = GameSession::create([
            'user_id' => $user->id, 'module_id' => $module->id, 'module_type' => 'paragraph',
            'score' => 2, 'accuracy' => 100, 'streak' => 0, 'is_deadline_hit' => false,
        ]);

        (new BadgeService)->checkGameplayBadges($user, $session->id, 100.0);

        $this->assertTrue($this->hasBadge($user, 'story-master'));
    }

    public function test_word_completion_is_scoped_to_students_teacher(): void
    {
        $teacherA = User::factory()->create(['role' => 'teacher']);
        $teacherB = User::factory()->create(['role' => 'teacher']);
        [$user] = $this->makeStudent('Scoped Word');
        $user->student->update(['teacher_id' => $teacherA->id]);

        $a = $this->makeWordModule(1, 5, $teacherA->id);
        $this->makeWordModule(1, 5, $teacherB->id);
        StudentWordProgress::create([
            'user_id' => $user->id, 'word_module_id' => $a->id, 'words_smashed' => 5, 'status' => 'completed',
        ]);

        $this->assertEquals(100.0, (new BadgeService)->calculateModuleCompletion($user, 'word'));
    }

    public function test_paragraph_completion_is_scoped_to_students_teacher(): void
    {
        $teacherA = User::factory()->create(['role' => 'teacher']);
        $teacherB = User::factory()->create(['role' => 'teacher']);
        [$user] = $this->makeStudent('Scoped Para');
        $user->student->update(['teacher_id' => $teacherA->id]);

        $a = $this->makeParagraphModuleWithWords(1, ['a', 'b', 'c', 'd', 'e'], false, $teacherA->id);
        $this->makeParagraphModuleWithWords(1, ['f', 'g', 'h', 'i', 'j'], false, $teacherB->id);
        foreach (ParagraphWord::where('paragraph_module_id', $a->id)->get() as $w) {
            \App\Models\StudentParagraphMastery::create([
                'user_id' => $user->id, 'paragraph_word_id' => $w->id, 'status' => 'mastered', 'failed_attempts' => 0,
            ]);
        }

        $this->assertEquals(100.0, (new BadgeService)->calculateModuleCompletion($user, 'paragraph'));
    }

    public function test_legacy_student_completion_counts_only_unowned_modules(): void
    {
        $teacher = User::factory()->create(['role' => 'teacher']);
        [$user] = $this->makeStudent('Legacy Completion');
        $user->student->update(['teacher_id' => null]);

        $legacy = $this->makeWordModule(1, 4, null);
        $this->makeWordModule(2, 4, $teacher->id);
        StudentWordProgress::create([
            'user_id' => $user->id, 'word_module_id' => $legacy->id, 'words_smashed' => 4, 'status' => 'completed',
        ]);

        $this->assertEquals(100.0, (new BadgeService)->calculateModuleCompletion($user, 'word'));
    }
}
