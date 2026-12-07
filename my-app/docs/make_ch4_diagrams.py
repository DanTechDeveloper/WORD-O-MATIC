import pathlib
import textwrap
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch, Polygon, Circle, Rectangle
from matplotlib.lines import Line2D

OUT = pathlib.Path('/opt/lampp/htdocs/WordOMatic/my-app/docs')
FONT = 'Liberation Serif'
plt.rcParams['font.family'] = FONT
plt.rcParams['font.serif'] = [FONT, 'DejaVu Serif']

LINE = '#1F2937'
GREY = '#4B5563'
FILL_CONTAINER = '#EEF2F7'
FILL_BOX = '#FFFFFF'
FILL_DECISION = '#F8FAFC'


def new(title):
    # Matches 6.000in x 3.868in aspect (~1.551) with ~1:1 world units on (120 x 77)
    fig, ax = plt.subplots(figsize=(10.5, 6.75))
    ax.set_xlim(0, 120)
    ax.set_ylim(0, 77)
    ax.axis('off')
    fig.patch.set_facecolor('white')
    ax.set_facecolor('white')
    if title:
        ax.set_title(title, fontsize=14.5, fontfamily=FONT, fontweight='bold', pad=8)
    return fig, ax


def save(fig, name):
    fig.tight_layout(pad=0.45)
    fig.savefig(OUT / name, dpi=250, bbox_inches='tight', facecolor='white')
    plt.close(fig)
    print('saved', name)


# ==============================================================================
# ACTIVITY DIAGRAMS (Figures 5a–5e) — Strict orthogonal lanes & crisp arrows
# ==============================================================================
def a_start(ax, x, y):
    ax.add_patch(Circle((x, y), 1.4, facecolor='black', edgecolor='black', zorder=5))


def a_end(ax, x, y):
    ax.add_patch(Circle((x, y), 2.0, facecolor='white', edgecolor='black', lw=1.2, zorder=4))
    ax.add_patch(Circle((x, y), 1.35, facecolor='black', edgecolor='black', zorder=5))


def a_box(ax, x, y, text, w=42, h=7.4, fs=10.5):
    ax.add_patch(FancyBboxPatch((x - w / 2, y - h / 2), w, h,
                                boxstyle='round,pad=0.0,rounding_size=1.3',
                                linewidth=1.15, edgecolor=LINE, facecolor='white', zorder=3))
    ax.text(x, y, text, ha='center', va='center', fontsize=fs, fontfamily=FONT, zorder=4)


def a_diamond(ax, x, y, text, w=34, h=8.6, fs=10.0):
    pts = [[x, y + h / 2], [x + w / 2, y], [x, y - h / 2], [x - w / 2, y]]
    ax.add_patch(Polygon(pts, closed=True, linewidth=1.15, edgecolor=LINE,
                         facecolor=FILL_DECISION, zorder=3))
    ax.text(x, y, text, ha='center', va='center', fontsize=fs, fontfamily=FONT, zorder=4)


def a_wire(ax, pts, label=None, lx=None, ly=None, arrow=True, fs=9.5):
    xs = [p[0] for p in pts]
    ys = [p[1] for p in pts]
    if not arrow:
        ax.add_line(Line2D(xs, ys, color=LINE, lw=1.2, solid_joinstyle='round', zorder=2))
    else:
        if len(pts) > 2:
            ax.add_line(Line2D(xs[:-1], ys[:-1], color=LINE, lw=1.2, solid_joinstyle='round', zorder=2))
        ax.add_patch(FancyArrowPatch(
            pts[-2], pts[-1], arrowstyle='-|>', mutation_scale=12.5,
            lw=1.2, color=LINE, shrinkA=0, shrinkB=0, zorder=2,
        ))
    if label:
        tx = lx if lx is not None else (pts[0][0] + pts[-1][0]) / 2
        ty = ly if ly is not None else (pts[0][1] + pts[-1][1]) / 2
        ax.text(tx, ty, label, ha='center', va='center', fontsize=fs, fontfamily=FONT, zorder=5,
                bbox=dict(fc='white', ec='none', alpha=0.95, pad=0.35))


