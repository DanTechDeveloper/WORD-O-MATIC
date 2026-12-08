// @vitest-environment happy-dom
import { renderHook, act, waitFor } from "@testing-library/react";
import { DeepgramClient } from "@deepgram/sdk";
import { useDeepgramRecognition } from "@/hooks/Student/useDeepgramRecognition.js";

vi.mock("@inertiajs/react", () => ({ router: { on: vi.fn() } }));

// ponytail: hook wiring tests — the hook itself is unmountable in node for
// real (live mic/WebSocket/token), so every external boundary is mocked and
// only the hook's OWN logic is under test: lifecycle cleanup, ref guards,
// grace windows, re-arm. Verdict math stays in speechUtils.test.js.
// These tests assert REASONABLE behavior, not current behavior — a red test
// here means the source is illogical, fix the source, not the test.

const dg = vi.hoisted(() => ({ conns: [], connectArgs: [] }));

vi.mock("@deepgram/sdk", () => ({
    DeepgramClient: vi.fn(function () {
        return {
            listen: {
                v1: {
                    connect: vi.fn(async (args) => {
                        dg.connectArgs.push(args);
                        const conn = {
                            handlers: {},
                            on: vi.fn((ev, cb) => {
                                conn.handlers[ev] = cb;
                            }),
                            close: vi.fn(),
                            connect: vi.fn(),
                            waitForOpen: vi.fn(async () => {
                                await conn.handlers.open?.();
                            }),
                            socket: { send: vi.fn() },
                        };
                        dg.conns.push(conn);
                        return conn;
                    }),
                },
            },
        };
    }),
}));

function makeAudioCtx() {
    const script = { connect: vi.fn(), disconnect: vi.fn(), onaudioprocess: null };
    const source = { connect: vi.fn(), disconnect: vi.fn() };
    const sink = { connect: vi.fn(), gain: { value: 0 } };
    return {
        __script: script,
        state: "running",
        sampleRate: 16000,
        destination: {},
        resume: vi.fn(async () => {}),
        audioWorklet: {
            addModule: vi.fn(async () => {
                throw new Error("no worklet in test");
            }),
        },
        createMediaStreamSource: vi.fn(() => source),
        createScriptProcessor: vi.fn(() => script),
        createGain: vi.fn(() => sink),
        close: vi.fn(async () => {}),
    };
}

function stubBrowser() {
    const trackStop = vi.fn();
    const getUserMedia = vi.fn(async () => ({ getTracks: () => [{ stop: trackStop }] }));
    Object.defineProperty(window.navigator, "mediaDevices", {
        value: { getUserMedia },
        configurable: true,
        writable: true,
    });
    const ctx = makeAudioCtx();
    vi.stubGlobal(
        "AudioContext",
        vi.fn(function () {
            return ctx;
        }),
    );
    const fetchMock = vi.fn(async () => ({
        ok: true,
        json: async () => ({ token: "tok", baseUrl: "http://dg", expires_in: 3600 }),
    }));
    vi.stubGlobal("fetch", fetchMock);
    return { trackStop, getUserMedia, ctx, fetchMock };
}

const baseProps = () => ({
    isActive: true,
    preload: true,
    targetWord: "cat",
    keyterms: ["cat", "dog"],
    onWordRecognized: vi.fn(),
    onPermissionDenied: vi.fn(),
    onMispronounced: vi.fn(),
    onRecognitionError: vi.fn(),
    onRestartFailed: vi.fn(),
    onProgress: vi.fn(),
});

// Deepgram-shaped Results message (what conn.on("message") receives).
const dgMsg = (transcript, { isFinal = false, speechFinal = false, confidence = 0.9 } = {}) => ({
    type: "Results",
    is_final: isFinal,
    speech_final: speechFinal,
    channel: { alternatives: [{ transcript, confidence }] },
});

