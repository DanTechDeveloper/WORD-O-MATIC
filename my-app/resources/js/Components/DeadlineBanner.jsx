import { usePage } from "@inertiajs/react";
import { getDeadlineInfo } from "@/hooks/Student/useDeadlineStatus";

export default function DeadlineBanner({ message, deadline: deadlineProp }) {
    const pageDeadline = usePage().props.auth?.deadline ?? deadlineProp ?? null;
    const info = getDeadlineInfo(pageDeadline);

    if (message) {
        return (
            <div className="mb-6 p-4 bg-amber-500/10 border border-amber-500 rounded-xl flex items-start gap-3">
                <span className="material-symbols-outlined text-amber-600" style={{ fontVariationSettings: "'FILL' 1" }}>
                    emoji_events
                </span>
                <p className="text-amber-600 font-semibold">{message}</p>
            </div>
        );
    }

    if (info.phase === "none" || !info.deadlineDate) return null;

    if (info.phase === "closed") {
        return (
            <div className="mb-6 p-4 bg-amber-500/10 border border-amber-500 rounded-xl flex items-start gap-3">
                <span className="material-symbols-outlined text-amber-600" style={{ fontVariationSettings: "'FILL' 1" }}>
                    school
                </span>
                <p className="text-amber-600 font-semibold">
                    Practice time! You can still play. Points and badges won’t count now. Keep having fun!
                </p>
            </div>
        );
    }

    if (info.phase === "approaching") {
        // ponytail: ceil means <60s shows as "1 minute" (not "1 hour"); no live ticker, so no fake seconds.
        const timeLeft =
            info.minutesLeft < 60 ? `${info.minutesLeft} minute${info.minutesLeft !== 1 ? "s" : ""}`
            : info.hoursLeft < 24 ? `${info.hoursLeft} hour${info.hoursLeft !== 1 ? "s" : ""}`
            : `${info.daysLeft} day${info.daysLeft !== 1 ? "s" : ""}`;
        return (
            <div className="mb-6 p-4 bg-amber-500/10 border border-amber-500 rounded-xl flex items-start gap-3">
                <span className="material-symbols-outlined text-amber-600" style={{ fontVariationSettings: "'FILL' 1" }}>
                    warning
                </span>
                <p className="text-amber-600 font-semibold">
                    Almost there! Only {timeLeft} left. Keep playing — your points still count!
                </p>
            </div>
        );
    }

    // upcoming — more than 3 days left, still show deadline so student can plan
    const days = `${info.daysLeft} day${info.daysLeft !== 1 ? "s" : ""}`;
    return (
        <div className="mb-6 p-4 bg-sky-500/10 border border-sky-500 rounded-xl flex items-start gap-3">
            <span className="material-symbols-outlined text-sky-600" style={{ fontVariationSettings: "'FILL' 1" }}>
                calendar_month
            </span>
            <p className="text-sky-700 font-semibold">
                The game is on! You have {days} days left. Keep playing! Your points count!
            </p>
        </div>
    );
}