# --- 5a Student Login and Onboarding ---
def make_5a():
    fig, ax = new('Figure 5a. Student Login and Onboarding Activity Diagram')
    CX = 60
    a_start(ax, CX, 72.5)
    a_wire(ax, [(CX, 71.1), (CX, 66.2)])

    a_box(ax, CX, 62.5, 'Enter Name + 4-digit PIN')
    a_wire(ax, [(CX, 58.8), (CX, 53.8)])

    a_diamond(ax, CX, 49.5, 'Valid credentials?', w=34, h=8.6)
    a_wire(ax, [(43, 49.5), (25, 49.5), (25, 62.5), (39, 62.5)],
           label='No', lx=31, ly=51.4)
    a_wire(ax, [(CX, 45.2), (CX, 40.3)], label='Yes', lx=64.0, ly=42.8)

    a_diamond(ax, CX, 36.0, 'Default avatar?', w=32, h=8.6)
    # Yes -> Select Avatar right -> join Tutorial
    AX = 97
    a_wire(ax, [(76, 36.0), (84.0, 36.0)], label='Yes', lx=79.5, ly=37.9)
    a_box(ax, AX, 36.0, 'Select Avatar', w=26, h=7.4)
    a_wire(ax, [(AX, 32.3), (AX, 23.5), (81, 23.5)])
    a_wire(ax, [(CX, 31.7), (CX, 27.2)], label='No', lx=64.0, ly=29.5)

    a_box(ax, CX, 23.5, 'Tutorial (Word Blast + Story Quest)')
    a_wire(ax, [(CX, 19.8), (CX, 15.7)])

    a_box(ax, CX, 12.0, 'Student Dashboard')
    a_wire(ax, [(CX, 8.3), (CX, 5.5)])
    a_end(ax, CX, 3.5)
    save(fig, 'wordomatic-act-login-onboarding.png')


# --- 5b Teacher Student Management ---
def make_5b():
    fig, ax = new('Figure 5b. Teacher Student Management Activity Diagram')
    CX, LX, RX = 60, 26, 94
    a_start(ax, CX, 72.5)
    a_wire(ax, [(CX, 71.1), (CX, 66.2)])

    a_box(ax, CX, 62.5, 'Teacher Login (Username + Password)', w=46)
    a_wire(ax, [(CX, 58.8), (CX, 53.7)])

    a_box(ax, CX, 50.0, 'Open Student Management', w=46)
    a_wire(ax, [(CX, 46.3), (CX, 41.8)])

    a_diamond(ax, CX, 37.5, 'Add or Edit?', w=32, h=8.6)
    a_wire(ax, [(44, 37.5), (LX, 37.5), (LX, 28.7)], label='Add', lx=35, ly=39.4)
    a_wire(ax, [(76, 37.5), (RX, 37.5), (RX, 28.7)], label='Edit', lx=85, ly=39.4)

    a_box(ax, LX, 25.0, 'Add New Student\n(ID, Name, PIN, Gender)', w=36, h=7.8)
    a_box(ax, RX, 25.0, 'Edit Student / Reset PIN', w=36, h=7.8)

    a_wire(ax, [(LX, 21.1), (LX, 13.0), (39, 13.0)])
    a_wire(ax, [(RX, 21.1), (RX, 13.0), (81, 13.0)])

    a_box(ax, CX, 13.0, 'Save → Student List Updated', w=42, h=7.4)
    a_wire(ax, [(CX, 9.3), (CX, 5.7)])
    a_end(ax, CX, 3.7)
    save(fig, 'wordomatic-act-student-management.png')


