// @vitest-environment happy-dom
import { afterEach, beforeEach, describe, expect, test, vi } from "vitest";
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";

const probeMock = vi.fn();
const markUnreachableMock = vi.fn();
let reachable = false;
let currentReason = "interface";

vi.mock("@/utils/connection", () => ({
    isReachable: () => reachable,
    reason: () => currentReason,
    markUnreachable: (...args) => markUnreachableMock(...args),
    probe: (...args) => probeMock(...args),
}));

import OfflineGuard from "@/Components/Shared/OfflineGuard";

beforeEach(() => {
    reachable = false;
    currentReason = "interface";
    probeMock.mockReset();
    markUnreachableMock.mockReset();
});

afterEach(() => {
    cleanup();
    vi.useRealTimers();
});

describe("OfflineGuard retry recovery", () => {
    test("shows Connected! when Retry probe succeeds", async () => {
        probeMock.mockResolvedValue(true);
        render(<OfflineGuard />);

        fireEvent.click(screen.getByRole("button", { name: /retry/i }));

        await waitFor(() => {
            expect(screen.getByText("Connected!")).toBeTruthy();
        });
        expect(screen.getByText("Connection restored! You are back online.")).toBeTruthy();
    });
});