async function loadHook() {
    // Fresh module per test: the hook caches the Deepgram grant token at
    // module level, which must not leak between tests.
    vi.resetModules();
    dg.conns.length = 0;
    dg.connectArgs.length = 0;
    const hookMod = await import("@/hooks/Student/useDeepgramRecognition.js");
    const sdkMod = await import("@deepgram/sdk");
    vi.mocked(sdkMod.DeepgramClient).mockClear();
    return { useHook: hookMod.useDeepgramRecognition, Client: sdkMod.DeepgramClient };
}

async function renderOpen(stubs, props, useHook) {
    const r = renderHook(({ word }) => useHook({ ...props, targetWord: word }), {
        initialProps: { word: props.targetWord },
    });
    await waitFor(() => expect(stubs.getUserMedia).toHaveBeenCalled());
    await waitFor(() => expect(dg.conns.length).toBeGreaterThan(0));
    return r;
}

beforeEach(() => {
    dg.conns.length = 0;
    dg.connectArgs.length = 0;
});

afterEach(() => {
    vi.unstubAllGlobals();
});

describe("useDeepgramRecognition — lifecycle", () => {
    test("unmount closes conn + audio + tracks and pending settle never fires", async () => {
        const { useHook } = await loadHook();
        const stubs = stubBrowser();
        const props = baseProps();
        const { unmount } = await renderOpen(stubs, props, useHook);
        const conn = dg.conns[0];

        vi.useFakeTimers();
        // Arm a settle with a wrong interim, then unmount before it fires.
        act(() => {
            conn.handlers.message(dgMsg("fish", { confidence: 0.9 }));
        });
        unmount();
        act(() => {
            vi.advanceTimersByTime(10000);
        });
        expect(props.onMispronounced).not.toHaveBeenCalled();
        expect(conn.close).toHaveBeenCalled();
        expect(stubs.ctx.close).toHaveBeenCalled();
        expect(stubs.trackStop).toHaveBeenCalled();
        vi.useRealTimers();
    });

    test("unmount while token is in flight creates no client", async () => {
        const { useHook, Client } = await loadHook();
        stubBrowser();
        let resolveFetch;
        vi.mocked(fetch).mockImplementationOnce(
            () => new Promise((r) => (resolveFetch = r)),
        );
        const { unmount } = renderHook(() => useHook(baseProps()));
        unmount();
        await act(async () => {
            resolveFetch({
                ok: true,
                json: async () => ({ token: "tok", baseUrl: "http://dg", expires_in: 3600 }),
            });
        });
        expect(Client).not.toHaveBeenCalled();
    });

    test("round ends while token is in flight creates no client (#8)", async () => {
        const { useHook, Client } = await loadHook();
        stubBrowser();
        let resolveFetch;
        vi.mocked(fetch).mockImplementationOnce(
            () => new Promise((r) => (resolveFetch = r)),
        );
        const props = { ...baseProps(), isActive: false, preload: true };
        const { rerender } = renderHook((p) => useHook(p), {
            initialProps: props,
        });
        await waitFor(() => expect(fetch).toHaveBeenCalled());
        // Round ends before the grant returns; mounted but no longer desired.
        rerender({ ...props, isActive: false, preload: false });
        await act(async () => {
            resolveFetch({
                ok: true,
                json: async () => ({ token: "tok", baseUrl: "http://dg", expires_in: 3600 }),
            });
        });
        await act(async () => {});
        expect(Client).not.toHaveBeenCalled();
        expect(dg.conns.length).toBe(0);
    });

    test("a close triggers one reconnect", async () => {
        const { useHook } = await loadHook();
        const stubs = stubBrowser();
        const props = baseProps();
        await renderOpen(stubs, props, useHook);
        const conn = dg.conns[0];

        vi.useFakeTimers();
        await act(async () => {
            conn.handlers.close();
            vi.advanceTimersByTime(1100);
        });
        // Flush the reconnect chain (fetch → connect → open → mic).
        await act(async () => {});
        expect(dg.conns.length).toBe(2);
        expect(props.onRestartFailed).not.toHaveBeenCalled();
        vi.useRealTimers();
    });

    test("preload conn that dies during countdown recovers when round becomes ACTIVE (#7)", async () => {
        const { useHook } = await loadHook();
        const stubs = stubBrowser();
        const props = { ...baseProps(), isActive: false, preload: true };
        const { rerender } = renderHook((p) => useHook(p), {
            initialProps: props,
        });
        await waitFor(() => expect(stubs.getUserMedia).toHaveBeenCalled());
        await waitFor(() => expect(dg.conns.length).toBe(1));
        const conn = dg.conns[0];

        // Countdown drop: close bails while !isActive and must not schedule restart.
        vi.useFakeTimers();
        await act(async () => {
            conn.handlers.close();
            vi.advanceTimersByTime(5000);
        });
        await act(async () => {});
        expect(dg.conns.length).toBe(1);
        vi.useRealTimers();

        // Becoming ACTIVE must recover the missing socket instead of running mic-less.
        rerender({ ...props, isActive: true, preload: true });
        await waitFor(() => expect(dg.conns.length).toBe(2));
    });
});

