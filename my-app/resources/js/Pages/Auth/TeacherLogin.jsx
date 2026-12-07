import { useState } from "react";
import { Head, useForm, Link } from "@inertiajs/react";

const focusRing =
    "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-secondary-container focus-visible:ring-offset-2 focus-visible:ring-offset-background";

export default function TeacherLogin() {
    const [showPassword, setShowPassword] = useState(false);

    const { data, setData, post, processing, errors, reset } = useForm({
        email: "",
        password: "",
    });

    const handleSubmit = (e) => {
        e.preventDefault();
        post("/teacher/login", {
            onFinish: () => reset("password"),
        });
    };

    return (
        <div className="min-h-screen flex items-center justify-center bg-background text-on-background p-4 relative">
            <Head title="Teacher Login - Word-O-Matic">
                <meta head-key="robots" name="robots" content="noindex, nofollow, noarchive" />
            </Head>

            <main className="relative w-full max-w-lg z-10">
                <section className="bg-surface-container-high border-4 border-outline rounded-2xl p-4 sm:p-6 md:p-10 tactile-card">
                    <header className="text-center mb-8">
                        <h1 className="text-3xl font-black uppercase italic tracking-tighter text-on-surface">
                            Teacher <span className="text-accent">Login</span>
                        </h1>
                        <p className="text-on-surface-variant text-xs font-black uppercase tracking-widest mt-2">
                            Staff access portal
                        </p>
                    </header>

                    <form onSubmit={handleSubmit} className="space-y-6">
                        <div className="space-y-2">
                            <label
                                htmlFor="email"
                                className="text-sm font-black uppercase tracking-widest text-on-surface-variant ml-2"
                            >
                                Email:
                            </label>
                            <input
                                id="email"
                                name="email"
                                type="email"
                                autoFocus
                                autoComplete="email"
                                aria-invalid={
                                    errors.email ? "true" : undefined
                                }
                                aria-describedby={
                                    errors.email
                                        ? "email-error"
                                        : undefined
                                }
                                className="w-full p-5 bg-surface-container-lowest border-4 border-outline rounded-2xl tactile-input text-on-surface font-bold focus:border-accent outline-none transition-colors placeholder:text-on-surface-variant/70"
                                placeholder="teacher@example.com"
                                value={data.email}
                                onChange={(e) =>
                                    setData("email", e.target.value)
                                }
                            />
                            {errors.email && (
                                <p
                                    id="email-error"
                                    aria-live="polite"
                                    className="text-error text-xs font-black uppercase ml-2"
                                >
                                    {errors.email}
                                </p>
                            )}
                        </div>

                        <div className="space-y-2">
                            <label
                                htmlFor="password"
                                className="text-sm font-black uppercase tracking-widest text-on-surface-variant ml-2"
                            >
                                Password:
                            </label>
                            <div className="relative">
                                <input
                                    id="password"
                                    name="password"
                                    type={showPassword ? "text" : "password"}
                                    autoComplete="current-password"
                                    aria-invalid={
                                        errors.password ? "true" : undefined
                                    }
                                    aria-describedby={
                                        errors.password
                                            ? "password-error"
                                            : undefined
                                    }
                                    className="w-full p-5 pr-14 bg-surface-container-lowest border-4 border-outline rounded-2xl tactile-input text-on-surface font-bold focus:border-accent outline-none transition-colors placeholder:text-on-surface-variant/70"
                                    placeholder="••••••••"
                                    value={data.password}
                                    onChange={(e) =>
                                        setData("password", e.target.value)
                                    }
                                />
                                <button
                                    type="button"
                                    onClick={() => setShowPassword((v) => !v)}
                                    className={`absolute right-4 top-1/2 -translate-y-1/2 text-on-surface-variant hover:text-accent transition-colors rounded p-1 ${focusRing}`}
                                    aria-pressed={showPassword}
                                    aria-label={showPassword ? "Hide password" : "Show password"}
                                >
                                    <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                                        {showPassword ? "visibility_off" : "visibility"}
                                    </span>
                                </button>
                            </div>
                            {errors.password && (
                                <p
                                    id="password-error"
                                    aria-live="polite"
                                    className="text-error text-xs font-black uppercase ml-2"
                                >
                                    {errors.password}
                                </p>
                            )}
                        </div>

                        <button
                            type="submit"
                            disabled={processing}
                            className={`w-full py-6 mt-4 rounded-2xl border-b-[6px] md:border-b-[8px] border-accent-deep font-black uppercase italic text-2xl tracking-tighter transition-all active:translate-y-1 active:border-b-[2px] flex items-center justify-center gap-3 bg-accent text-surface-container-lowest hover:bg-accent-hover disabled:opacity-70 ${focusRing}`}
                        >
                            <span>{processing ? "Logging in…" : "LOGIN"}</span>
                            <span className="material-symbols-outlined text-3xl">
                                login
                            </span>
                        </button>
                    </form>

                    <footer className="mt-8 text-center space-y-3">
                        <p className="text-on-surface-variant text-sm font-bold">
                            No account?{" "}
                            <Link href="/teacher/register" className={`text-accent underline underline-offset-4 ${focusRing} rounded`}>
                                Register
                            </Link>
                        </p>
                        <p className="text-on-surface-variant text-sm font-bold">
                            <Link href="/teacher/forgot-password" className={`text-accent underline underline-offset-4 ${focusRing} rounded`}>
                                Forgot password?
                            </Link>
                        </p>
                        <p className="text-on-surface-variant text-sm font-bold">
                            Trouble logging in? Contact your administrator.
                        </p>
                        <Link
                            href="/"
                            className={`text-xs font-black uppercase tracking-widest text-on-surface-variant hover:text-accent transition-colors rounded ${focusRing}`}
                        >
                            ← Back to home
                        </Link>
                    </footer>
                </section>
            </main>
        </div>
    );
}
