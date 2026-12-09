import fs from "fs";
const read = (p) => fs.readFileSync(p, "utf8");

const dashboard = read("resources/js/Pages/Student/Dashboard.jsx");
const badges = read("resources/js/Pages/Student/Badges.jsx");
const tutorial = read("resources/js/Pages/Student/TutorialPage.jsx");
const levelCard = read("resources/js/Components/Student/LevelCard.jsx");

describe("tutorial claim blocks are hidden after deadline (source-lock)", () => {
    test("Dashboard imports and reads deadline status", () => {
        expect(dashboard).toContain('import useDeadlineStatus from "@/hooks/Student/useDeadlineStatus"');
        expect(dashboard).toContain("const deadlineClosed = useDeadlineStatus();");
    });

    test("Dashboard hides Skip Tutorial block after deadline", () => {
        expect(dashboard).toContain("{isOnboarding && !deadlineClosed && (");
    });

    test("Dashboard hides Replay Tutorial block after deadline", () => {
        expect(dashboard).toContain("{tutorialSkipped && !tutorialComplete && !deadlineClosed && (");
    });

    test("Badges imports and reads deadline status", () => {
        expect(badges).toContain('import useDeadlineStatus from "@/hooks/Student/useDeadlineStatus"');
        expect(badges).toContain("const deadlineClosed = useDeadlineStatus();");
    });

    test("Badges hides skipped-tutorial notice after deadline", () => {
        expect(badges).toContain("{tutorialSkipped && !deadlineClosed && (");
    });

    test("TutorialPage imports and reads deadline status", () => {
        expect(tutorial).toContain('import useDeadlineStatus from "@/hooks/Student/useDeadlineStatus"');
        expect(tutorial).toContain("const deadlineClosed = useDeadlineStatus();");
    });

    test("TutorialPage hides skipped-tutorial notice after deadline", () => {
        expect(tutorial).toContain("{tutorialSkipped && !tutorialComplete && !deadlineClosed && (");
    });

    test("LevelCard hides the PRACTICE pill on the tutorial card", () => {
        expect(levelCard).toContain("{deadlineClosed && !module.is_tutorial && (");
    });
});