describe("useDeepgramRecognition — stale guards", () => {
    test("fresh open re-arms grace: mic transient right after open can't instant-fail", async () => {
        const { useHook } = await loadHook();
        const stubs = stubBrowser();
        // Slow mic: mount grace (800ms) expires BEFORE the connection opens,
        // like a real token-RTT + permission delay.
        let resolveMic;
        stubs.getUserMedia.mockImplementationOnce(() => new Promise((r) => (resolveMic = r)));
        const props = baseProps();
        renderHook(({ word }) => useHook({ ...props, targetWord: word }), {
            initialProps: { word: props.targetWord },
        });
        vi.useFakeTimers();
        await act(async () => {
            vi.advanceTimersByTime(1000);
        });
        await act(async () => {
            resolveMic({ getTracks: () => [{ stop: stubs.trackStop }] });
        });
        const conn = dg.conns[0];

        // Mic-open transient hallucinated as a confident wrong word.
        act(() => {
            conn.handlers.message(dgMsg("fish", { isFinal: true, confidence: 0.9 }));
        });
        expect(props.onMispronounced).not.toHaveBeenCalled();
        // And no settle was armed behind it either.
        act(() => {
            vi.advanceTimersByTime(2000);
        });
        expect(props.onMispronounced).not.toHaveBeenCalled();

        // Past grace, a real wrong verdict still fires — grace is a window, not a gag.
        act(() => {
            vi.advanceTimersByTime(600);
        });
        act(() => {
            conn.handlers.message(dgMsg("fish", { isFinal: true, confidence: 0.9 }));
        });
        expect(props.onMispronounced).toHaveBeenCalledTimes(1);
        vi.useRealTimers();
    });

    test("settle armed for the previous target never fires after a switch", async () => {
        const { useHook } = await loadHook();
        const stubs = stubBrowser();
        const props = baseProps();
        const { rerender } = await renderOpen(stubs, props, useHook);
        const conn = dg.conns[0];

        vi.useFakeTimers();
        // Wrong interim for "cat" arms the 1200ms settle.
        act(() => {
            conn.handlers.message(dgMsg("fish", { confidence: 0.9 }));
        });
        act(() => {
            vi.advanceTimersByTime(500);
        });
        // Switch to "dog" mid-settle.
        rerender({ word: "dog" });
        // Stale tail for the old word inside 500ms is dropped, not verdict.
        act(() => {
            conn.handlers.message(dgMsg("cat", { isFinal: true, confidence: 0.95 }));
        });
        expect(props.onMispronounced).not.toHaveBeenCalled();
        expect(props.onWordRecognized).not.toHaveBeenCalled();
        // Old settle window passes with no verdict.
        act(() => {
            vi.advanceTimersByTime(2000);
        });
        expect(props.onMispronounced).not.toHaveBeenCalled();

        // New target still works after its own grace: wrong interim → settle fires.
        act(() => {
            vi.advanceTimersByTime(900);
        });
        act(() => {
            conn.handlers.message(dgMsg("fish", { confidence: 0.9 }));
        });
        act(() => {
            vi.advanceTimersByTime(1300);
        });
        expect(props.onMispronounced).toHaveBeenCalledTimes(1);
        vi.useRealTimers();
    });

    test("re-arm fires when targetWord is identical but targetIndex changes", async () => {
        const { useHook } = await loadHook();
        const stubs = stubBrowser();
        const props = { ...baseProps(), targetWord: "a", targetIndex: 0 };
        const { rerender } = renderHook(
            ({ word, idx }) => useHook({ ...props, targetWord: word, targetIndex: idx }),
            { initialProps: { word: "a", idx: 0 } },
        );
        await waitFor(() => expect(dg.conns.length).toBeGreaterThan(0));
        const conn = dg.conns[0];

        // Word 0 matched
        act(() => {
            conn.handlers.message(dgMsg("a", { isFinal: true, confidence: 0.9 }));
        });
        expect(props.onWordRecognized).toHaveBeenCalledTimes(1);

        // Advance to index 5 which ALSO has targetWord "a"
        rerender({ word: "a", idx: 5 });

        // Second "a" at index 5 recognizes because targetIndex changed re-armed the hook
        act(() => {
            conn.handlers.message(dgMsg("a", { isFinal: true, confidence: 0.9 }));
        });
        expect(props.onWordRecognized).toHaveBeenCalledTimes(2);
    });

    test("sentence mode reads straight through — nothing resets at a period", async () => {
        // The kid reads the whole paragraph in one go. There is no sentence
        // step, so the recognizer must keep one continuous transcript: the
        // sentence-mode reset (resetKey) that used to wipe it at every period
        // is gone, and a whole-paragraph final still aligns and advances.
        // The advance is grace-gated (800ms per-word, same as the word-mode
        // Wrong gate) so a mic transient can't advance a stale tail — so step
        // past the grace before the read, exactly as a real one would land.
        const { useHook } = await loadHook();
        stubBrowser();
        const props = {
            ...baseProps(),
            matchMode: "sentence",
            lookahead: "a robot holds a lemon",
            targetWord: "a",
        };
        renderHook(() => useHook(props));
        await waitFor(() => expect(dg.conns.length).toBeGreaterThan(0));
        const conn = dg.conns[0];

        vi.useFakeTimers();
        act(() => {
            vi.advanceTimersByTime(900);
        });
        act(() => {
            conn.handlers.message(dgMsg("a robot holds a lemon", { isFinal: true, confidence: 0.95 }));
        });
        expect(props.onWordRecognized).toHaveBeenCalledWith(5);
        vi.useRealTimers();
    });
});

