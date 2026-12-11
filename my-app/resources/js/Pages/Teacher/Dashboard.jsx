import { Head, usePage } from "@inertiajs/react";
import DashboardLayout from "../../Layouts/Teacher/DashboardLayout";
import { useState, useEffect } from "react";
import { useLiveStats } from "@/hooks/Teacher/useLiveStats";
import LiveStatusDot from "@/Components/Shared/LiveStatusDot";
import { getDeadlineInfo } from "@/hooks/Student/useDeadlineStatus";
import {
    BarChart,
    ResponsiveContainer,
    Tooltip,
    XAxis,
    YAxis,
    CartesianGrid,
    Bar,
    Cell
} from "recharts";

export default function Dashboard({
    totalStudents: serverTotalStudents,
    avgReadAccuracy: serverAvgRead,
    avgSpeakAccuracy: serverAvgSpeak,
    avgFinalAccuracy: serverAvgFinal,
    totalClassPoints: serverClassPoints,
    sectionPerformance: serverSectionPerformance = [],
    chartCounts: serverChartCounts,
    topStudents: serverTopStudents = [],
    students: serverStudents = [],
    hardestWordModule: serverHardestWordModule = null,
    hardestParagraphModule: serverHardestParagraphModule = null,
    hardestWord: serverHardestWord = null,
    auth,
}) {
    // The one place a teacher page decides whether polling is even allowed:
    // past the report deadline every scored surface is frozen, so the numbers
    // are provably final and the poll could never report a change. Same idiom
    // as Word.jsx:8 / Paragraph.jsx:8 / DashboardLayout.jsx:19.
    const deadlineClosed =
        getDeadlineInfo(usePage().props.auth?.deadline).phase === "closed";

    // ponytail: the poll returns the SAME shape as these props, so each live
    // value just falls back to the server render — instant first paint, and the
    // poll can only ever overwrite it. Renamed at the signature boundary so the
    // ~600 lines below keep their original names untouched.
    const { data, status } = useLiveStats({ enabled: !deadlineClosed });
    const totalStudents = data?.totalStudents ?? serverTotalStudents;
    const avgReadAccuracy = data?.avgReadAccuracy ?? serverAvgRead;
    const avgSpeakAccuracy = data?.avgSpeakAccuracy ?? serverAvgSpeak;
    const avgFinalAccuracy = data?.avgFinalAccuracy ?? serverAvgFinal;
    const totalClassPoints = data?.totalClassPoints ?? serverClassPoints;
    const sectionPerformance = data?.sectionPerformance ?? serverSectionPerformance;
    const chartCounts = data?.chartCounts ?? serverChartCounts;
    const topStudents = data?.topStudents ?? serverTopStudents;
    const students = data?.students ?? serverStudents;
    // Same server-render-first-then-poll-overwrite shape as the values above.
    // null (no recorded failures) is a real value here, not a missing prop, so
    // these must NOT get a `?? {}` — the cards render N/A from null.
    const hardestWordModule = data?.hardestWordModule ?? serverHardestWordModule;
    const hardestParagraphModule = data?.hardestParagraphModule ?? serverHardestParagraphModule;
    const hardestWord = data?.hardestWord ?? serverHardestWord;

    const [selectedSection, setSelectedSection] = useState("");
    const [nameFilter, setNameFilter] = useState("");
    const [activeMetric, setActiveMetric] = useState("points");
    const [isMobile, setIsMobile] = useState(typeof window !== 'undefined' ? window.innerWidth < 640 : false);
    const [isTablet, setIsTablet] = useState(typeof window !== 'undefined' ? window.innerWidth >= 640 && window.innerWidth < 1024 : false);
    useEffect(() => {
        const onResize = () => {
            setIsMobile(window.innerWidth < 640);
            setIsTablet(window.innerWidth >= 640 && window.innerWidth < 1024);
        };
        window.addEventListener('resize', onResize);
        return () => window.removeEventListener('resize', onResize);
    }, []);
    const METRICS = [
        { key: "points", label: "Points", icon: "military_tech", valueKey: "points" },
        { key: "wordBlast", label: "Word Blast", icon: "auto_stories", valueKey: "wordBlastAcc" },
        { key: "storyQuest", label: "Story Quest", icon: "record_voice_over", valueKey: "storyQuestAcc" },
    ];
    // The `level` string is built server-side by ProgressService::hardestFrom(),
    // the same SOT the Excel "Hardest WB/SQ Module" columns read — so a card can
    // never disagree with the export about which module is hardest.
    // No attempt count anywhere: the drill-down already names each struggling
    // word with its count, so a card's whole job is WHICH module/word.
    // The word card omits the level because updateWordModule() blocks
    // cross-level word reuse — a word already implies its module.
    const hardestModuleValue = (m) => m?.level ?? 'N/A';
    const hardestWordValue = (w) => w?.word ?? 'N/A';

    const stats = [
        {
            label: "Total Students",
            value: totalStudents,
            icon: "group",
            color: "text-primary",
        },
        {
            label: "Hardest Module (Word Blast)",
            value: hardestModuleValue(hardestWordModule),
            icon: "whatshot",
            long: true,
            color: "text-error",
        },
        {
            label: "Hardest Module (Story Quest)",
            value: hardestModuleValue(hardestParagraphModule),
            icon: "whatshot",
            long: true,
            color: "text-error",
        },
        {
            label: "Hardest Word (Word Blast)",
            value: hardestWordValue(hardestWord),
            icon: "crisis_alert",
            long: true,
            color: "text-error",
        },
        {
            label: "Total AVG Word Blast Score",
            value: `${avgReadAccuracy}%`,
            icon: "auto_stories",
            color: "text-accent",
        },
        {
            label: "Total AVG Story Quest Score",
            value: `${avgSpeakAccuracy}%`,
            icon: "record_voice_over",
            color: "text-quest",
        },
        {
            label: "Total Final Average",
            value: avgFinalAccuracy != null ? `${avgFinalAccuracy}%` : 'N/A',
            icon: "star",
            color: "text-tertiary",
        },
        {
            label: "Total Class Points",
            value: totalClassPoints?.toLocaleString() ?? "0",
            icon: "military_tech",
            color: "text-primary",
        },
    ];

    const activeMetricObj = METRICS.find((m) => m.key === activeMetric) ?? METRICS[0];
    const currentList = topStudents[activeMetricObj.key] ?? [];
    const filteredTopStudents = currentList
        .filter((s) => !nameFilter || s.name.toLowerCase().includes(nameFilter.toLowerCase()))
        .filter((s) => !selectedSection || s.section === selectedSection)
        .slice(0, 10)
        .map((s, i) => ({ ...s, rank: i + 1 }));

    const sectionListForFilter = [...new Set(currentList.map((s) => s.section).filter(Boolean))];

    const topBarKey = activeMetricObj.valueKey;

    const RANK_COLORS = ["#fbbf24", "#94a3b8", "#d97706"];

    const STATUS_CATEGORIES = [
        { key: "notStarted", label: "Not Started", countKey: "notStarted", color: "#64748b", icon: "hourglass_empty" },
        { key: "in_progress", label: "In Progress", countKey: "in_progress", color: "#38bdf8", icon: "progress_activity" },
        { key: "atRisk", label: "At Risk", countKey: "atRisk", color: "#fb7185", icon: "error" },
        { key: "support", label: "Needs Support", countKey: "support", color: "#fbbf24", icon: "tips_and_updates" },
        { key: "onTrack", label: "On Track", countKey: "onTrack", color: "#a3e635", icon: "check_circle" },
    ];

    const computeRisk = (acc) => {
        if (acc === null || acc === 0) return "na";
        if (acc < 60) return "high";
        if (acc < 80) return "moderate";
        return "low";
    };

    const riskStyles = {
        high: { dot: "bg-error shadow-[0_0_8px_#ffb4ab]", text: "text-error" },
        moderate: { dot: "bg-tertiary shadow-[0_0_8px_#ffb77f]", text: "text-tertiary" },
        low: { dot: "bg-green-400 shadow-[0_0_8px_#4ade80]", text: "text-green-400" },
        na: { dot: "bg-slate-500 shadow-[0_0_8px_#64748b]", text: "text-on-surface-variant" },
    };

    const chartData = STATUS_CATEGORIES.map((cat) => ({
        name: cat.label,
        value: chartCounts?.[cat.countKey] ?? 0,
        color: cat.color,
    }));

    const shortHealthLabel = (label) => {
        if (isMobile) return ({ "Not Started": "Not Strt", "Needs Support": "Support", "In Progress": "In Prog", "On Track": "On Track", "At Risk": "At Risk" }[label] ?? label);
        if (isTablet) return ({ "Needs Support": "Needs Sup." }[label] ?? label);
        return label;
    };

    const [selectedCategory, setSelectedCategory] = useState("notStarted");
    const [selectedHealthSection, setSelectedHealthSection] = useState("");

    const selectCategory = (key) => {
        setSelectedCategory(key === selectedCategory ? "" : key);
    };

    const statusSections = [...new Set(students.map((s) => s.section).filter(Boolean))];
    const tableStudents = students
        .filter((s) => !selectedCategory || s.status === selectedCategory)
        .filter((s) => !selectedHealthSection || s.section === selectedHealthSection);

    const ColoredBar = ({ x, y, width, height, payload }) => (
        <rect x={x} y={y} width={width} height={height} fill={payload?.color ?? "#a3e635"} />
    );

    const STATUS_BADGE = {
        onTrack: "bg-green-900/50 text-green-400 border-green-500",
        support: "bg-amber-900/50 text-amber-400 border-amber-500",
        notStarted: "bg-surface-container-high/50 text-on-surface-variant border-outline/20",
        atRisk: "bg-rose-900/50 text-rose-400 border-rose-500",
        in_progress: "bg-sky-900/50 text-sky-400 border-sky-500",
    };

    const statusBadge = (status) => {
        const cfg = STATUS_CATEGORIES.find((c) => c.key === status);
        return (
            <span
                className={`px-3 py-1 rounded-full border-2 text-xs font-black uppercase ${
                    STATUS_BADGE[status] ?? "bg-surface-container-high/50 text-on-surface-variant border-outline/20"
                }`}
            >
                {cfg?.label ?? status}
            </span>
        );
    };

    return (
        <DashboardLayout>
            <Head title="Teacher Dashboard — Word-O-Matic">
                <meta name="description" content="Teacher dashboard on Word-O-Matic — class health at a glance." />
            </Head>
            <div className="mb-10">
                <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-white uppercase italic tracking-tighter mb-2 whitespace-normal break-words [overflow-wrap:anywhere] leading-tight block" title={`Welcome back, ${auth?.user?.name || "Teacher"}!`}>
                    Welcome back, {auth?.user?.name || "Teacher"}!
                </h1>
                <div className="flex items-center gap-3 sm:gap-4 flex-wrap">
                    <p className="text-on-surface-variant font-black uppercase text-[11px] sm:text-xs tracking-widest">
                        All set • Tracking your classes
                    </p>
                    <LiveStatusDot status={status} />
                </div>
            </div>

            {/* 8 cards — lg:grid-cols-4 renders them as exactly 2 rows x 4 columns */}
            <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-3 sm:gap-4 mb-10">
                {stats.map((stat, index) => (
                    <div
                        key={index}
                        className="bg-surface-container border-2 border-outline/20 p-4 sm:p-5 rounded-xl"
                    >
                        <div className="flex items-start justify-between mb-3">
                            <span className={`material-symbols-outlined text-xl sm:text-2xl ${stat.color}`} aria-hidden="true">
                                {stat.icon}
                            </span>
                        </div>
                        <h3 className="text-on-surface-variant text-[10px] sm:text-xs font-black uppercase tracking-widest mb-1">
                            {stat.label}
                        </h3>
                        <p
                            className={`font-black text-on-surface tracking-tight truncate block ${
                                stat.long ? "text-base sm:text-lg" : "text-xl sm:text-2xl"
                            }`}
                            title={String(stat.value)}
                        >
                            {stat.value}
                        </p>
                    </div>
                ))}
            </div>

            <div className="bg-surface-container border-2 border-outline/20 p-4 sm:p-6 rounded-xl mb-8">
                <h3 className="text-on-surface text-sm font-black uppercase tracking-widest mb-6 flex items-center gap-2">
                    <span className="material-symbols-outlined text-quest text-sm" aria-hidden="true">
                        monitoring
                    </span>
                    Class Health Distribution
                </h3>
                <div className="h-[260px] sm:h-[240px] lg:h-[220px] w-full min-w-0">
                    <ResponsiveContainer width="100%" height="100%" min-width={0}>
                        <BarChart
                            data={chartData}
                            margin={{ top: 10, right: isMobile ? 10 : 20, left: 0, bottom: isMobile ? 35 : isTablet ? 28 : 10 }}
                            barCategoryGap="20%"
                        >
                            <XAxis
                                dataKey="name"
                                stroke="#94a3b8"
                                tickLine={false}
                                axisLine={false}
                                interval={0}
                                height={isMobile ? 40 : isTablet ? 32 : 30}
                                tickMargin={8}
                                tick={{ fontSize: isMobile ? 9 : isTablet ? 10 : 11, angle: isMobile ? -25 : isTablet ? -12 : 0, textAnchor: isMobile || isTablet ? "end" : "middle" }}
                                tickFormatter={shortHealthLabel}
                            />
                            <YAxis
                                stroke="#94a3b8"
                                fontSize={11}
                                tickLine={false}
                                axisLine={false}
                                allowDecimals={false}
                            />
                            <CartesianGrid
                                strokeDasharray="3 3"
                                stroke="#1e293b"
                                vertical={false}
                            />
                            <Tooltip
                                contentStyle={{
                                    backgroundColor: "#0f172a",
                                    border: "2px solid #334155",
                                    borderRadius: "12px",
                                }}
                                itemStyle={{
                                    color: "#fff",
                                    fontSize: "12px",
                                    fontWeight: "bold",
                                }}
                                labelStyle={{
                                    color: "#fff",
                                    fontSize: "12px",
                                    fontWeight: "bold",
                                }}
                                formatter={(value) => [`${value} Students`, "Count"]}
                            />
                            <Bar dataKey="value" shape={<ColoredBar />} radius={[6, 6, 0, 0]} barSize={isMobile ? 18 : isTablet ? 22 : undefined} />
                        </BarChart>
                    </ResponsiveContainer>
                </div>

                {/* Legend chips — clickable to filter the student table */}
                <div className="mt-4 flex flex-wrap gap-2">
                    {STATUS_CATEGORIES.map((cat) => (
                        <button
                            key={cat.key}
                            onClick={() => selectCategory(cat.key)}
                            className={`flex items-center gap-2 px-3 py-2 rounded-lg font-black uppercase italic text-xs transition-colors ${
                                selectedCategory === cat.key
                                    ? "bg-accent text-background"
                                    : "bg-surface-container-lowest border-2 border-outline/20 text-on-surface-variant hover:text-accent"
                            }`}
                        >
                            {cat.label} ({chartCounts?.[cat.countKey] ?? 0})
                        </button>
                    ))}
                </div>

                {/* Student table (filtered by category + section) */}
                <div className="mt-6">
                    <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-4">
                        <h4 className="text-white font-black uppercase italic text-sm">
                            {selectedCategory
                                ? `Students: ${STATUS_CATEGORIES.find((c) => c.key === selectedCategory)?.label}`
                                : "All Students"}
                        </h4>
                        <div className="relative min-w-[160px]">
                            <select
                                className="w-full appearance-none bg-surface-container-lowest border-2 border-outline/20 rounded-xl pl-4 pr-10 py-2 text-white font-bold focus:outline-none focus:border-accent cursor-pointer transition-all text-sm"
                                value={selectedHealthSection}
                                onChange={(e) => setSelectedHealthSection(e.target.value)}
                            >
                                <option value="">All Grade &amp; Sections</option>
                                {statusSections.map((section) => (
                                    <option key={section} value={section}>{section}</option>
                                ))}
                            </select>
                            <span className="material-symbols-outlined absolute right-3 top-1/2 -translate-y-1/2 pointer-events-none text-accent">
                                filter_list
                            </span>
                        </div>
                    </div>
                    <div className="block lg:hidden divide-y-2 divide-outline/20 -mx-4 sm:mx-0">
                        {tableStudents.length === 0 ? (
                            <div className="p-8 text-center text-on-surface-variant font-black uppercase text-xs sm:text-sm">No students match the current filters</div>
                        ) : (
                            tableStudents.map((s) => {
                                const wRisk = riskStyles[computeRisk(s.wordBlastAcc)];
                                const pRisk = riskStyles[computeRisk(s.storyQuestAcc)];
                                const fRisk = riskStyles[computeRisk(s.finalAverage)];
                                return (
                                    <div key={s.id} className="p-3 sm:p-4 md:p-5 flex flex-col gap-2 sm:gap-3">
                                        <div className="flex items-center justify-between gap-2 sm:gap-3">
                                            <span className="text-white font-bold whitespace-normal break-words [overflow-wrap:anywhere] leading-tight text-sm sm:text-base flex-1 min-w-0 block" title={s.name}>{s.name}</span>
                                            <span className="shrink-0 scale-90 sm:scale-100">{statusBadge(s.status)}</span>
                                        </div>
                                        <div className="flex items-center gap-3 sm:gap-4 flex-wrap">
                                            <span className="flex items-center gap-2"><span className={`w-2.5 h-2.5 rounded-full ${wRisk.dot}`}></span><span className={`font-black italic text-[11px] sm:text-xs ${wRisk.text}`}>{s.wordBlastAcc ?? 0}% Word Blast</span></span>
                                            <span className="flex items-center gap-2"><span className={`w-2.5 h-2.5 rounded-full ${pRisk.dot}`}></span><span className={`font-black italic text-[11px] sm:text-xs ${pRisk.text}`}>{s.storyQuestAcc ?? 0}% Story Quest</span></span>
                                            <span className="flex items-center gap-2"><span className={`w-2.5 h-2.5 rounded-full ${fRisk.dot}`}></span><span className={`font-black italic text-[11px] sm:text-xs ${fRisk.text}`}>{s.finalAverage != null ? `${s.finalAverage}%` : 'N/A'} Final Average</span></span>
                                        </div>
                                    </div>
                                );
                            })
                        )}
                    </div>
                    <div className="hidden lg:block border-2 border-outline/20 rounded-xl overflow-hidden overflow-x-auto -mx-4 sm:mx-0">
                        <table className="w-full text-left border-collapse min-w-[520px]">
                            <thead>
                                <tr className="border-b-2 border-outline/20 bg-surface-container-lowest">
                                    <th className="px-4 py-2 text-on-surface-variant font-black uppercase text-xs tracking-widest">Name</th>
                                    <th className="px-4 py-2 text-on-surface-variant font-black uppercase text-xs tracking-widest text-right">Word Blast</th>
                                    <th className="px-4 py-2 text-on-surface-variant font-black uppercase text-xs tracking-widest text-right">Story Quest</th>
                                    <th className="px-4 py-2 text-amber-400 font-black uppercase text-xs tracking-widest text-right">Final Avg</th>
                                    <th className="px-4 py-2 text-on-surface-variant font-black uppercase text-xs tracking-widest">Status</th>
                                </tr>
                            </thead>
                            <tbody className="divide-y divide-outline/20">
                                {tableStudents.length === 0 ? (
                                    <tr>
                                        <td
                                            colSpan="5"
                                            className="px-4 py-8 text-center text-on-surface-variant/50 font-black uppercase tracking-widest text-sm"
                                        >
                                            No students match the current filters
                                        </td>
                                    </tr>
                                ) : (
                                    tableStudents.map((s) => {
                                        const wRisk = riskStyles[computeRisk(s.wordBlastAcc)];
                                        const pRisk = riskStyles[computeRisk(s.storyQuestAcc)];
                                        const fRisk = riskStyles[computeRisk(s.finalAverage)];
                                        return (
                                        <tr
                                            key={s.id}
                                            className="hover:bg-surface-container/50 transition-colors"
                                        >
                                            <td className="px-4 py-3 text-white font-bold whitespace-normal break-words [overflow-wrap:anywhere] leading-tight" title={s.name}>{s.name}</td>
                                            <td className="px-4 py-3">
                                                <div className="flex items-center justify-end gap-2">
                                                    <div className={`w-2.5 h-2.5 rounded-full ${wRisk.dot}`}></div>
                                                    <span className={`font-black italic ${wRisk.text}`}>{s.wordBlastAcc ?? 0}%</span>
                                                </div>
                                            </td>
                                            <td className="px-4 py-3">
                                                <div className="flex items-center justify-end gap-2">
                                                    <div className={`w-2.5 h-2.5 rounded-full ${pRisk.dot}`}></div>
                                                    <span className={`font-black italic ${pRisk.text}`}>{s.storyQuestAcc ?? 0}%</span>
                                                </div>
                                            </td>
                                            <td className="px-4 py-3">
                                                <div className="flex items-center justify-end gap-2">
                                                    <div className={`w-2.5 h-2.5 rounded-full ${fRisk.dot}`}></div>
                                                    <span className={`font-black italic ${fRisk.text}`}>{s.finalAverage != null ? `${s.finalAverage}%` : 'N/A'}</span>
                                                </div>
                                            </td>
                                            <td className="px-4 py-3">{statusBadge(s.status)}</td>
                                        </tr>
                                        );
                                    })
                                )}
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <div className="bg-surface-container border-2 border-outline/20 p-4 sm:p-6 rounded-xl mb-8">
                <div className="flex flex-col md:flex-row md:items-center justify-between gap-6 mb-6">
                    <h2 className="text-xl font-black text-on-surface uppercase tracking-tight flex items-center gap-3">
                        <span className="material-symbols-outlined text-quest" aria-hidden="true">
                            analytics
                        </span>
                        Section Performance Overview
                    </h2>
                  
                </div>
                <div className="block lg:hidden divide-y-2 divide-outline/20 -mx-4 sm:mx-0">
                    {sectionPerformance.length === 0 ? (
                        <div className="p-8 text-center text-on-surface-variant font-black uppercase text-xs sm:text-sm">No section data available</div>
                    ) : (
                        sectionPerformance.map((item, idx) => {
                            const wRisk = riskStyles[computeRisk(item.avg_read)];
                            const pRisk = riskStyles[computeRisk(item.avg_speak)];
                            const fRisk = riskStyles[computeRisk(item.final_average)];
                            return (
                                <div key={idx} className="p-3 sm:p-4 md:p-5 flex flex-col gap-2 sm:gap-3">
                                    <div className="flex items-center justify-between gap-2 sm:gap-3">
                                        <span className="text-white font-black whitespace-normal break-words [overflow-wrap:anywhere] leading-tight text-sm sm:text-base flex-1 min-w-0 block" title={item.section}>{item.section}</span>
                                        <span className={`px-2 sm:px-3 py-1 rounded-full border-2 text-[10px] sm:text-xs font-black uppercase shrink-0 ${item.status === "On Track" ? "bg-green-900/50 text-green-400 border-green-500" : item.status === "Needs Support" ? "bg-amber-900/50 text-amber-400 border-amber-500" : item.status === "Not Started" ? "bg-surface-container-high/50 text-on-surface-variant border-outline/20" : "bg-rose-900/50 text-rose-400 border-rose-500"}`}>{item.status}</span>
                                    </div>
                                    <div className="text-[11px] sm:text-xs text-on-surface-variant font-black uppercase">Total Students: <span className="text-white">{item.student_count}</span></div>
                                    <div className="flex items-center gap-3 sm:gap-4 flex-wrap">
                                        <span className="flex items-center gap-2"><span className={`w-2.5 h-2.5 rounded-full ${wRisk.dot}`}></span><span className={`font-black italic text-[11px] sm:text-xs ${wRisk.text}`}>{item.avg_read}% Word Blast</span></span>
                                        <span className="flex items-center gap-2"><span className={`w-2.5 h-2.5 rounded-full ${pRisk.dot}`}></span><span className={`font-black italic text-[11px] sm:text-xs ${pRisk.text}`}>{item.avg_speak}% Story Quest</span></span>
                                        <span className="flex items-center gap-2"><span className={`w-2.5 h-2.5 rounded-full ${fRisk.dot}`}></span><span className={`font-black italic text-[11px] sm:text-xs ${fRisk.text}`}>{item.final_average != null ? `${item.final_average}%` : 'N/A'} Final Average</span></span>
                                    </div>
                                </div>
                            );
                        })
                    )}
                </div>
                <div className="hidden lg:block overflow-x-auto -mx-4 sm:mx-0">
                    <table className="w-full text-left border-collapse">
                        <thead>
                            <tr className="border-b-4 border-outline/20">
                                <th className="px-6 py-4 text-on-surface-variant font-black uppercase text-xs tracking-widest">
                                    Section
                                </th>
                                <th className="px-6 py-4 text-on-surface-variant font-black uppercase text-xs tracking-widest text-center">
                                    Total Students
                                </th>
                                <th className="px-6 py-4 text-on-surface-variant font-black uppercase text-xs tracking-widest">
                                    AVG. WORD BLAST
                                </th>
                                <th className="px-6 py-4 text-on-surface-variant font-black uppercase text-xs tracking-widest">
                                    AVG. STORY QUEST
                                </th>
                                <th className="px-6 py-4 text-amber-400 font-black uppercase text-xs tracking-widest">
                                    FINAL AVG
                                </th>
                                <th className="px-6 py-4 text-on-surface-variant font-black uppercase text-xs tracking-widest">
                                    FINAL STATUS
                                </th>
                             
                            </tr>
                        </thead>
                        <tbody className="divide-y-2 divide-outline/20">
                            {sectionPerformance.map((item, idx) => {
                                        const wRisk = riskStyles[computeRisk(item.avg_read)];
                                        const pRisk = riskStyles[computeRisk(item.avg_speak)];
                                        const fRisk = riskStyles[computeRisk(item.final_average)];
                                        return (
                                    <tr
                                        key={idx}
                                        className="hover:bg-surface-container/50 transition-all"
                                    >
                                        <td className="px-6 py-4 text-white font-bold">
                                            {item.section}
                                        </td>
                                        <td className="px-6 py-4 text-white text-center font-bold">
                                            {item.student_count}
                                        </td>
                                        <td className="px-6 py-4">
                                            <div className="flex items-center gap-2">
                                                <div className={`w-3 h-3 rounded-full ${wRisk.dot}`}></div>
                                                <span className={`font-black italic ${wRisk.text}`}>{item.avg_read}%</span>
                                            </div>
                                        </td>
                                        <td className="px-6 py-4">
                                            <div className="flex items-center gap-2">
                                                <div className={`w-3 h-3 rounded-full ${pRisk.dot}`}></div>
                                                <span className={`font-black italic ${pRisk.text}`}>{item.avg_speak}%</span>
                                            </div>
                                        </td>
                                        <td className="px-6 py-4">
                                            <div className="flex items-center gap-2">
                                                <div className={`w-3 h-3 rounded-full ${fRisk.dot}`}></div>
                                                <span className={`font-black italic ${fRisk.text}`}>{item.final_average != null ? `${item.final_average}%` : 'N/A'}</span>
                                            </div>
                                        </td>
                                        <td className="px-6 py-4">
                                            <span
                                                className={`px-3 py-1 rounded-full border-2 text-xs font-black uppercase ${
                                                    item.status === "On Track"
                                                        ? "bg-green-900/50 text-green-400 border-green-500"
                                                        : item.status ===
                                                            "Needs Support"
                                                          ? "bg-amber-900/50 text-amber-400 border-amber-500"
                                                          : item.status === "Not Started"
                                                            ? "bg-surface-container-high/50 text-on-surface-variant border-outline/20"
                                                            : "bg-rose-900/50 text-rose-400 border-rose-500"
                                                }`}
                                            >
                                                {item.status}
                                            </span>
                                        </td>
                                    </tr>
                                        );
                                    })}
                            {sectionPerformance.length === 0 && (
                                <tr>
                                    <td
                                        colSpan="7"
                                        className="px-6 py-10 text-center text-on-surface-variant/50 font-black uppercase tracking-widest"
                                    >
                                        No section data available
                                    </td>
                                </tr>
                            )}
                        </tbody>
                    </table>
                </div>
            </div>

            {/* Top Performing Students */}
            <div className="bg-surface-container border-4 border-outline/20 p-4 sm:p-6 md:p-10 rounded-xl  mb-10">
                <div className="flex flex-col lg:flex-row lg:items-end lg:justify-between gap-4 mb-6 lg:mb-8">
                    <div className="flex flex-col sm:flex-row sm:items-center gap-3 sm:gap-4 flex-wrap">
                        <h2 className="text-lg sm:text-xl md:text-2xl font-black text-white uppercase italic flex items-center gap-2 sm:gap-3">
                            <span className="material-symbols-outlined text-yellow-400 text-xl sm:text-2xl">
                                leaderboard
                            </span>
                            Top Performing Students
                        </h2>
                        <div className="flex items-center gap-1 bg-surface-container-lowest border-2 border-outline/20 rounded-xl p-1 overflow-x-auto max-w-full">
                            {METRICS.map((metric) => (
                                <button
                                    key={metric.key}
                                    onClick={() => setActiveMetric(metric.key)}
                                    className={`flex items-center gap-1 sm:gap-1.5 px-3 sm:px-4 py-1.5 sm:py-2 rounded-lg font-black uppercase italic text-[11px] sm:text-xs transition-all whitespace-nowrap ${
                                        activeMetric === metric.key
                                            ? "bg-accent text-slate-950 shadow-[2px_2px_0_0_#3f6212]"
                                            : "text-on-surface-variant hover:text-accent"
                                    }`}
                                >
                                    <span className="material-symbols-outlined text-xs sm:text-sm">{metric.icon}</span>
                                    {metric.label}
                                </button>
                            ))}
                        </div>
                    </div>
                    <div className="flex flex-col sm:flex-row gap-3 flex-wrap">
                        <div className="relative flex-1 min-w-0 sm:min-w-[200px]">
                            <input
                                type="text"
                                placeholder="Search name..."
                                value={nameFilter}
                                onChange={(e) => setNameFilter(e.target.value)}
                                className="w-full bg-surface-container-lowest border-2 border-outline/20 rounded-xl pl-10 pr-4 py-3 text-white font-bold focus:outline-none focus:border-accent transition-all text-sm"
                            />
                            <span className="material-symbols-outlined absolute left-3 top-1/2 -translate-y-1/2 text-on-surface-variant text-lg">
                                search
                            </span>
                        </div>
                        <div className="relative flex-1 min-w-[140px] sm:flex-none sm:min-w-[160px]">
                            <select
                                className="w-full appearance-none bg-surface-container-lowest border-2 border-outline/20 rounded-xl pl-4 pr-10 py-3 text-white font-bold focus:outline-none focus:border-accent cursor-pointer transition-all text-sm"
                                value={selectedSection}
                                onChange={(e) => setSelectedSection(e.target.value)}
                            >
                                <option value="">All Grade &amp; Sections</option>
                                {sectionListForFilter.map((section) => (
                                    <option key={section} value={section}>{section}</option>
                                ))}
                            </select>
                            <span className="material-symbols-outlined absolute right-3 top-1/2 -translate-y-1/2 pointer-events-none text-accent">
                                filter_list
                            </span>
                        </div>
                    </div>
                </div>
                {filteredTopStudents.length > 0 ? (
                    <div
                        className="w-full"
                        style={{ height: `${Math.max(200, filteredTopStudents.length * 50)}px` }}
                    >
                        <ResponsiveContainer width="100%" height="100%" min-width={0}>
                            <BarChart
                                layout="vertical"
                                data={filteredTopStudents}
                                margin={{
                                    top: 10,
                                    right: 30,
                                    left: 20,
                                    bottom: 5,
                                }}
                            >
                                <CartesianGrid
                                    strokeDasharray="3 3"
                                    stroke="#1e293b"
                                    horizontal={false}
                                />
                                <XAxis
                                    type="number"
                                    stroke="#94a3b8"
                                    tickFormatter={(value) => value.toLocaleString()}
                                />
                                <YAxis
                                    dataKey="name"
                                    type="category"
                                    stroke="#94a3b8"
                                    width={isMobile ? 110 : isTablet ? 160 : 210}
                                    tick={({ x, y, payload, index }) => {
                                        const s = filteredTopStudents[index];
                                        const isRank = s && s.rank <= 3;
                                        const w = isMobile ? 110 : isTablet ? 160 : 210;
                                        return (
                                            <g transform={`translate(${x},${y})`}>
                                                <foreignObject x={-w} y={-12} width={w} height={28}>
                                                    <div className="flex items-center justify-end gap-1 sm:gap-1.5 w-full h-full pr-2 sm:pr-3">
                                                        {isRank && (
                                                            <span className="material-symbols-outlined text-[13px] sm:text-[15px] leading-none" style={{ color: RANK_COLORS[s.rank - 1] }}>
                                                                emoji_events
                                                            </span>
                                                        )}
                                                        <span className="text-xs sm:text-sm font-bold whitespace-normal break-words [overflow-wrap:anywhere] leading-tight block" style={{ color: '#e2e8f0' }} title={payload.value}>
                                                            {payload.value}
                                                        </span>
                                                    </div>
                                                </foreignObject>
                                            </g>
                                        );
                                    }}
                                />
                                <Tooltip
                                    cursor={{ fill: "rgba(255,255,255,0.1)" }}
                                    content={({ active, payload }) => {
                                        if (!active || !payload?.length) return null;
                                        const s = payload[0].payload;
                                        return (
                                            <div className="bg-surface-container-lowest border-2 border-outline/20 rounded-xl px-4 py-3 shadow-lg">
                                                <p className="text-white font-black text-sm mb-2 flex items-center gap-1.5">
                                                    {s.rank <= 3 && (
                                                        <span className="material-symbols-outlined text-base" style={{ color: RANK_COLORS[s.rank - 1] }}>
                                                            emoji_events
                                                        </span>
                                                    )}
                                                    <span>{s.name}</span>
                                                </p>
                                                     <div className="space-y-1 text-xs">
                                                     <p className="font-black text-accent">
                                                         {activeMetricObj.label}:{" "}
                                                         {activeMetricObj.valueKey === "points"
                                                             ? `${s.points?.toLocaleString() ?? 0}`
                                                             : `${s[activeMetricObj.valueKey] ?? 0}%`}
                                                     </p>
                                                      <p className="text-on-surface-variant font-semibold">Grade &amp; Section: {s.section || 'N/A'}</p>
                                                      <p className="text-purple-400 font-semibold">Word Blast: {s.wordBlastAcc ?? 0}%</p>
                                                      <p className="text-cyan-400 font-semibold">Story Quest: {s.storyQuestAcc ?? 0}%</p>
                                                      <p className="text-amber-400 font-semibold">Final Avg: {s.finalAverage != null ? `${s.finalAverage}%` : 'N/A'}</p>
                                                 </div>
                                            </div>
                                        );
                                    }}
                                />
                                <Bar dataKey={topBarKey} radius={[10, 10, 10, 10]}>
                                    {filteredTopStudents.map((entry, index) => (
                                        <Cell
                                            key={`cell-${index}`}
                                            fill={index < 3 ? RANK_COLORS[index] : "#a3e635"}
                                        />
                                    ))}
                                </Bar>
                            </BarChart>
                        </ResponsiveContainer>
                    </div>
                ) : (
                    <div className="text-center py-10 text-on-surface-variant/50 font-black uppercase tracking-widest text-sm">
                        No students match the current filters
                    </div>
                )}
            </div>
        </DashboardLayout>
    );
}
