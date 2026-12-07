<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Setting extends Model
{
    protected $fillable = ['key', 'value', 'teacher_id'];

    public static function getValue($key, $default = null, $teacherId = null)
    {
        $memoKey = $teacherId ? "setting.{$teacherId}.{$key}" : "setting.{$key}";
        $request = request();
        if ($request && $request->attributes->has($memoKey)) {
            return $request->attributes->get($memoKey);
        }

        $query = static::where('key', $key);
        if ($teacherId !== null) {
            $setting = (clone $query)->where('teacher_id', $teacherId)->first();
            if (!$setting) {
                $setting = (clone $query)->whereNull('teacher_id')->first(); // legacy fallback
            }
        } else {
            $setting = $query->whereNull('teacher_id')->first();
            if (!$setting) {
                $setting = static::where('key', $key)->first(); // compat for legacy/global reads
            }
        }
        $value = $setting ? $setting->value : $default;
        if ($request) $request->attributes->set($memoKey, $value);

        return $value;
    }

    public static function setValue($key, $value, $teacherId = null)
    {
        $attrs = ['key' => $key, 'teacher_id' => $teacherId];
        $result = static::updateOrCreate($attrs, ['value' => $value]);
        $memoKey = $teacherId ? "setting.{$teacherId}.{$key}" : "setting.{$key}";
        if (request()) request()->attributes->set($memoKey, $value);

        return $result;
    }

    public static function clearValue($key, $teacherId = null)
    {
        $query = static::where('key', $key);
        if ($teacherId !== null) {
            $query->where(function($q) use ($teacherId) {
                $q->where('teacher_id', $teacherId)->orWhereNull('teacher_id');
            });
        } else {
            $query->whereNull('teacher_id');
        }
        $query->delete();
        $memoKey = $teacherId ? "setting.{$teacherId}.{$key}" : "setting.{$key}";
        if (request()) {
            $request = request();
            $request->attributes->remove($memoKey);
            $request->attributes->remove("setting.{$key}");
        }
    }
}