describe("useDeepgramRecognition — restart policy, token retry, error teardown", () => {
    test("four quick deaths in a row give up instead of looping forever", async () => {
        const { useHook } = await loadHook();
        const stubs = stubBrowser();
        const props = baseProps();
        await renderOpen(stubs, props, useHook);

        vi.useFakeTimers();
        // Deaths 1-3 (each lived ~0ms): 3 retries with 1000/2000/3000ms backoff.
        const backoffs = [1000, 2000, 3000];
        for (let d = 0; d < 3; d++) {
            await act(async () => {
                dg.conns[d].handlers.close();
                vi.advanceTimersByTime(100);
            });
            await act(async () => {
                vi.advanceTimersByTime(backoffs[d]);
            });
            await act(async () => {});
            expect(dg.conns.length).toBe(d + 2);
        }
        expect(props.onRestartFailed).not.toHaveBeenCalled();
        // Death 4: streak exhausted → give up, no 5th conn ever.
        await act(async () => {
            dg.conns[3].handlers.close();
            vi.advanceTimersByTime(100);
        });
        await act(async () => {});
        expect(props.onRestartFailed).toHaveBeenCalledTimes(1);
        expect(dg.conns.length).toBe(4);
        await act(async () => {
            vi.advanceTimersByTime(30000);
        });
        await act(async () => {});
        expect(dg.conns.length).toBe(4);
        vi.useRealTimers();
    });

    test("an online recovery after give-up gets a fresh quick-death ladder", async () => {
        const { useHook } = await loadHook();
        const stubs = stubBrowser();
        const props = baseProps();
        await renderOpen(stubs, props, useHook);

        vi.useFakeTimers();
        const backoffs = [1000, 2000, 3000];
        for (let d = 0; d < 3; d++) {
            await act(async () => {
                dg.conns[d].handlers.close();
                vi.advanceTimersByTime(100);
            });
            await act(async () => {
                vi.advanceTimersByTime(backoffs[d]);
            });
            await act(async () => {});
        }
        await act(async () => {
            dg.conns[3].handlers.close();
            vi.advanceTimersByTime(100);
        });
        await act(async () => {});
        expect(props.onRestartFailed).toHaveBeenCalledTimes(1);
        expect(dg.conns.length).toBe(4);

        // Network comes back — hook should reconnect (fresh attempt).
        await act(async () => {
            window.dispatchEvent(new Event("online"));
        });
        await act(async () => {});
        expect(dg.conns.length).toBe(5);

        // That recovered conn dies quickly (<10s). It must NOT give up
        // immediately — it should get a fresh ladder (retry #1).
        await act(async () => {
            dg.conns[4].handlers.close();
            vi.advanceTimersByTime(100);
        });
        await act(async () => {});
        expect(props.onRestartFailed).toHaveBeenCalledTimes(1);
        await act(async () => {
            vi.advanceTimersByTime(1000);
        });
        await act(async () => {});
        expect(dg.conns.length).toBe(6);
        vi.useRealTimers();
    });

    test("a healthy long-lived conn resets the quick-death streak", async () => {
        const { useHook } = await loadHook();
        const stubs = stubBrowser();
        const props = baseProps();
        await renderOpen(stubs, props, useHook);

        vi.useFakeTimers();
        // Death after 11s healthy: streak resets, retries like a first blip.
        await act(async () => {
            vi.advanceTimersByTime(11000);
        });
        await act(async () => {
            dg.conns[0].handlers.close();
            vi.advanceTimersByTime(1000);
        });
        await act(async () => {});
        expect(dg.conns.length).toBe(2);
        // Another death after a short life: streak is 1 again, not 2.
        await act(async () => {
            dg.conns[1].handlers.close();
            vi.advanceTimersByTime(2000);
        });
        await act(async () => {});
        expect(dg.conns.length).toBe(3);
        expect(props.onRestartFailed).not.toHaveBeenCalled();
        vi.useRealTimers();
    });

    test("token failure retries with backoff, then reports token_failed", async () => {
        const { useHook } = await loadHook();
        const stubs = stubBrowser();
        stubs.fetchMock.mockRejectedValue(new Error("grant down"));
        const props = baseProps();

        vi.useFakeTimers();
        renderHook(() => useHook(props));
        await act(async () => {});
        expect(stubs.fetchMock).toHaveBeenCalledTimes(1);
        await act(async () => {
            vi.advanceTimersByTime(1000);
        });
        await act(async () => {});
        expect(stubs.fetchMock).toHaveBeenCalledTimes(2);
        await act(async () => {
            vi.advanceTimersByTime(2000);
        });
        await act(async () => {});
        expect(stubs.fetchMock).toHaveBeenCalledTimes(3);
        await act(async () => {
            vi.advanceTimersByTime(3000);
        });
        await act(async () => {});
        expect(stubs.fetchMock).toHaveBeenCalledTimes(4);
        expect(props.onRecognitionError).toHaveBeenCalledTimes(1);
        expect(props.onRecognitionError).toHaveBeenCalledWith("token_failed");
        expect(dg.conns.length).toBe(0);
        vi.useRealTimers();
    });

    test("a new round gets the full token ladder, not the previous round's remainder", async () => {
        // Round 1 spends 2 rungs and ENDS before a token ever succeeds, so the
        // reset-on-success path never runs. Without a per-round reset the new
        // round inherits tokenRetries=2 and starves: its 2nd failure trips
        // token_failed immediately. Regression lock for the preload reset.
        const { useHook } = await loadHook();
        const stubs = stubBrowser();
        stubs.fetchMock.mockRejectedValue(new Error("grant down"));
        const props = baseProps();

        vi.useFakeTimers();
        const { rerender } = renderHook(({ preload }) => useHook({ ...props, preload }), {
            initialProps: { preload: true },
        });
        await act(async () => {});
        await act(async () => {
            vi.advanceTimersByTime(1000);
        });
        await act(async () => {});
        expect(stubs.fetchMock).toHaveBeenCalledTimes(2);
        expect(props.onRecognitionError).not.toHaveBeenCalled();

        // Round ends (preload off → stopAll cancels the pending rung), then a
        // fresh round starts — the full-reset block runs.
        rerender({ preload: false });
        rerender({ preload: true });
        await act(async () => {});
        await act(async () => {
            vi.advanceTimersByTime(1000);
        });
        await act(async () => {});
        // Two more failures and still no token_failed: the ladder was refilled.
        expect(stubs.fetchMock).toHaveBeenCalledTimes(4);
        expect(props.onRecognitionError).not.toHaveBeenCalled();
        vi.useRealTimers();
    });

    test("token failure recovers when the retry succeeds", async () => {
        const { useHook } = await loadHook();
        const stubs = stubBrowser();
        stubs.fetchMock.mockRejectedValueOnce(new Error("grant down"));
        const props = baseProps();

        vi.useFakeTimers();
        renderHook(() => useHook(props));
        await act(async () => {});
        expect(stubs.fetchMock).toHaveBeenCalledTimes(1);
        await act(async () => {
            vi.advanceTimersByTime(1000);
        });
        await act(async () => {});
        expect(stubs.fetchMock).toHaveBeenCalledTimes(2);
        expect(dg.conns.length).toBe(1);
        expect(props.onRecognitionError).not.toHaveBeenCalled();
        vi.useRealTimers();
    });

    test("conn error tears the conn down and reconnects", async () => {
        const { useHook } = await loadHook();
        const stubs = stubBrowser();
        const props = baseProps();
        await renderOpen(stubs, props, useHook);
        const conn = dg.conns[0];

        act(() => {
            conn.handlers.error(new Error("boom"));
        });
        expect(props.onRecognitionError).toHaveBeenCalledWith("boom");
        expect(conn.close).toHaveBeenCalled();
        // The real SDK emits close after close(): simulate the event, then
        // the close handler owns restart policy.
        vi.useFakeTimers();
        await act(async () => {
            conn.handlers.close();
            vi.advanceTimersByTime(1100);
        });
        await act(async () => {});
        expect(dg.conns.length).toBe(2);
        expect(props.onRestartFailed).not.toHaveBeenCalled();
        vi.useRealTimers();
    });
});

