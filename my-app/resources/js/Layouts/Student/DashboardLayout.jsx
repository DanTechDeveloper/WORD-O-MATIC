import { Link, usePage } from "@inertiajs/react";
import { useEffect, useState } from "react";
import StudentProfile from "../../Components/Student/StudentProfile";
import ArcadeBackground from "../../Components/Shared/ArcadeBackground";
import { isBadgeUnseen, subscribeBadgeUnseen } from "../../utils/badgeUnseen";

function BottomNav({ disableNav }) {
    const { url } = usePage();
    const isActive = (path) => url.startsWith(path);
    const [badgeUnseen, setBadgeUnseen] = useState(() => isBadgeUnseen());
    useEffect(() => subscribeBadgeUnseen(setBadgeUnseen), []);

    return (
        <nav className={`fixed bottom-0 left-0 right-0 h-16 sm:h-20 bg-background border-t-2 border-outline/30 z-40 flex items-center justify-around px-2 sm:px-4 ${disableNav ? "pointer-events-none" : ""}`}>
            <Link
                href="/student/dashboard"
                className={`flex flex-col items-center gap-0.5 px-3 sm:px-6 py-1.5 sm:py-2 rounded-lg transition-colors ${
                    isActive("/student/dashboard") && !isActive("/student/leaderboards") && !isActive("/student/badges")
                        ? "text-lime-400"
                        : "text-on-surface-variant/60 hover:text-on-surface-variant"
                }`}
            >
                <span className="material-symbols-outlined text-2xl sm:text-3xl" style={{ fontVariationSettings: "'FILL' 1" }}>
                    home
                </span>
                <span className="text-xs font-black uppercase tracking-wider">Home</span>
            </Link>
            <Link
                href="/student/leaderboards"
                className={`flex flex-col items-center gap-0.5 px-3 sm:px-6 py-1.5 sm:py-2 rounded-lg transition-colors ${
                    isActive("/student/leaderboards")
                        ? "text-lime-400"
                        : "text-on-surface-variant/60 hover:text-on-surface-variant"
                }`}
            >
                <span className="material-symbols-outlined text-2xl sm:text-3xl" style={{ fontVariationSettings: "'FILL' 1" }}>
                    leaderboard
                </span>
                <span className="text-xs font-black uppercase tracking-wider">Scores</span>
            </Link>
            <Link
                href="/student/badges"
                className={`relative flex flex-col items-center gap-0.5 px-3 sm:px-6 py-1.5 sm:py-2 rounded-lg transition-colors ${
                    isActive("/student/badges")
                        ? "text-lime-400"
                        : "text-on-surface-variant/60 hover:text-on-surface-variant"
                }`}
            >
                <span className="material-symbols-outlined text-2xl sm:text-3xl" style={{ fontVariationSettings: "'FILL' 1" }}>
                    military_tech
                </span>
                {badgeUnseen && !isActive("/student/badges") && (
                    <span className="absolute top-1.5 -right-1 flex w-3 h-3" aria-hidden="true">
                        <span className="absolute inline-flex h-full w-full rounded-full bg-red-500 opacity-75 animate-ping" />
                        <span className="relative inline-flex w-3 h-3 rounded-full bg-red-500 border-2 border-background" />
                    </span>
                )}
                <span className="text-xs font-black uppercase tracking-wider">Badges</span>
            </Link>
        </nav>
    );
}

export default function DashboardLayout({ children, disableNav }) {
    return (
        <div className="bg-background text-on-background font-body-md min-h-screen relative isolate">
            <ArcadeBackground />
            <div className="fixed inset-0 pointer-events-none opacity-[0.02]"
                style={{
                    backgroundImage: `radial-gradient(circle, rgba(209,188,255,0.4) 1px, transparent 1px)`,
                    backgroundSize: '32px 32px',
                }}
            />
            <StudentProfile disableNav={disableNav} />
            <main className="w-[92%] mx-auto pt-[72px] lg:pt-[88px] pb-24">
                {children}
            </main>
            <BottomNav disableNav={disableNav} />
        </div>
    );
}