# --- 5c Word Module Editing ---
def make_5c():
    fig, ax = new('Figure 5c. Word Module Editing Activity Diagram')
    CX, LX, RX = 60, 26, 94
    a_start(ax, CX, 72.5)
    a_wire(ax, [(CX, 71.1), (CX, 66.2)])

    a_box(ax, CX, 62.5, 'Open Word Modules', w=44)
    a_wire(ax, [(CX, 58.8), (CX, 53.7)])

    a_box(ax, CX, 50.0, 'Select Level (1–10) & Fill 10 Words', w=44)
    a_wire(ax, [(CX, 46.3), (CX, 41.8)])

    a_diamond(ax, CX, 37.5, 'Valid words?', w=32, h=8.6)
    a_wire(ax, [(44, 37.5), (LX, 37.5), (LX, 28.7)], label='No', lx=35, ly=39.4)
    a_wire(ax, [(76, 37.5), (RX, 37.5), (RX, 28.7)], label='Yes', lx=85, ly=39.4)

    a_box(ax, LX, 25.0, 'Show Validation Error /\nConfirm Progress Reset', w=36, h=7.8)
    a_wire(ax, [(LX - 18, 25.0), (4.0, 25.0), (4.0, 50.0), (CX - 22, 50.0)],
           label='fix', lx=11.5, ly=51.8)

    a_box(ax, RX, 25.0, 'saveWithWords()', w=36, h=7.8)
    a_wire(ax, [(RX, 21.1), (RX, 13.0), (80, 13.0)])

    a_box(ax, CX, 13.0, 'Word Module Updated', w=40, h=7.4)
    a_wire(ax, [(CX, 9.3), (CX, 5.7)])
    a_end(ax, CX, 3.7)
    save(fig, 'wordomatic-act-word-module.png')


# --- 5d Paragraph Module Editing ---
def make_5d():
    fig, ax = new('Figure 5d. Paragraph Module Editing Activity Diagram')
    CX, LX, RX = 60, 26, 94
    a_start(ax, CX, 72.5)
    a_wire(ax, [(CX, 71.1), (CX, 66.2)])

    a_box(ax, CX, 62.5, 'Open Paragraph Modules', w=44)
    a_wire(ax, [(CX, 58.8), (CX, 53.7)])

    a_box(ax, CX, 50.0, 'Select Level (1–10) & Enter Content', w=44)
    a_wire(ax, [(CX, 46.3), (CX, 41.8)])

    a_diamond(ax, CX, 37.5, 'Empty or level 0?', w=34, h=8.6)
    a_wire(ax, [(43, 37.5), (LX, 37.5), (LX, 28.7)], label='Yes', lx=34.5, ly=39.4)
    a_wire(ax, [(77, 37.5), (RX, 37.5), (RX, 28.7)], label='No', lx=85.5, ly=39.4)

    a_box(ax, LX, 25.0, 'Reject with Validation Error', w=36, h=7.8)
    a_wire(ax, [(LX - 18, 25.0), (4.0, 25.0), (4.0, 50.0), (CX - 22, 50.0)],
           label='fix', lx=11.5, ly=51.8)

    a_box(ax, RX, 25.0, 'saveWithContent()', w=36, h=7.8)
    a_wire(ax, [(RX, 21.1), (RX, 13.0), (81, 13.0)])

    a_box(ax, CX, 13.0, 'Levels Rebuilt (sentence_stats)', w=42, h=7.4)
    a_wire(ax, [(CX, 9.3), (CX, 5.7)])
    a_end(ax, CX, 3.7)
    save(fig, 'wordomatic-act-paragraph-module.png')


