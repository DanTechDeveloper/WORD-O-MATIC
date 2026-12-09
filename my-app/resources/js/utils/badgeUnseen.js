// ponytail: tab-scoped "new badge" nudge. flash.new_badges dies on the next
// Inertia request, so the red dot cannot read flash — GameResults marks on
// modal dismissal, BottomNav subscribes, Badges clears on visit.
// sessionStorage (not localStorage): a nudge, not a record; a new tab is a
// clean slate on purpose.
const KEY = "wordomaticBadgeUnseen";
const listeners = new Set();

function storage() {
    return typeof sessionStorage === "undefined" ? null : sessionStorage;
}

export function isBadgeUnseen() {
    try {
        return storage()?.getItem(KEY) === "1";
    } catch {
        return false;
    }
}

function publish() {
    const value = isBadgeUnseen();
    listeners.forEach((listener) => listener(value));
}

export function markBadgeUnseen() {
    try {
        storage()?.setItem(KEY, "1");
    } catch {
        // storage blocked (private mode) — dot just won't show
    }
    publish();
}

export function clearBadgeUnseen() {
    try {
        storage()?.removeItem(KEY);
    } catch {
        // nothing to clear
    }
    publish();
}

export function subscribeBadgeUnseen(listener) {
    listeners.add(listener);
    return () => listeners.delete(listener);
}
