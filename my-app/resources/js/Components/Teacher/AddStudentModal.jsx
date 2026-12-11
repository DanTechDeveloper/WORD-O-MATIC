import React, { useEffect } from "react";
import { useForm } from "@inertiajs/react";

export default function AddStudentModal({
    isOpen,
    onClose,
    existingStudentIds = new Set(),
    onCreated,
}) {
    const { data, setData, post, processing, errors, reset } = useForm({
        fullName: "",
        pin: "",
        studentID: "",
        section: "",
        gender: "",
        parent_email: "",
    });

    // Function to generate a random 4-digit PIN
    const generatePin = () => {
        const newPin = Math.floor(1000 + Math.random() * 9000).toString();
        setData("pin", newPin);
    };

    // Generate a PIN whenever the modal opens
    useEffect(() => {
        if (isOpen) {
            setData({
                fullName: "",
                studentID: "",
                section: "",
                pin: Math.floor(1000 + Math.random() * 9000).toString(),
                gender: "",
                parent_email: "",
            });
        } else {
            reset();
        }
    }, [isOpen]);

    const nameOk = data.fullName.trim().length > 0;
    const idOk = data.studentID.trim().length > 0;
    const idUnique = !existingStudentIds.has(data.studentID.trim().toLowerCase());
    const sectionOk = data.section.trim().length > 0;
    const pinOk = /^\d{4}$/.test(data.pin);
    const emailOk =
        data.parent_email.trim() === "" ||
        /^\S+@\S+\.\S+$/.test(data.parent_email.trim());

    const fieldError = (name) => {
        switch (name) {
            case "fullName":
                return nameOk ? null : "Full name is required.";
            case "studentID":
                if (!idOk) return "Student ID is required.";
                if (!idUnique) return "This ID is already registered.";
                return null;
            case "section":
                return sectionOk ? null : "Section is required.";
            case "pin":
                return pinOk ? null : "PIN must be 4 digits.";
            case "parent_email":
                return emailOk ? null : "Enter a valid email.";
            default:
                return null;
        }
    };

    const shownError = (name) => fieldError(name) || errors[name];

    const formValid = nameOk && idOk && idUnique && sectionOk && pinOk && emailOk;

    if (!isOpen) return null;

    const handleSubmit = (e) => {
        e.preventDefault();
        post("/teacher/addStudent", {
            onSuccess: () => {
                onCreated?.();
                onClose();
                reset();
            },
        });
    };

    const inputClass = (name) =>
        `w-full bg-surface-container-lowest border-3 sm:border-4 rounded-xl sm:rounded-2xl p-3 sm:p-4 text-sm sm:text-base text-white font-bold focus:border-accent outline-none transition-all placeholder:text-on-surface-variant/40 ${
            shownError(name) ? "border-error" : "border-outline/20"
        }`;

    return (
        <div className="fixed inset-0 z-50 flex items-end sm:items-center justify-center p-0 sm:p-4">
            {/* Backdrop */}
            <div
                className="absolute inset-0 bg-background/80"
                onClick={onClose}
            ></div>

            {/* Modal Card */}
            <div className="relative w-full max-w-lg bg-surface-container border-4 border-outline/20 rounded-t-3xl sm:rounded-[2.5rem] shadow-[12px_12px_0_0_#020617] overflow-hidden animate-in fade-in zoom-in duration-200 max-h-[95dvh] sm:max-h-[90vh] overflow-y-auto">
                <header className="bg-surface-container-high p-4 sm:p-6 border-b-4 border-outline/20 flex justify-between items-center sticky top-0 z-10">
                    <h2 className="text-xl sm:text-2xl font-black text-white uppercase italic tracking-tighter flex items-center gap-2">
                        <span className="material-symbols-outlined text-accent">
                            person_add
                        </span>
                        Add New Student
                    </h2>
                    <button
                        onClick={onClose}
                        className="text-on-surface-variant hover:text-white transition-colors"
                    >
                        <span className="material-symbols-outlined">close</span>
                    </button>
                </header>

                <form onSubmit={handleSubmit} className="p-4 sm:p-6 lg:p-8 space-y-5 sm:space-y-6">
                    {/* Student ID Input */}
                    <div className="space-y-2">
                        <label className="block text-xs font-black text-on-surface-variant uppercase tracking-widest ml-2">
                            STUDENT ID
                        </label>
                        <input
                            required
                            type="text"
                            value={data.studentID}
                            onChange={(e) =>
                                setData("studentID", e.target.value)
                            }
                            className={inputClass("studentID")}
                            placeholder="e.g. 2023-000001"
                        />
                        {shownError("studentID") && (
                            <p className="text-error text-[10px] font-black mt-1 uppercase ml-2">
                                {shownError("studentID")}
                            </p>
                        )}
                    </div>
                    {/* Grade & Section Input */}
                    <div className="space-y-2">
                        <label className="block text-xs font-black text-on-surface-variant uppercase tracking-widest ml-2">
                            GRADE & SECTION
                        </label>
                        <input
                            required
                            type="text"
                            value={data.section}
                            onChange={(e) => setData("section", e.target.value)}
                            className={inputClass("section")}
                            placeholder="e.g. Grade 3 - A"
                        />
                        {shownError("section") && (
                            <p className="text-error text-[10px] font-black mt-1 uppercase ml-2">
                                {shownError("section")}
                            </p>
                        )}
                    </div>
                    <div className="space-y-2">
                        <label className="block text-xs font-black text-on-surface-variant uppercase tracking-widest ml-2">
                            Full Name
                        </label>
                        <input
                            required
                            type="text"
                            value={data.fullName}
                            onChange={(e) =>
                                setData("fullName", e.target.value)
                            }
                            className={inputClass("fullName")}
                            placeholder="e.g. LEO JUPITER"
                        />
                        {shownError("fullName") && (
                            <p className="text-error text-[10px] font-black mt-1 uppercase ml-2">
                                {shownError("fullName")}
                            </p>
                        )}
                    </div>
                    {/* PIN Input with Auto-Gen */}
                    <div className="space-y-2">
                        <label className="block text-xs font-black text-on-surface-variant uppercase tracking-widest ml-2">
                            Access PIN (Auto-Generated)
                        </label>
                        <div className="flex gap-2">
                            <input
                                readOnly
                                type="text"
                                value={data.pin}
                                className="flex-1 bg-surface-container-lowest border-3 sm:border-4 border-outline/20 rounded-xl sm:rounded-2xl p-3 sm:p-4 text-lime-400 font-black text-xl sm:text-2xl tracking-[0.3em] sm:tracking-[0.5em] text-center outline-none"
                            />
                            <button
                                type="button"
                                onClick={generatePin}
                                className="bg-surface-container-high hover:bg-surface-container text-white px-3 sm:px-4 rounded-xl sm:rounded-2xl border-3 sm:border-4 border-background transition-all flex items-center justify-center shadow-[4px_4px_0_0_#020617] active:translate-y-0.5 active:shadow-none"
                                title="Regenerate PIN"
                            >
                                <span className="material-symbols-outlined">
                                    refresh
                                </span>
                            </button>
                        </div>
                        <p className="text-[10px] text-on-surface-variant/60 font-bold uppercase tracking-tight ml-2">
                            The student will use this PIN to log in. Must be unique for this name (same-name only).
                        </p>
                        {shownError("pin") && (
                            <p className="text-error text-[10px] font-black mt-1 uppercase ml-2">
                                {shownError("pin")}
                            </p>
                        )}
                    </div>
                    {/* Parent Email */}
                    <div className="space-y-2">
                        <label className="block text-xs font-black text-on-surface-variant uppercase tracking-widest ml-2">
                            PARENT EMAIL
                        </label>
                        <input
                            type="email"
                            value={data.parent_email}
                            onChange={(e) =>
                                setData("parent_email", e.target.value)
                            }
                            className={inputClass("parent_email")}
                            placeholder="e.g. parent@email.com"
                        />
                        {shownError("parent_email") && (
                            <p className="text-error text-[10px] font-black mt-1 uppercase ml-2">
                                {shownError("parent_email")}
                            </p>
                        )}
                    </div>

                    {/* Gender Selection */}
                    <div className="space-y-2">
                        <label className="block text-xs font-black text-on-surface-variant uppercase tracking-widest ml-2">
                            GENDER
                        </label>
                        <div className="flex gap-3">
                            <label className={`flex-1 flex items-center justify-center gap-2 p-3 sm:p-4 rounded-xl sm:rounded-2xl border-3 sm:border-4 cursor-pointer transition-all font-black uppercase text-sm ${data.gender === 'male' ? 'bg-sky-900/50 border-sky-500 text-sky-400' : 'bg-surface-container-lowest border-outline/20 text-on-surface-variant hover:border-outline'}`}>
                                <input
                                    type="radio"
                                    name="gender"
                                    value="male"
                                    checked={data.gender === 'male'}
                                    onChange={(e) => setData("gender", e.target.value)}
                                    className="sr-only"
                                />
                                <span className="material-symbols-outlined">male</span>
                                Male
                            </label>
                            <label className={`flex-1 flex items-center justify-center gap-2 p-3 sm:p-4 rounded-xl sm:rounded-2xl border-3 sm:border-4 cursor-pointer transition-all font-black uppercase text-sm ${data.gender === 'female' ? 'bg-pink-900/50 border-pink-500 text-pink-400' : 'bg-surface-container-lowest border-outline/20 text-on-surface-variant hover:border-outline'}`}>
                                <input
                                    type="radio"
                                    name="gender"
                                    value="female"
                                    checked={data.gender === 'female'}
                                    onChange={(e) => setData("gender", e.target.value)}
                                    className="sr-only"
                                />
                                <span className="material-symbols-outlined">female</span>
                                Female
                            </label>
                        </div>
                        {shownError("gender") && (
                            <p className="text-error text-[10px] font-black mt-1 uppercase ml-2">
                                {shownError("gender")}
                            </p>
                        )}
                    </div>

                    {/* Action Buttons */}
                    <div className="pt-4 flex flex-col gap-3">
                        {!formValid && (
                            <p className="text-[10px] text-error font-black uppercase tracking-widest text-center">
                                Resolve the highlighted fields to continue.
                            </p>
                        )}
                        <button
                            type="submit"
                            disabled={processing || !formValid}
                            className={`flex-1 bg-accent text-background font-black uppercase italic py-3 sm:py-4 text-sm sm:text-base rounded-xl sm:rounded-2xl border-3 sm:border-4 border-background shadow-[6px_6px_0_0_#3f6212] hover:translate-y-0.5 hover:shadow-[3px_3px_0_0_#3f6212] transition-all ${processing || !formValid ? "opacity-50 cursor-not-allowed" : ""}`}
                        >
                            {processing ? "Adding..." : "Add Student"}
                        </button>
                    </div>
                </form>
            </div>
        </div>
    );
}
