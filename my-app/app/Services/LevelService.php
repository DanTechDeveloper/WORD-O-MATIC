<?php

namespace App\Services;

use App\Models\ParagraphModule;
use App\Models\StudentParagraphProgress;
use App\Models\StudentProfile;
use App\Models\StudentWordProgress;
use App\Models\WordModule;
use Illuminate\Support\Collection;

class LevelService
{
    public function getWordModuleStatuses(int $userId): Collection
    {
        return $this->getModuleStatuses($userId, WordModule::class, StudentWordProgress::class, 'word_module_id');
    }

    public function getSpeakModuleStatuses(int $userId): Collection
    {
        return $this->getModuleStatuses($userId, ParagraphModule::class, StudentParagraphProgress::class, 'paragraph_module_id');
    }

    private function getModuleStatuses(int $userId, string $moduleClass, string $progressClass, string $fk): Collection
    {
        $teacherId = StudentProfile::where('user_id', $userId)->value('teacher_id');

        $modules = $moduleClass::select(['id', 'level', 'title', 'is_tutorial'])
            ->where('is_tutorial', false)
            // Levels belong to the student's teacher; unowned students keep the
            // legacy null-owner branch so a missed backfill cannot lock them out.
            ->where(function ($q) use ($teacherId) {
                $teacherId
                    ? $q->where('teacher_id', $teacherId)
                    : $q->whereNull('teacher_id');
            })
            ->withCount('words')
            ->orderBy('level', 'asc')
            ->get();

        // ponytail: filter columns — was SELECT * per finishRound-adjacent levels page
        $progressRecords = $progressClass::where('user_id', $userId)
            ->select([$fk, 'status', 'words_smashed'])
            ->get()
            ->keyBy($fk);

        return $this->mapStatuses($modules, $progressRecords);
    }

    private function mapStatuses(Collection $modules, Collection $progressRecords): Collection
    {
        $foundCurrent = false;

        return $modules->map(function ($module) use ($progressRecords, &$foundCurrent) {
            $progress = $progressRecords->get($module->id);
            $totalWords = $module->words_count ?? 0;

            if ($progress) {
                $status = $progress->status === 'completed' ? 'completed' : 'in_progress';
                if ($status !== 'completed') {
                    $foundCurrent = true;
                }
            } elseif (! $foundCurrent) {
                $status = 'current';
                $foundCurrent = true;
            } else {
                $status = 'locked';
            }

            return [
                'id' => $module->id,
                'level' => $module->level,
                'title' => $module->title,
                'total_points' => $totalWords,
                'status' => $status,
                'words_smashed' => $progress ? $progress->words_smashed : 0,
            ];
        });
    }

    public function isModuleAccessible(int $userId, int $moduleId, string $type): bool
    {
        $statuses = $type === 'word'
            ? $this->getWordModuleStatuses($userId)->pluck('status', 'id')
            : $this->getSpeakModuleStatuses($userId)->pluck('status', 'id');

        $status = $statuses->get($moduleId);

        // Tutorial modules are outside the level chain (absent from $statuses), so
        // they arrive as null and must stay playable during onboarding.
        if ($status === null) {
            $tutId = $type === 'word' ? WordModule::tutorialId() : ParagraphModule::tutorialId();

            return $tutId !== null && (int) $moduleId === (int) $tutId;
        }

        // Deny by default: unknown ids (nonexistent, wrong type) must not slip
        // through the old `null !== 'locked'` gap.
        return $status !== 'locked';
    }
}
