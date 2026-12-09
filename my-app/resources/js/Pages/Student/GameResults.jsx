import { Head, Link, usePage } from "@inertiajs/react";
import { useState } from "react";
import BadgeUnlockModal from "@/Components/Student/BadgeUnlockModal";
import NextBadge from "@/Components/Student/NextBadge";
import StatTile from "@/Components/Student/StatTile";
import DeadlineBanner from "@/Components/DeadlineBanner";
import ArcadeBackground from "@/Components/Shared/ArcadeBackground";
import { getDeadlineInfo } from "@/hooks/Student/useDeadlineStatus";
import { markBadgeUnseen } from "@/utils/badgeUnseen";

// ponytail: headlines stay short — the h1 is whitespace-nowrap, so long
// lines overflow on small screens. Two words max per pool entry.
const HEADLINES = {
    zero: ["NICE START!", "GOOD TRY!", "NEXT TIME!"],
    low: ["YOU GOT THIS!", "KEEP GOING!", "GOOD TRY!"],
    mid: ["GREAT JOB!", "NICE WORK!", "KEEP IT UP!"],
    high: ["INCREDIBLE!", "OUTSTANDING!", "AMAZING!"],
};

export default function GameResults({
    session,
    moduleTitle,
    totalItems,
    badgeProgress,
    moduleLevel,
    nextModuleLevel,
    isMaxLevel,
    deadlineHit,
    bestScore = 0,
    isTutorial = false,
    isPractice = false,
}) {
    const displayScore = parseInt(session.score) || 0;
    const accuracyPct = parseFloat(session.accuracy) || 0;
    const isPracticeMode = !!isPractice;
    const isPerfect = !deadlineHit && !isPracticeMode && accuracyPct >= 100;
    const headlinePool =
        displayScore === 0
            ? HEADLINES.zero
            : accuracyPct >= 80
              ? HEADLINES.high
              : accuracyPct >= 60
                ? HEADLINES.mid
                : HEADLINES.low;
    const headline = isPerfect ? "PERFECT!" : headlinePool[session.id % headlinePool.length];
    const { flash, auth } = usePage().props;
    const isGlobalClosed = getDeadlineInfo(auth?.deadline).phase === "closed";
    const newBadgeSlugs = flash?.new_badges?.map((b) => b.slug) ?? [];
    // ponytail: Dashboard AvatarSpeechBubble is now the tutorial-complete end, not GameResults
    const newBadges = badgeProgress?.filter((b) => newBadgeSlugs.includes(b.slug)) ?? [];
    const [badgeFlowDone, setBadgeFlowDone] = useState(false);

    const isHomeOnly = !!deadlineHit || (isGlobalClosed && !isPracticeMode);
    const showNextLevel = !isMaxLevel && !!nextModuleLevel;

    // ponytail: the next badge must be claimable from the mode just played —
    // badges.mode (word | paragraph | shared) is the seed SOT, so a Word Blast
    // round never points at Story Explorer and vice versa. `shared` stays
    // (points + accuracy are either-mode); threshold != null drops the action
    // badges, which have no progress bar to draw. No match = no card, which
    // GameResults already guards — that is the honest outcome.
    const nextBadge =
        badgeProgress
            ?.filter((b) => !b.is_earned)
            .filter(
                (b) =>
                    b.threshold != null &&
                    (b.mode === session.module_type || b.mode === "shared"),
            )
            .sort((a, b) => {
                const ap = a.threshold > 0 ? a.current_value / a.threshold : 0;
                const bp = b.threshold > 0 ? b.current_value / b.threshold : 0;
                return bp - ap;
            })[0] ?? null;

    const renderResults = () => (
        <div className="bg-background text-on-background font-body-md relative isolate overflow-hidden">
            <ArcadeBackground />
            <Head title="Game Results — Word-O-Matic">
                <meta name="description" content="Your game results on Word-O-Matic." />
            </Head>
            <div className="relative h-screen flex flex-col items-center justify-center px-4 xs:px-5 sm:px-6 py-8 sm:py-12">

                <div className="w-full max-w-[92vw] sm:max-w-lg lg:max-w-xl mx-auto flex flex-col gap-6 sm:gap-8 animate-fade-in px-1 sm:px-0">
                    <div className="text-center px-2 sm:px-0 max-w-[98vw] sm:max-w-[64ch] mx-auto overflow-visible">
                        <h1 className="font-black text-primary uppercase leading-none tracking-tight whitespace-nowrap overflow-visible text-[clamp(1rem,5.2vw,2.8rem)] xs:text-[clamp(1.1rem,5vw,3rem)] sm:text-[clamp(1.5rem,4.5vw,3.5rem)] md:text-[clamp(2rem,4vw,4rem)]">
                            {deadlineHit ? "TIME'S UP!" : headline}
                        </h1>
                        <p className="text-lg font-bold text-on-surface-variant uppercase tracking-wider mt-2">
                            {moduleTitle}
                        </p>
                    </div>

                    {deadlineHit && (
                        <DeadlineBanner message="Great game! Points and badges won't count this time. You still played great!" />
                    )}
                    {isPracticeMode && (
                        <div className="mb-6 p-4 bg-sky-500/10 border border-sky-500 rounded-xl flex items-start gap-3">
                            <span className="material-symbols-outlined text-sky-600" style={{ fontVariationSettings: "'FILL' 1" }}>school</span>
                            <p className="text-sky-700 font-semibold">Practice time! You can still play. Points and badges won’t count now. Keep having fun!</p>
                        </div>
                    )}

                    {!isTutorial && (
                        <div className="flex gap-3 sm:gap-4">
                            <StatTile
                                label="Best"
                                value={`${bestScore}/${totalItems}`}
                                valueClassName="text-quest"
                                note={bestScore > displayScore ? "Your best stays safe!" : bestScore === displayScore && bestScore > 0 ? "New best!" : undefined}
                            />
                            <StatTile
                                label={deadlineHit ? "You played" : isPracticeMode ? "Practice" : "Score"}
                                value={`${displayScore}/${totalItems}`}
                                valueClassName={deadlineHit || isPracticeMode ? "text-on-surface-variant" : "text-accent"}
                                note={
                                    deadlineHit
                                        ? "Points not counted — deadline passed"
                                        : isPracticeMode
                                          ? "Practice — not saved"
                                          : undefined
                                }
                            />
                        </div>
                    )}

                    <div className="text-center font-bold text-accent flex items-center justify-center gap-1.5 sm:gap-2 whitespace-nowrap max-w-[96vw] overflow-visible mx-auto text-[clamp(0.75rem,3.8vw,1.25rem)] xs:text-[clamp(0.85rem,3.5vw,1.3rem)] sm:text-[clamp(0.875rem,3.2vw,1.4rem)] md:text-[clamp(1rem,2.2vw,1.5rem)]">
                        <span
                            className="material-symbols-outlined text-xl sm:text-2xl shrink-0"
                            style={{ fontVariationSettings: "'FILL' 1" }}
                        >
                            sentiment_very_satisfied
                        </span>
                        {isPerfect
                            ? "Amazing!"
                            : accuracyPct >= 80
                              ? "Outstanding!"
                              : accuracyPct >= 60
                                ? "Great progress!"
                                : accuracyPct >= 40
                                  ? "Good try!"
                                  : "Keep going!"}
                    </div>

                    {!deadlineHit && !isPracticeMode && !isTutorial && nextBadge && (
                        <NextBadge badge={nextBadge} />
                    )}

                    {/* ponytail: practice unlocks the next level (status-only write), so Again/Next work like the scored flow; historic deadlineHit rounds stay Home-only */}
                    {isHomeOnly ? (
                        <div className="flex gap-4">
                            <Link
                                href="/student/dashboard"
                                className="flex-1 bg-primary text-on-primary font-bold py-4 sm:py-5 rounded-2xl border border-surface-variant/20 text-sm sm:text-base uppercase tracking-wider active:scale-[0.97] transition-all hover:brightness-110 text-center flex items-center justify-center"
                            >
                                <span className="material-symbols-outlined mr-2">
                                    home
                                </span>
                                Home
                            </Link>
                        </div>
                    ) : (
                        <div className="flex flex-col sm:flex-row gap-3 sm:gap-4">
                            {showNextLevel ? (
                                <Link
                                    href={`/student/gameplay${session.module_type === "word" ? "Read" : "Speak"}Mode/${nextModuleLevel}`}
                                    data-sfx="major"
                                    className="flex-1 bg-primary text-on-primary font-bold py-4 sm:py-5 rounded-2xl border border-surface-variant/20 text-sm sm:text-base uppercase tracking-wider active:scale-[0.97] transition-all hover:brightness-110 text-center flex items-center justify-center"
                                >
                                    <span className="material-symbols-outlined mr-2">
                                        arrow_forward
                                    </span>
                                    Next Level
                                </Link>
                            ) : (
                                <Link
                                    href={`/student/${session.module_type === "word" ? "readModeLevels" : "speakModeLevels"}`}
                                    data-sfx="major"
                                    className="flex-1 bg-primary text-on-primary font-bold py-4 sm:py-5 rounded-2xl border border-surface-variant/20 text-sm sm:text-base uppercase tracking-wider active:scale-[0.97] transition-all hover:brightness-110 text-center flex items-center justify-center"
                                >
                                    <span
                                        className="material-symbols-outlined mr-2"
                                        style={{
                                            fontVariationSettings:
                                                "'FILL' 1",
                                        }}
                                    >
                                        menu_book
                                    </span>
                                    Levels
                                </Link>
                            )}
                            <Link
                                href={`/student/gameplay${session.module_type === "word" ? "Read" : "Speak"}Mode/${moduleLevel}`}
                                className="flex-1 bg-surface-container-high text-on-surface font-bold py-4 sm:py-5 rounded-2xl border border-surface-variant/20 text-sm sm:text-base uppercase tracking-wider active:scale-[0.97] transition-all hover:bg-surface-container-highest text-center flex items-center justify-center"
                            >
                                <span className="material-symbols-outlined mr-2">
                                    replay
                                </span>
                                Again
                            </Link>
                            <Link
                                href="/student/dashboard"
                                className="flex-1 bg-transparent text-on-surface-variant font-bold py-4 sm:py-5 rounded-2xl border border-transparent text-sm sm:text-base uppercase tracking-wider active:scale-[0.97] transition-all hover:bg-surface-container-high/40 hover:text-on-surface text-center flex items-center justify-center"
                            >
                                <span className="material-symbols-outlined mr-2">
                                    home
                                </span>
                                Home
                            </Link>
                        </div>
                    )}
                </div>
            </div>
        </div>
    );

    if (newBadges.length > 0 && !badgeFlowDone && !isPracticeMode) {
        return (
            <div className="bg-background text-on-background font-body-md relative isolate overflow-hidden">
                <ArcadeBackground />
                <BadgeUnlockModal
                    badges={newBadges}
                    show
                    onContinue={() => { setBadgeFlowDone(true); markBadgeUnseen(); }}
                />
            </div>
        );
    }

    return renderResults();
}
    