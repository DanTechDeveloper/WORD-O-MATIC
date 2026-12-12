<?php

namespace App\Exports;

use Maatwebsite\Excel\Events\AfterSheet;

// Header block above the table: school, the Grade & Section values actually
// present in the file, and the teacher. Headings therefore start at row 4 —
// each sheet's styles() targets row 4, not row 1.
trait HasReportHeader
{
    protected array $meta = [];

    public function startCell(): string
    {
        return 'A4';
    }

    public function registerEvents(): array
    {
        return [
            AfterSheet::class => function (AfterSheet $event) {
                $sheet = $event->sheet->getDelegate();

                $sections = collect($this->students)
                    ->pluck('section')
                    ->filter()
                    ->unique()
                    ->sort()
                    ->implode(', ');

                $sheet->setCellValue('A1', $this->meta['school_name'] ?? '');
                $sheet->getStyle('A1')->getFont()->setBold(true)->setSize(14);
                $sheet->setCellValue('A2', $sections !== '' ? 'Grade & Section: '.$sections : '');
                $sheet->setCellValue('A3', ! empty($this->meta['teacher_name']) ? 'Prepared by: '.$this->meta['teacher_name'] : '');
            },
        ];
    }
}
