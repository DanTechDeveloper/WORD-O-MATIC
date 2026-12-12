import fs from "fs";

const src = fs.readFileSync(
    "resources/js/Pages/Student/AvatarSelection.jsx",
    "utf8",
);

// The spinner used to freeze in browsers/OSes with "reduce motion" enabled:
// motion-reduce:animate-none disabled the rotation. Source lock only —
// happy-dom has no layout engine and does not run CSS animations.
describe("avatar selection spinner spins in every browser", () => {
    test("the spin is not disabled under prefers-reduced-motion", () => {
        expect(src).not.toContain("motion-reduce:animate-none");
    });

    test("the pending overlay still renders the spinning sync icon", () => {
        expect(src).toContain("animate-spin");
        expect(src).toMatch(/material-symbols-outlined[^"]*animate-spin/);
    });
});