# --- 5e Teacher Monitoring and Report ---
def make_5e():
    fig, ax = new('Figure 5e. Teacher Monitoring and Report Activity Diagram')
    CX, LX, RX = 60, 28, 92
    a_start(ax, CX, 72.5)
    a_wire(ax, [(CX, 71.1), (CX, 65.7)])

    a_box(ax, CX, 62.0, 'Open Teacher Dashboard', w=44)
    a_wire(ax, [(CX, 58.3), (CX, 52.7)])

    a_box(ax, CX, 49.0, 'View Class Health / Live Stats (10s poll)', w=46)
    a_wire(ax, [(CX, 45.3), (CX, 40.3)])

    a_diamond(ax, CX, 36.0, 'Action?', w=30, h=8.6)
    a_wire(ax, [(45, 36.0), (LX, 36.0), (LX, 26.2)], label='Inspect', lx=36, ly=37.9)
    a_wire(ax, [(75, 36.0), (RX, 36.0), (RX, 26.2)], label='Report', lx=84, ly=37.9)

    a_box(ax, LX, 22.5, 'Student Details / Drill-down', w=36, h=7.4)
    a_box(ax, RX, 22.5, 'Generate Excel / Send Email', w=36, h=7.4)

    # Clean orthogonal merge bar before final node
    a_wire(ax, [(LX, 18.8), (LX, 11.5), (CX, 11.5)], arrow=False)
    a_wire(ax, [(RX, 18.8), (RX, 11.5), (CX, 11.5)], arrow=False)
    a_wire(ax, [(CX, 11.5), (CX, 6.2)])
    a_end(ax, CX, 4.2)
    save(fig, 'wordomatic-act-monitoring-report.png')


make_5a()
make_5b()
make_5c()
make_5d()
make_5e()


# ==============================================================================
# SEQUENCE DIAGRAMS (Figures 12a–12e) — Non-overlapping actors + real arrowheads
# ==============================================================================
def sequence(name, title, actors, msgs):
    fig, ax = new(title)
    n = len(actors)
    if n == 4:
        xs = [15.0, 45.0, 75.0, 105.0]
        box_w = 24.0
    else:
        xs = [12.5, 36.25, 60.0, 83.75, 107.5]
        box_w = 21.0

    top_y, foot_y = 66.0, 5.5
    for x, label in zip(xs, actors):
        ax.add_patch(Rectangle((x - box_w / 2, top_y), box_w, 7.2,
                               facecolor='#F8FAFC', edgecolor=LINE, lw=1.15, zorder=3))
        ax.text(x, top_y + 3.6, label, ha='center', va='center',
                fontweight='bold', fontsize=9.8, fontfamily=FONT, zorder=4)
        ax.plot([x, x], [top_y, foot_y], ls='--', color='#9CA3AF', lw=1.0, zorder=1)
        ax.plot([x - 1.5, x + 1.5], [foot_y, foot_y], color=LINE, lw=1.15, zorder=2)

    y = 61.0
    span = 52.0
    step = span / max(len(msgs), 1)
    for idx, msg in enumerate(msgs, 1):
        src, dst, label = msg[:3]
        reply = msg[3] if len(msg) > 3 else False
        x1, x2 = xs[src], xs[dst]
        ls = '--' if reply else '-'
        astyle = '->' if reply else '-|>'

        if src == dst:
            loop_w = 8.5
            drop = min(2.4, step * 0.44)
            ax.plot([x1, x1 + loop_w, x1 + loop_w], [y, y, y - drop],
                    color=LINE, lw=1.2, solid_joinstyle='round', zorder=3)
            ax.add_patch(FancyArrowPatch(
                (x1 + loop_w, y - drop), (x1, y - drop),
                arrowstyle='-|>', mutation_scale=11.5, lw=1.2, color=LINE,
                shrinkA=0, shrinkB=0, zorder=3,
            ))
            lx, ly, ha = x1 + loop_w + 1.2, y - drop / 2, 'left'
        else:
            direction = 1 if x2 > x1 else -1
            ax.add_patch(FancyArrowPatch(
                (x1, y), (x2, y),
                arrowstyle=astyle, mutation_scale=12.5, lw=1.25, linestyle=ls,
                color=LINE, shrinkA=0, shrinkB=0, zorder=3,
            ))
            lx = (x1 + x2) / 2
            ly = y + 1.15
            ha = 'center'

        wrapped = textwrap.fill(label, width=32)
        ax.text(lx, ly, wrapped, ha=ha, va='bottom' if src != dst else 'center',
                fontsize=9.3, fontfamily=FONT, zorder=4,
                bbox=dict(fc='white', ec='none', alpha=1.0, pad=0.45))

        # Place step badge offset slightly from start lifeline so arrowhead at dst stays unobstructed
        badge_x = x1 + (1.4 if (src == dst or x2 > x1) else -1.4)
        ax.add_patch(Circle((badge_x, y), 1.35, facecolor=LINE, edgecolor=LINE, zorder=6))
        ax.text(badge_x, y, str(idx), ha='center', va='center', fontsize=7.8,
                color='white', fontweight='bold', fontfamily=FONT, zorder=7)
        y -= step

    save(fig, name)


