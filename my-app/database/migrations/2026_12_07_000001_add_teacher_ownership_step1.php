<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('students', function (Blueprint $table) {
            $table->foreignId('teacher_id')->nullable()->after('user_id')->constrained('users')->nullOnDelete();
            $table->index('teacher_id');
        });

        // Backfill existing students to the first teacher (single-teacher legacy data).
        $teacherId = DB::table('users')->where('role', 'teacher')->orderBy('id')->value('id');
        if ($teacherId) {
            DB::table('students')->whereNull('teacher_id')->update(['teacher_id' => $teacherId]);
        }

        Schema::table('word_modules', function (Blueprint $table) {
            $table->foreignId('teacher_id')->nullable()->after('id')->constrained('users')->nullOnDelete();
        });
        Schema::table('paragraph_modules', function (Blueprint $table) {
            $table->foreignId('teacher_id')->nullable()->after('id')->constrained('users')->nullOnDelete();
        });

        if ($teacherId) {
            DB::table('word_modules')->whereNull('teacher_id')->update(['teacher_id' => $teacherId]);
            DB::table('paragraph_modules')->whereNull('teacher_id')->update(['teacher_id' => $teacherId]);
        }

        // Replace global unique level with per-teacher unique level.
        Schema::table('word_modules', function (Blueprint $table) {
            $table->dropUnique(['level']);
            $table->unique(['teacher_id', 'level']);
        });
        Schema::table('paragraph_modules', function (Blueprint $table) {
            $table->dropUnique(['level']);
            $table->unique(['teacher_id', 'level']);
        });

        // Per-teacher settings (deadline etc.).
        Schema::table('settings', function (Blueprint $table) {
            $table->foreignId('teacher_id')->nullable()->after('id')->constrained('users')->nullOnDelete();
        });

        if ($teacherId) {
            DB::table('settings')->whereNull('teacher_id')->update(['teacher_id' => $teacherId]);
        }

        Schema::table('settings', function (Blueprint $table) {
            $table->dropUnique(['key']);
            $table->unique(['teacher_id', 'key']);
        });
    }

    public function down(): void
    {
        Schema::table('settings', function (Blueprint $table) {
            $table->dropUnique(['teacher_id', 'key']);
            $table->unique('key');
            $table->dropConstrainedForeignId('teacher_id');
        });
        Schema::table('paragraph_modules', function (Blueprint $table) {
            $table->dropUnique(['teacher_id', 'level']);
            $table->unique('level');
            $table->dropConstrainedForeignId('teacher_id');
        });
        Schema::table('word_modules', function (Blueprint $table) {
            $table->dropUnique(['teacher_id', 'level']);
            $table->unique('level');
            $table->dropConstrainedForeignId('teacher_id');
        });
        Schema::table('students', function (Blueprint $table) {
            $table->dropIndex(['teacher_id']);
            $table->dropConstrainedForeignId('teacher_id');
        });
    }
};
