import { useState } from "react";
import { Head, useForm, Link } from "@inertiajs/react";

const focusRing = "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-secondary-container focus-visible:ring-offset-2 focus-visible:ring-offset-background";

export default function ResetPassword({ token, email, valid }) {
    const [showPassword, setShowPassword] = useState(false);
    const { data, setData, post, processing, errors, reset } = useForm({
        token: token || "",
        email: email || "",
        password: "",
        password_confirmation: "",
    });
    const submit = (e) => { e.preventDefault(); post("/teacher/reset-password", { onFinish: () => reset("password", "password_confirmation") }); };

    return (
        <div className="min-h-screen flex items-center justify-center bg-background text-on-background p-4 relative">
            <Head title="Reset Password - Word-O-Matic"><meta head-key="robots" name="robots" content="noindex, nofollow, noarchive" /></Head>
            <main className="relative w-full max-w-lg z-10">
                <section className="bg-surface-container-high border-4 border-outline rounded-2xl p-4 sm:p-6 md:p-10 tactile-card">
                    <header className="text-center mb-8">
                        <h1 className="text-3xl font-black uppercase italic tracking-tighter text-on-surface">Reset <span className="text-accent">Password</span></h1>
                    </header>
                    {!valid ? (
                        <div className="space-y-5 text-center">
                            <p role="alert" className="text-error font-bold text-sm uppercase">This password reset link is invalid or has expired.</p>
                            <Link href="/teacher/forgot-password" className={`block w-full bg-primary hover:bg-primary-hover text-on-primary font-black py-4 rounded-lg text-xl uppercase tracking-tighter tactile-btn tactile-btn-primary ${focusRing}`}>
                                Request New Link
                            </Link>
                        </div>
                    ) : (
                        <form onSubmit={submit} className="space-y-5">
                            <div className="space-y-2">
                                <label htmlFor="email" className="text-sm font-black uppercase tracking-widest text-on-surface-variant ml-2">Email:</label>
                                <input id="email" type="email" value={data.email} readOnly
                                    className={`w-full bg-surface-container-highest border-2 border-outline-variant p-4 rounded-lg font-bold text-on-surface-variant cursor-not-allowed ${focusRing}`} />
                                {errors.email && <p role="alert" className="text-error font-bold text-xs ml-2 uppercase">{errors.email}</p>}
                            </div>
                            <div className="space-y-2">
                                <label htmlFor="password" className="text-sm font-black uppercase tracking-widest text-on-surface-variant ml-2">New Password:</label>
                                <div className="relative">
                                    <input id="password" type={showPassword ? "text" : "password"} value={data.password} onChange={(e) => setData("password", e.target.value)}
                                        minLength={8}
                                        className={`w-full bg-surface-container-highest border-2 border-outline-variant p-4 pr-12 rounded-lg font-bold tracking-widest text-on-surface ${focusRing}`} />
                                    <button type="button" onClick={() => setShowPassword((v) => !v)} aria-label={showPassword ? "Hide password" : "Show password"}
                                        className={`absolute right-3 top-1/2 -translate-y-1/2 text-on-surface-variant hover:text-on-surface ${focusRing} rounded`}>
                                        <span className="material-symbols-outlined">{showPassword ? "visibility_off" : "visibility"}</span>
                                    </button>
                                </div>
                                <p className="text-on-surface-variant text-[10px] font-bold ml-2 uppercase tracking-widest">At least 8 characters</p>
                                {errors.password && <p role="alert" className="text-error font-bold text-xs ml-2 uppercase">{errors.password}</p>}
                            </div>
                            <div className="space-y-2">
                                <label htmlFor="password_confirmation" className="text-sm font-black uppercase tracking-widest text-on-surface-variant ml-2">Confirm Password:</label>
                                <input id="password_confirmation" type={showPassword ? "text" : "password"} value={data.password_confirmation} onChange={(e) => setData("password_confirmation", e.target.value)}
                                    className={`w-full bg-surface-container-highest border-2 border-outline-variant p-4 rounded-lg font-bold tracking-widest text-on-surface ${focusRing}`} />
                            </div>
                            <button type="submit" disabled={processing} className={`w-full bg-primary hover:bg-primary-hover text-on-primary font-black py-4 rounded-lg text-xl uppercase tracking-tighter tactile-btn tactile-btn-primary disabled:opacity-50 ${focusRing}`}>
                                {processing ? "Resetting..." : "Reset Password"}
                            </button>
                        </form>
                    )}
                    <p className="mt-6 text-center text-xs font-bold text-on-surface-variant">
                        <Link href="/teacher/login" className={`text-accent underline underline-offset-4 ${focusRing} rounded`}>Back to login</Link>
                    </p>
                </section>
            </main>
        </div>
    );
}