sequence(
    'wordomatic-seq-login.png',
    'Figure 12a. Student Login Sequence Diagram',
    ['Student', 'Auth\n(UserController)', 'Database', 'BadgeService'],
    [
        (0, 1, 'POST login (name, PIN)'),
        (1, 2, 'Lookup name; Hash::check(pin)'),
        (2, 1, 'user row', True),
        (1, 0, 'Session + redirect', True),
        (1, 3, 'checkAllEligibleBadges()'),
        (3, 2, 'Read / write student_badges'),
        (3, 0, 'Badge unlock flash (if any)', True),
    ],
)

sequence(
    'wordomatic-seq-wordblast.png',
    'Figure 12b. Word Blast Round Sequence Diagram',
    ['Student', 'Gameplay\n(React)', 'Deepgram ASR', 'Student\nController', 'Database'],
    [
        (0, 1, 'Tap microphone'),
        (1, 2, 'Open stream (nova-3, wss)'),
        (2, 1, 'Transcript events', True),
        (1, 1, 'Exact match → verdict'),
        (1, 3, 'POST mastery / finishRound'),
        (3, 4, 'Upsert mastery + progress'),
        (4, 3, 'saved', True),
        (3, 1, '204 No Content / Inertia props', True),
        (1, 0, 'View results', True),
    ],
)

sequence(
    'wordomatic-seq-storyquest.png',
    'Figure 12c. Story Quest Round Sequence Diagram',
    ['Student', 'Gameplay\n(React)', 'Deepgram ASR', 'Student\nController', 'Database'],
    [
        (0, 1, 'Read paragraph (one pass)'),
        (1, 2, 'Open stream (nova-3, wss)'),
        (2, 1, 'Cumulative transcript', True),
        (1, 1, 'Sentence-aware match'),
        (1, 3, 'POST paragraph mastery'),
        (3, 4, 'Upsert mastery + sentence_scores'),
        (4, 3, 'saved', True),
        (3, 1, '204 No Content / Inertia props', True),
        (1, 0, 'Results / sentence verdict', True),
    ],
)

sequence(
    'wordomatic-seq-module-management.png',
    'Figure 12d. Module Management Sequence Diagram',
    ['Teacher', 'TeacherController', 'Service\n(Level / Progress)', 'Database'],
    [
        (0, 1, 'PUT module update'),
        (1, 1, 'validate(level, words, dup)'),
        (1, 2, 'saveWithWords() / saveWithContent()'),
        (2, 3, 'DELETE + INSERT words'),
        (3, 2, 'done', True),
        (2, 1, 'saved', True),
        (1, 0, 'Module list updated', True),
    ],
)

sequence(
    'wordomatic-seq-report.png',
    'Figure 12e. Report Generation Sequence Diagram',
    ['Teacher', 'ReportController', 'ReportService', 'Database', 'Mailer'],
    [
        (0, 1, 'GET /teacher/reports/export'),
        (1, 2, 'curriculum + struggle rows'),
        (2, 3, 'SELECT mastery rows'),
        (3, 2, 'rows', True),
        (2, 1, 'Excel workbook', True),
        (1, 0, 'Download .xlsx', True),
        (0, 1, 'POST send-emails'),
        (1, 2, 'trainingSentenceWords()'),
        (2, 3, 'SELECT per-student rows'),
        (1, 4, 'Mail::queue() (sync)'),
        (4, 0, 'Reports delivered', True),
    ],
)


