import { useState } from "react";
import { Head, Link, useForm } from "@inertiajs/react";
import ArcadeBackground from "@/Components/Shared/ArcadeBackground";

const focusRing =
    "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-secondary-container focus-visible:ring-offset-2 focus-visible:ring-offset-background";

export default function Homepage() {
    const [showPin, setShowPin] = useState(false);
    const { data, setData, post, processing, errors, reset } = useForm({
        name: "",
        pin: "",
    });

    const handleSubmit = (e) => {
        e.preventDefault();
        post("/", {
            onFinish: () => reset("pin"),
        });
    };

    return (
        <div className="min-h-screen bg-background text-on-background overflow-hidden">
            <Head title="Word-O-Matic - Learn Through Play" />

            {/* HERO = FULL-SCREEN LOGIN — distill: solid indigo void, subtle scanlines only, no dotgrid/orb/shape drift per DESIGN.md §6 */}
            <section className="relative isolate min-h-screen flex items-center justify-center pt-14 pb-20 px-4">
                <ArcadeBackground />

                {/* Content — centered login */}
                <div className="relative z-10 w-full max-w-lg mx-auto text-center">
                    {/* Title */}
                    <h1
                        className="font-black uppercase italic tracking-tighter leading-[0.9]"
                        style={{
                            fontSize: "clamp(2.5rem, 8vw, 3rem)",
                            color: "#d1bcff",
                            textShadow: "0 0 20px rgba(209,188,255,0.3)",
                        }}
                    >
                        WORD-O-MATIC
                    </h1>
                    <p className="text-on-surface-variant text-lg md:text-xl font-bold mb-8">
                        Learn Through Play
                    </p>

                    {/* Login card — centered */}
                    <div className="w-full">
                            <div className="relative bg-surface-container-high border-4 border-primary-container tactile-card rounded-2xl p-4 sm:p-6 md:p-10">
                                <header className="text-center mb-6">
                                    <h2 className="text-2xl md:text-3xl font-black uppercase italic tracking-tighter text-on-surface">
                                        Student{" "}
                                        <span className="text-accent">Login</span>
                                    </h2>
                                    <p className="text-on-surface-variant text-sm font-bold mt-2">
                                        Enter your name and PIN
                                    </p>
                                </header>

                                <form onSubmit={handleSubmit} className="space-y-5">
                                    <div className="space-y-4">
                                        <div className="space-y-2">
                                            <label
                                                htmlFor="name"
                                                className="text-base font-black text-on-surface-variant ml-2"
                                            >
                                                Your name
                                            </label>
                                            <input
                                                id="name"
                                                name="name"
                                                type="text"
                                                autoComplete="username"
                                                aria-invalid={errors.name ? "true" : undefined}
                                                aria-describedby={errors.name ? "name-error" : undefined}
                                                className="w-full p-5 bg-surface-container-lowest border-4 border-outline rounded-2xl text-on-surface text-lg font-bold focus:border-accent outline-none transition-all placeholder:text-on-surface-variant/40"
                                                placeholder="Your name"
                                                value={data.name}
                                                onChange={(e) => setData("name", e.target.value)}
                                            />
                                            {errors.name && (
                                                <p id="name-error" aria-live="polite" className="text-error text-sm font-bold ml-2">
                                                    {errors.name}
                                                </p>
                                            )}
                                        </div>
                                        <div className="space-y-2">
                                            <label
                                                htmlFor="pin"
                                                className="text-base font-black text-on-surface-variant ml-2"
                                            >
                                                Your PIN
                                            </label>
                                            <div className="relative">
                                                <input
                                                    id="pin"
                                                    name="pin"
                                                    type={showPin ? "text" : "password"}
                                                    inputMode="numeric"
                                                    pattern="[0-9]*"
                                                    maxLength={4}
                                                    autoComplete="off"
                                                    aria-invalid={errors.pin ? "true" : undefined}
                                                    aria-describedby={errors.pin ? "pin-error" : undefined}
                                                    className="w-full p-5 pr-14 bg-surface-container-lowest border-4 border-outline rounded-2xl text-on-surface text-lg font-bold focus:border-accent outline-none transition-all placeholder:text-on-surface-variant/40 tracking-[0.3em]"
                                                    placeholder="••••"
                                                    value={data.pin}
                                                    onChange={(e) => setData("pin", e.target.value.replace(/\D/g, "").slice(0, 4))}
                                                />
                                                <button
                                                    type="button"
                                                    onClick={() => setShowPin((v) => !v)}
                                                    className={`absolute right-4 top-1/2 -translate-y-1/2 text-on-surface-variant hover:text-accent transition-colors rounded p-1 ${focusRing}`}
                                                    aria-pressed={showPin}
                                                    aria-label={showPin ? "Hide PIN" : "Show PIN"}
                                                >
                                                    <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                                                        {showPin ? "visibility_off" : "visibility"}
                                                    </span>
                                                </button>
                                            </div>
                                            {errors.pin && (
                                                <p id="pin-error" aria-live="polite" className="text-error text-sm font-bold ml-2">
                                                    {errors.pin}
                                                </p>
                                            )}
                                        </div>
                                    </div>

                                    <button
                                        type="submit"
                                        disabled={processing}
                                        data-sfx="major"
                                        className={`w-full py-5 md:py-6 mt-2 rounded-2xl border-b-[6px] md:border-b-[8px] border-accent-deep font-black uppercase italic text-xl md:text-2xl tracking-tighter transition-all active:translate-y-1 active:border-b-[2px] flex items-center justify-center gap-3 bg-accent text-[#0c0c1f] hover:bg-accent-hover disabled:opacity-70 tactile-button ${focusRing}`}
                                    >
                                        <span className="material-symbols-outlined text-3xl" aria-hidden="true">
                                            play_arrow
                                        </span>
                                        <span>{processing ? "Starting..." : "PLAY"}</span>
                                    </button>
                                    <p className="text-center text-on-surface-variant text-sm font-bold">
                                        Ask your teacher for help!
                                    </p>
                                </form>
                            </div>
                        </div>
                </div>
            </section>

            {/* FOOTER — minimal, opaque per DESIGN.md §6 no liquid glass */}
            <footer className="fixed bottom-0 left-0 w-full z-40 border-t-2 border-outline/30 bg-background py-3 px-4">
                <div className="max-w-6xl mx-auto flex items-center justify-between gap-4">
                    <span className="text-sm font-black text-primary/40 font-headline-xl uppercase italic tracking-tighter">
                        WORD-O-MATIC
                    </span>
                    <Link
                        href="/teacher/login"
                        className={`text-xs font-black uppercase tracking-widest text-on-surface-variant hover:text-accent transition-colors rounded ${focusRing}`}
                    >
                        Teacher Login
                    </Link>
                </div>
            </footer>
        </div>
    );
}
