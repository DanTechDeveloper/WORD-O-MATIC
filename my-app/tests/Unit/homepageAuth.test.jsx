// @vitest-environment happy-dom
import { render, screen, cleanup, fireEvent } from "@testing-library/react";
import { afterEach, describe, expect, test, vi } from "vitest";

const postMock = vi.fn();
const setDataMock = vi.fn();

vi.mock("@inertiajs/react", () => ({
    Head: ({ children }) => <>{children}</>,
    Link: ({ href, children, ...props }) => <a href={href} {...props}>{children}</a>,
    useForm: () => ({
        data: { name: "", pin: "" },
        setData: setDataMock,
        post: postMock,
        processing: false,
        errors: {},
        reset: vi.fn(),
    }),
}));

vi.mock("@/Components/Shared/ArcadeBackground", () => ({
    default: () => <div data-testid="arcade-bg" />,
}));

const Homepage = (await import("@/Pages/Auth/Homepage.jsx")).default;

afterEach(() => {
    cleanup();
    postMock.mockClear();
    setDataMock.mockClear();
});

describe("Homepage auth", () => {
    test("PIN is masked by default and toggles visibility", () => {
        render(<Homepage />);
        const pin = screen.getByLabelText("Your PIN");
        expect(pin.getAttribute("type")).toBe("password");
        expect(pin.getAttribute("inputmode")).toBe("numeric");
        expect(pin.getAttribute("maxlength")).toBe("4");
        expect(pin.getAttribute("pattern")).toBe("[0-9]*");

        const toggle = screen.getByRole("button", { name: "Show PIN" });
        fireEvent.click(toggle);
        expect(screen.getByLabelText("Your PIN").getAttribute("type")).toBe("text");
        expect(screen.getByRole("button", { name: "Hide PIN" }).getAttribute("aria-pressed")).toBe("true");

        fireEvent.click(screen.getByRole("button", { name: "Hide PIN" }));
        expect(screen.getByLabelText("Your PIN").getAttribute("type")).toBe("password");
    });

    test("PIN accepts digits only and caps at 4 chars", () => {
        render(<Homepage />);
        const pin = screen.getByLabelText("Your PIN");

        fireEvent.change(pin, { target: { value: "12ab" } });
        expect(setDataMock).toHaveBeenCalledWith("pin", "12");

        setDataMock.mockClear();
        fireEvent.change(pin, { target: { value: "123456" } });
        expect(setDataMock).toHaveBeenCalledWith("pin", "1234");
    });

    test("has Teacher Login link to /teacher/login", () => {
        render(<Homepage />);
        const link = screen.getByRole("link", { name: /teacher login/i });
        expect(link.getAttribute("href")).toBe("/teacher/login");
    });

    test("submit posts to /", () => {
        render(<Homepage />);
        fireEvent.submit(screen.getByRole("button", { name: /play/i }).closest("form"));
        expect(postMock).toHaveBeenCalledWith("/", expect.any(Object));
    });
});