# ==============================================================================
# DEPLOYMENT DIAGRAM (Figure 22) — True architecture + zero diagonal crossings
# ==============================================================================
def make_deployment():
    fig, ax = new('Figure 22. Deployment Diagram')

    # Outer runtime container: Client Device (Left, x=3..43, y=22..60)
    ax.add_patch(FancyBboxPatch((3, 22), 40, 38,
                                boxstyle='round,pad=0.0,rounding_size=1.2',
                                lw=1.25, edgecolor=LINE, facecolor=FILL_CONTAINER, zorder=2))
    ax.text(23, 57.0, 'Client Device', ha='center', va='center',
            fontsize=12.5, fontfamily=FONT, fontweight='bold', zorder=4)
    ax.add_patch(FancyBboxPatch((7, 41), 32, 11.5,
                                boxstyle='round,pad=0.0,rounding_size=0.9',
                                lw=1.05, edgecolor=LINE, facecolor=FILL_BOX, zorder=3))
    ax.text(23, 46.75, 'Browser\n(React 18 + Inertia v2)', ha='center', va='center',
            fontsize=10.2, fontfamily=FONT, zorder=4)
    ax.add_patch(FancyBboxPatch((7, 25.5), 32, 11.5,
                                boxstyle='round,pad=0.0,rounding_size=0.9',
                                lw=1.05, edgecolor=LINE, facecolor=FILL_BOX, zorder=3))
    ax.text(23, 31.25, 'Microphone + RNNoise WASM\n+ AudioGate (16 kHz PCM)', ha='center', va='center',
            fontsize=9.5, fontfamily=FONT, zorder=4)

    # Outer runtime container: Vercel Container sin1 (Right, x=73..117, y=22..60)
    ax.add_patch(FancyBboxPatch((73, 22), 44, 38,
                                boxstyle='round,pad=0.0,rounding_size=1.2',
                                lw=1.25, edgecolor=LINE, facecolor=FILL_CONTAINER, zorder=2))
    ax.text(95, 57.0, 'Vercel Container (sin1)', ha='center', va='center',
            fontsize=12.5, fontfamily=FONT, fontweight='bold', zorder=4)
    ax.add_patch(FancyBboxPatch((77, 46), 36, 7.2,
                                boxstyle='round,pad=0.0,rounding_size=0.9',
                                lw=1.05, edgecolor=LINE, facecolor=FILL_BOX, zorder=3))
    ax.text(95, 49.6, 'Caddy (immutable /build/*, /sounds/*)', ha='center', va='center',
            fontsize=9.5, fontfamily=FONT, zorder=4)
    ax.add_patch(FancyBboxPatch((77, 34.5), 36, 8.8,
                                boxstyle='round,pad=0.0,rounding_size=0.9',
                                lw=1.05, edgecolor=LINE, facecolor=FILL_BOX, zorder=3))
    ax.text(95, 38.9, 'FrankenPHP 1 (PHP 8.4, num_threads=8)\nLaravel 13 + Inertia', ha='center', va='center',
            fontsize=9.5, fontfamily=FONT, zorder=4)
    ax.add_patch(FancyBboxPatch((77, 24.8), 36, 7.2,
                                boxstyle='round,pad=0.0,rounding_size=0.9',
                                lw=1.05, edgecolor=LINE, facecolor=FILL_BOX, zorder=3))
    ax.text(95, 28.4, 'Vite Build Assets (/public/build)', ha='center', va='center',
            fontsize=9.5, fontfamily=FONT, zorder=4)

    # External Node Top-Right: Parent Email (directly above Vercel)
    ax.add_patch(FancyBboxPatch((75, 67.5), 40, 7.2,
                                boxstyle='round,pad=0.0,rounding_size=0.9',
                                lw=1.1, edgecolor=LINE, facecolor='#F8FAFC', zorder=3))
    ax.text(95, 71.1, 'Parent Email (Gmail SMTP :587)', ha='center', va='center',
            fontsize=10.2, fontfamily=FONT, zorder=4)

    # External Node Bottom-Left: Deepgram ASR (directly below Client Device!)
    ax.add_patch(FancyBboxPatch((3, 3.5), 40, 8.5,
                                boxstyle='round,pad=0.0,rounding_size=0.9',
                                lw=1.1, edgecolor=LINE, facecolor='#F8FAFC', zorder=3))
    ax.text(23, 7.75, 'Deepgram ASR\n(api.au.deepgram.com)', ha='center', va='center',
            fontsize=10.0, fontfamily=FONT, zorder=4)

    # External Node Bottom-Right: Aiven MySQL 8.4 (directly below Vercel!)
    ax.add_patch(FancyBboxPatch((73, 3.5), 44, 8.5,
                                boxstyle='round,pad=0.0,rounding_size=0.9',
                                lw=1.1, edgecolor=LINE, facecolor='#F8FAFC', zorder=3))
    ax.text(95, 7.75, 'Aiven MySQL 8.4 (sfo)\nManaged Database', ha='center', va='center',
            fontsize=10.0, fontfamily=FONT, zorder=4)

    # Orthogonal connectors (wide gutters, visible arrowheads, zero overlapping labels)
    # 1. Client <-> Vercel HTTPS
    ax.add_patch(FancyArrowPatch((43, 44.5), (73, 44.5),
                                 arrowstyle='-|>', mutation_scale=13, lw=1.25, color=LINE,
                                 shrinkA=0, shrinkB=0, zorder=3))
    ax.text(58, 46.8, 'HTTPS (Inertia / Deepgram Token)', ha='center', va='center',
            fontsize=9.3, fontfamily=FONT, zorder=4)

    ax.add_patch(FancyArrowPatch((73, 37.5), (43, 37.5),
                                 arrowstyle='-|>', mutation_scale=12, lw=1.2, linestyle='--', color=LINE,
                                 shrinkA=0, shrinkB=0, zorder=3))
    ax.text(58, 35.0, 'HTML / JSON', ha='center', va='center',
            fontsize=9.3, fontfamily=FONT, zorder=4)

    # 2. Client -> Deepgram ASR (direct WebSocket wss — browser connects directly!)
    ax.add_patch(FancyArrowPatch((23, 22), (23, 12.0),
                                 arrowstyle='-|>', mutation_scale=13, lw=1.25, color=LINE,
                                 shrinkA=0, shrinkB=0, zorder=3))
    ax.text(24.5, 17.0, 'WebSocket (wss)\nnova-3, en-US', ha='left', va='center',
            fontsize=9.3, fontfamily=FONT, zorder=4)

    # 3. Vercel -> Aiven MySQL (SSL/TLS with ca.pem)
    ax.add_patch(FancyArrowPatch((95, 22), (95, 12.0),
                                 arrowstyle='-|>', mutation_scale=13, lw=1.25, color=LINE,
                                 shrinkA=0, shrinkB=0, zorder=3))
    ax.text(96.5, 17.0, 'SSL / TLS (ca.pem)', ha='left', va='center',
            fontsize=9.3, fontfamily=FONT, zorder=4)

    # 4. Vercel -> Parent Email (Mail::queue sync SMTP)
    ax.add_patch(FancyArrowPatch((95, 60), (95, 67.5),
                                 arrowstyle='-|>', mutation_scale=13, lw=1.25, color=LINE,
                                 shrinkA=0, shrinkB=0, zorder=3))
    ax.text(96.5, 63.75, 'SMTP / TLS\nMail::queue() (sync)', ha='left', va='center',
            fontsize=9.3, fontfamily=FONT, zorder=4)

    save(fig, 'wordomatic-deployment.png')


make_deployment()
print('ALL DONE')
