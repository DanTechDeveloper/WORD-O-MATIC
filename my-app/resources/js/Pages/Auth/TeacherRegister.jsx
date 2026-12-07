import { useState } from "react";
import { Head, useForm, Link } from "@inertiajs/react";
import Toast from "@/Components/Shared/Toast";

const focusRing =
    "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-secondary-container focus-visible:ring-offset-2 focus-visible:ring-offset-background";

export default function TeacherRegister() {
    const [showPassword, setShowPassword] = useState(false);
    const { data, setData, post, processing, errors, reset } = useForm({
        name: "",
        email: "",
        password: "",
        password_confirmation: "",
    });

    const handleSubmit = (e) => {
        e.preventDefault();
        post("/teacher/register", { onFinish: () => reset("password", "password_confirmation") });
    };

    return (
        <div className="min-h-screen flex items-center justify-center bg-background text-on-background p-4 relative">
            <Head title="Teacher Register - Word-O-Matic">
                <meta head-key="robots" name="robots" content="noindex, nofollow, noarchive" />
            </Head>
            <main className="relative w-full max-w-lg z-10">
                <section className="bg-surface-container-high border-4 border-outline rounded-2xl p-4 sm:p-6 md:p-10 tactile-card">
                    <header className="text-center mb-8">
                        <h1 className="text-3xl font-black uppercase italic tracking-tighter text-on-surface">
                            Teacher <span className="text-accent">Register</span>
                        </h1>
                        <p className="text-on-surface-variant text-xs font-black uppercase tracking-widest mt-2">
                            Create teacher account
                        </p>
                    </header>

                    <form onSubmit={handleSubmit} className="space-y-5">
                        {[
                            { id: "name", label: "Full Name:", type: "text", autoComplete: "name" },
                            { id: "email", label: "Email:", type: "email", autoComplete: "email" },
                        ].map((f) => (
                            <div key={f.id} className="space-y-2">
                                <label htmlFor={f.id} className="text-sm font-black uppercase tracking-widest text-on-surface-variant ml-2">{f.label}</label>
                                <input
                                    id={f.id}
                                    name={f.id}
                                    type={f.type}
                                    autoComplete={f.autoComplete}
                                    aria-invalid={errors[f.id] ? "true" : undefined}
                                    aria-describedby={errors[f.id] ? `${f.id}-error` : undefined}
                                    value={data[f.id]}
                                    onChange={(e) => setData(f.id, e.target.value)}
                                    className={`w-full bg-surface-container-highest border-2 border-outline-variant p-4 rounded-lg font-bold tracking-wide text-on-surface placeholder-on-surface-variant/60 focus:border-secondary transition-all ${focusRing}`}
                                />
                                {errors[f.id] && <p id={`${f.id}-error`} role="alert" className="text-error font-bold text-xs ml-2 uppercase">{errors[f.id]}</p>}
                            </div>
                        ))}

                        <div className="space-y-2">
                            <label htmlFor="password" className="text-sm font-black uppercase tracking-widest text-on-surface-variant ml-2">Password:</label>
                            <div className="relative">
                                <input
                                    id="password"
                                    name="password"
                                    type={showPassword ? "text" : "password"}
                                    autoComplete="new-password"
                                    minLength={8}
                                    aria-invalid={errors.password ? "true" : undefined}
                                    aria-describedby={errors.password ? "password-error password-hint" : "password-hint"}
                                    value={data.password}
                                    onChange={(e) => setData("password", e.target.value)}
                                    className={`w-full bg-surface-container-highest border-2 border-outline-variant p-4 pr-12 rounded-lg font-bold tracking-widest text-on-surface placeholder-on-surface-variant/60 focus:border-secondary transition-all ${focusRing}`}
                                />
                                <button
                                    type="button"
                                    onClick={() => setShowPassword((v) => !v)}
                                    aria-label={showPassword ? "Hide password" : "Show password"}
                                    className={`absolute right-3 top-1/2 -translate-y-1/2 text-on-surface-variant hover:text-on-surface ${focusRing} rounded`}
                                >
                                    <span className="material-symbols-outlined">{showPassword ? "visibility_off" : "visibility"}</span>
                                </button>
                            </div>
                            <p id="password-hint" className="text-on-surface-variant text-[10px] font-bold ml-2 uppercase tracking-widest">At least 8 characters</p>
                            {errors.password && <p id="password-error" role="alert" className="text-error font-bold text-xs ml-2 uppercase">{errors.password}</p>}
                        </div>

                        <div className="space-y-2">
                            <label htmlFor="password_confirmation" className="text-sm font-black uppercase tracking-widest text-on-surface-variant ml-2">Confirm Password:</label>
                            <input
                                id="password_confirmation"
                                name="password_confirmation"
                                type={showPassword ? "text" : "password"}
                                autoComplete="new-password"
                                value={data.password_confirmation}
                                onChange={(e) => setData("password_confirmation", e.target.value)}
                                className={`w-full bg-surface-container-highest border-2 border-outline-variant p-4 rounded-lg font-bold tracking-widest text-on-surface placeholder-on-surface-variant/60 focus:border-secondary transition-all ${focusRing}`}
                            />
                        </div>

                        <button
                            type="submit"
                            disabled={processing}
                            className={`w-full bg-primary hover:bg-primary-hover text-on-primary font-black py-4 rounded-lg text-xl uppercase tracking-tighter tactile-btn tactile-btn-primary disabled:opacity-50 ${focusRing}`}
                        >
                            {processing ? "Creating..." : "Create Account"}
                        </button>
                    </form>

                    <p className="mt-6 text-center text-xs font-bold text-on-surface-variant">
                        Already have an account?{" "}
                        <Link href="/teacher/login" className={`text-accent underline underline-offset-4 ${focusRing} rounded`}>Login</Link>
                    </p>
                </section>
            </main>
            <Toast />
        </div>
    );
}
