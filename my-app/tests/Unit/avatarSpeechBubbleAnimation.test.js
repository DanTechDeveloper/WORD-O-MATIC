import fs from "fs";

const src = fs.readFileSync(
    "resources/js/Components/Student/AvatarSpeechBubble.jsx",
    "utf8",
);

// The bubble used to look like a statue in some browsers: the avatar bounce and
// the tap prompt were both disabled under prefers-reduced-motion, and the
// button's fill-mode fade-in pinned its transform so hover/active scale never
// applied. These are source locks — happy-dom has no layout engine.
describe("bubble motion is visible in every browser", () => {
    test("no motion-reduce guard switches the bounce or prompt off", () => {
        expect(src).not.toContain("motion-reduce:animate-none");
        expect(src).not.toContain("motion-reduce:transition-none");
    });

    test("the button fades in without pinning its transform", () => {
        expect(src).toContain("animate-fade-in-soft");
        expect(src).toContain("hover:scale-[1.02]");
        expect(src).toContain("active:scale-[0.98]");
    });
});

describe("opacity-only fade exists for the bubble", () => {
    const config = fs.readFileSync("tailwind.config.js", "utf8");

    test("fade-in-soft is defined as an animation keyframe pair", () => {
        expect(config).toContain('"fade-in-soft": {');
        expect(config).toContain('"fade-in-soft": "fade-in-soft 0.4s ease-out both"');
    });
});