describe("useDeepgramRecognition — RNNoise denoise path", () => {
    test("default: 48k context for RNNoise, Deepgram still gets 16k", async () => {
        const { useHook, Client } = await loadHook();
        const stubs = stubBrowser();
        await renderOpen(stubs, baseProps(), useHook);
        expect(window.AudioContext).toHaveBeenCalledWith({
            sampleRate: 48000,
        });
        const client = vi.mocked(Client).mock.results[0].value;
        expect(client.listen.v1.connect).toHaveBeenCalledWith(
            expect.objectContaining({ sample_rate: 16000 }),
        );
    });

    test("denoise:false keeps the legacy 16k context", async () => {
        const { useHook } = await loadHook();
        const stubs = stubBrowser();
        await renderOpen(stubs, { ...baseProps(), denoise: false }, useHook);
        expect(window.AudioContext).toHaveBeenCalledWith({
            sampleRate: 16000,
        });
    });
});

describe("useDeepgramRecognition — keyterm transport", () => {
    // ponytail: a top-level `keyterm: [...]` is JSON-stringified by the SDK into
    // ONE param (wrong format). Only queryParams is serialized with
    // arrayFormat:"repeat", so moving the batch back there kills the feature
    // silently — this locks the transport, not Deepgram's response to it.
    test("keyterm batch rides queryParams, never the top-level arg", async () => {
        const { useHook } = await loadHook();
        const stubs = stubBrowser();
        await renderOpen(stubs, baseProps(), useHook);

        expect(dg.connectArgs[0].queryParams.keyterm).toEqual(["cat", "dog"]);
        expect(dg.connectArgs[0].keyterm).toBeUndefined();
    });
});
