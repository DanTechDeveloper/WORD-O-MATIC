+<?php

namespace App\Exports;

use Maatwebsite\Excel\Concerns\WithMultipleSheets;

class ReportsExport implements WithMultipleSheets
{
    protected array $students;

    protected array $meta;

    public function __construct(array $students, array $meta = [])
    {
        $this->students = $students;
        $this->meta = $meta;
    }

    public function sheets(): array
    {
        return [
            'Struggle Summary' => new StruggleSummarySheet($this->students, $this->meta),
            'Session History' => new SessionHistorySheet($this->students, $this->meta),
            'Hardest Words - Story Quest' => new SquHardestWordSheet($this->students, $this->meta),
        ];
    }
}
