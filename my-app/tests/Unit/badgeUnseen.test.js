// @vitest-environment happy-dom
// ponytail: locks the "new badge" nudge. flash.new_badges lives for ONE request,
// so a dot that only read flash would vanish exactly when the student taps Home
// on GameResults. Tab-scoped flag + live subscription instead: the dot must
// appear while the Dashboard is already mounted, because dismissing the badge
// modal does not navigate.
import fs from "fs";
import { beforeEach, describe, expect, it, vi } from "vitest";

const read = (p) => fs.readFileSync(p, "utf8");

describe("badgeUnseen store", () => {
    beforeEach(() => {
        vi.resetModules();
        sessionStorage.clear();
    });

    it("starts unseen=false when no flag exists", async () => {
        const { isBadgeUnseen } = await import("@/utils/badgeUnseen");

        expect(isBadgeUnseen()).toBe(false);
    });

    it("mark writes the tab flag, clear removes it", async () => {
        const { markBadgeUnseen, clearBadgeUnseen, isBadgeUnseen } = await import(
            "@/utils/badgeUnseen"
        );

        markBadgeUnseen();
        expect(isBadgeUnseen()).toBe(true);
        expect(sessionStorage.getItem("wordomaticBadgeUnseen")).toBe("1");

        clearBadgeUnseen();
        expect(isBadgeUnseen()).toBe(false);
        expect(sessionStorage.getItem("wordomaticBadgeUnseen")).toBeNull();
    });

    it("publishes mark and clear to subscribers; unsubscribe stops them", async () => {
        const { markBadgeUnseen, clearBadgeUnseen, subscribeBadgeUnseen } = await import(
            "@/utils/badgeUnseen"
        );
        const seen = [];
        const unsubscribe = subscribeBadgeUnseen((value) => seen.push(value));

        markBadgeUnseen();
        clearBadgeUnseen();
        unsubscribe();
        markBadgeUnseen();

        expect(seen).toEqual([true, false]);
        clearBadgeUnseen();
    });
});

describe("badge red dot wiring (source-lock)", () => {
    const layout = read("resources/js/Layouts/Student/DashboardLayout.jsx");
    const dashboard = read("resources/js/Pages/Student/Dashboard.jsx");
    const results = read("resources/js/Pages/Student/GameResults.jsx");
    const badges = read("resources/js/Pages/Student/Badges.jsx");

    it("BottomNav reads and subscribes to the store", () => {
        expect(layout).toContain('from "../../utils/badgeUnseen"');
        expect(layout).toContain("const [badgeUnseen, setBadgeUnseen] = useState(() => isBadgeUnseen());");
        expect(layout).toContain("useEffect(() => subscribeBadgeUnseen(setBadgeUnseen), []);");
    });

    it("dot renders on the Badges tab and hides on the Badges page itself", () => {
        expect(layout).toContain('badgeUnseen && !isActive("/student/badges") &&');
    });

    it("the unseen dot pulses red with no reduced-motion off switch", () => {
        expect(layout).toContain("animate-ping");
        expect(layout).toContain("bg-red-500");
        expect(layout).not.toContain("motion-reduce:animate-none");
    });

    it("only a non-skipped tutorial completion marks unseen on Dashboard", () => {
        expect(dashboard).toContain(
            "if (tutorialComplete && !tutorialSkipped) markBadgeUnseen();",
        );
    });

    it("dismissing the badge modal marks unseen on GameResults", () => {
        expect(results).toContain("onContinue={() => { setBadgeFlowDone(true); markBadgeUnseen(); }}");
    });

    it("Badges page clears the flag on mount", () => {
        expect(badges).toContain("useEffect(() => { clearBadgeUnseen(); }, []);");
    });
});
