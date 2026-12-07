import { Head, useForm, Link } from "@inertiajs/react";
import { useEffect, useState } from "react";
import Toast from "@/Components/Shared/Toast";

const focusRing = "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-secondary-container focus-visible:ring-offset-2 focus-visible:ring-offset-background";

export default function ForgotPassword() {
    const { data, setData, post, processing, errors } = useForm({ email: "" });
    const [cooldown, setCooldown] = useState(0);

    useEffect(() => {
        if (cooldown <= 0) return;
        const t = setTimeout(() => setCooldown((s) => s - 1), 1000);
        return () => clearTimeout(t);
    }, [cooldown]);

    const submit = (e) => {
        e.preventDefault();
        post("/teacher/forgot-password", { onSuccess: () => setCooldown(60) });
    };

    return (
        <div className="min-h-screen flex items-center justify-center bg-background text-on-background p-4 relative">
            <Head title="Forgot Password - Word-O-Matic"><meta head-key="robots" name="robots" content="noindex, nofollow, noarchive" /></Head>
            <main className="relative w-full max-w-lg z-10">
                <section className="bg-surface-container-high border-4 border-outline rounded-2xl p-4 sm:p-6 md:p-10 tactile-card">
                    <header className="text-center mb-8">
                        <h1 className="text-3xl font-black uppercase italic tracking-tighter text-on-surface">Forgot <span className="text-accent">Password</span></h1>
                        <p className="text-on-surface-variant text-xs font-black uppercase tracking-widest mt-2">We’ll email a reset link</p>
                    </header>
                    <form onSubmit={submit} className="space-y-6">
                        <div className="space-y-2">
                            <label htmlFor="email" className="text-sm font-black uppercase tracking-widest text-on-surface-variant ml-2">Email:</label>
                            <input id="email" type="email" value={data.email} onChange={(e) => setData("email", e.target.value)}
                                className={`w-full bg-surface-container-highest border-2 border-outline-variant p-4 rounded-lg font-bold text-on-surface ${focusRing}`} />
                            {errors.email && <p role="alert" className="text-error font-bold text-xs ml-2 uppercase">{errors.email}</p>}
                        </div>
                        <button type="submit" disabled={processing || cooldown > 0} className={`w-full bg-primary hover:bg-primary-hover text-on-primary font-black py-4 rounded-lg text-xl uppercase tracking-tighter tactile-btn tactile-btn-primary disabled:opacity-50 ${focusRing}`}>
                            {processing ? "Sending..." : cooldown > 0 ? `Resend in ${cooldown}s` : "Send Reset Link"}
                        </button>
                    </form>
                    <p className="mt-6 text-center text-xs font-bold text-on-surface-variant">
                        <Link href="/teacher/login" className={`text-accent underline underline-offset-4 ${focusRing} rounded`}>Back to login</Link>
                    </p>
                </section>
            </main>
            <Toast />
        </div>
    );
}
