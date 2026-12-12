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
FILL_CONTAINER = '#EEF2F7'
FILL_BOX = '#FFFFFF'
FILL_DECISION = '#F8FAFC'


def new(figsize=(9.45, 6.08), xlim=(0, 120), ylim=(0, 77)):
    fig, ax = plt.subplots(figsize=figsize)
    ax.set_xlim(*xlim)
    ax.set_ylim(*ylim)
    ax.axis('off')
    fig.patch.set_facecolor('white')
    ax.set_facecolor('white')
    return fig, ax


def save(fig, name):
    fig.tight_layout(pad=0.35)
    fig.savefig(OUT / name, dpi=250, bbox_inches='tight', facecolor='white')
    plt.close(fig)
    print('saved', name)


# ==============================================================================
# ACTIVITY DIAGRAMS (Figures 4a–4e) — No baked-in titles (Word has caption below)
# ==============================================================================
def a_start(ax, x, y):
    ax.add_patch(Circle((x, y), 1.4, facecolor='black', edgecolor='black', zorder=5))


def a_end(ax, x, y):
    ax.add_patch(Circle((x, y), 2.0, facecolor='white', edgecolor='black', lw=1.2, zorder=4))
    ax.add_patch(Circle((x, y), 1.35, facecolor='black', edgecolor='black', zorder=5))


def a_box(ax, x, y, text, w=42, h=7.4, fs=13.4):
    ax.add_patch(FancyBboxPatch(
        (x - w / 2, y - h / 2), w, h,
        boxstyle='round,pad=0.0,rounding_size=1.3',
        linewidth=1.15, edgecolor=LINE, facecolor='white', zorder=3,
    ))
    ax.text(x, y, text, ha='center', va='center', fontsize=fs, fontfamily=FONT, zorder=4)


def a_diamond(ax, x, y, text, w=34, h=8.6, fs=13):
    pts = [[x, y + h / 2], [x + w / 2, y], [x, y - h / 2], [x - w / 2, y]]
    ax.add_patch(Polygon(pts, closed=True, linewidth=1.15, edgecolor=LINE,
                         facecolor=FILL_DECISION, zorder=3))
    ax.text(x, y, text, ha='center', va='center', fontsize=fs, fontfamily=FONT, zorder=4)


def a_wire(ax, pts, label=None, lx=None, ly=None, arrow=True, fs=12.2):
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


# --- 4a Student Login and Onboarding ---
def make_4a():
    fig, ax = new()
    CX = 60
    a_start(ax, CX, 73.5)
    a_wire(ax, [(CX, 72.1), (CX, 68.2)])

    a_box(ax, CX, 64.8, 'Enter Name + 4-digit PIN', w=42, h=6.8)
    a_wire(ax, [(CX, 61.4), (CX, 57.3)])

    a_diamond(ax, CX, 53.3, 'Valid credentials?', w=34, h=8.0)
    a_wire(ax, [(43, 53.3), (24, 53.3), (24, 64.8), (39, 64.8)],
           label='No', lx=31, ly=55.1)
    a_wire(ax, [(CX, 49.3), (CX, 45.2)], label='Yes', lx=64.0, ly=47.2)

    a_diamond(ax, CX, 41.2, 'Default avatar?', w=32, h=8.0)
    AX = 98
    a_wire(ax, [(76, 41.2), (83.0, 41.2)], label='Yes', lx=79.5, ly=43.0)
    a_box(ax, AX, 41.2, 'Splash & Select\nAvatar', w=30, h=7.4, fs=13)
    a_wire(ax, [(AX, 37.5), (AX, 29.5), (82, 29.5)])
    a_wire(ax, [(CX, 37.2), (CX, 33.0)], label='No', lx=64.0, ly=35.1)

    a_box(ax, CX, 29.5, 'Student Dashboard', w=44, h=7.0)
    a_wire(ax, [(CX, 26.0), (CX, 22.0)])

    a_diamond(ax, CX, 18.0, 'Onboarding done?', w=32, h=8.0)
    a_wire(ax, [(44, 18.0), (22, 18.0), (22, 10.5), (CX - 22, 10.5)],
           label='No: Tutorial /\nSkip Tutorial', lx=32, ly=19.8, fs=11.6)
    a_wire(ax, [(CX, 14.0), (CX, 6.2)], label='Yes', lx=64.0, ly=10.5)
    a_end(ax, CX, 4.0)
    save(fig, 'wordomatic-act-login-onboarding.png')


# --- 4b Teacher Student Management ---
def make_4b():
    fig, ax = new()
    CX, LX, MX, RX = 60, 21, 60, 99
    a_start(ax, CX, 73.5)
    a_wire(ax, [(CX, 72.1), (CX, 67.2)])

    a_box(ax, CX, 63.5, 'Teacher Login (Email + Password)', w=48, h=7.2)
    a_wire(ax, [(CX, 59.9), (CX, 54.8)])

    a_box(ax, CX, 51.0, 'Open Student Management', w=48, h=7.2)
    a_wire(ax, [(CX, 47.4), (CX, 43.0)])

    a_diamond(ax, CX, 38.8, 'Action?', w=30, h=8.4)
    a_wire(ax, [(45, 38.8), (LX, 38.8), (LX, 30.2)], label='Add / Bulk Add', lx=33, ly=40.7)
    a_wire(ax, [(CX, 34.6), (MX, 30.2)], label='Edit', lx=64.5, ly=32.5)
    a_wire(ax, [(75, 38.8), (RX, 38.8), (RX, 30.2)], label='Delete', lx=87, ly=40.7)

    a_box(ax, LX, 26.2, 'Single / Bulk Add\n(persistStudent)', w=32, h=8.0, fs=12.6)
    a_box(ax, MX, 26.2, 'Edit / Reset PIN\n(updateStudent)', w=32, h=8.0, fs=12.6)
    a_box(ax, RX, 26.2, 'Delete Student\n(cascade delete)', w=32, h=8.0, fs=12.6)

    a_wire(ax, [(LX, 22.2), (LX, 13.5), (38, 13.5)])
    a_wire(ax, [(MX, 22.2), (MX, 17.2)])
    a_wire(ax, [(RX, 22.2), (RX, 13.5), (82, 13.5)])

    a_box(ax, CX, 13.5, 'Student List & Dashboard Updated', w=44, h=7.2)
    a_wire(ax, [(CX, 9.9), (CX, 6.0)])
    a_end(ax, CX, 4.0)
    save(fig, 'wordomatic-act-student-management.png')


# --- 4c Word Module Editing ---
def make_4c():
    fig, ax = new()
    CX, LX, RX = 60, 21, 101
    a_start(ax, CX, 74.0)
    a_wire(ax, [(CX, 72.6), (CX, 71.0)])

    a_box(ax, CX, 67.5, 'Open Word Modules', w=44, h=7.0)
    a_wire(ax, [(CX, 64.0), (CX, 62.6)])

    a_diamond(ax, CX, 58.5, 'Report deadline\npassed?', w=38, h=8.2, fs=12.6)
    a_wire(ax, [(79, 58.5), (RX, 58.5), (RX, 51.7)], label='Yes', lx=90, ly=60.4)
    a_box(ax, RX, 48.0, 'Module Grid Locked\n(Add / Edit disabled)', w=34, h=7.4, fs=11.8)
    a_wire(ax, [(118, 48.0), (119, 48.0), (119, 5.0), (62.0, 5.0)], arrow=False)

    a_wire(ax, [(CX, 54.4), (CX, 52.0)], label='No', lx=64.0, ly=53.2)
    a_box(ax, CX, 48.0, 'Select Existing or\nNext Level', w=44, h=8.0, fs=12.4)
    a_wire(ax, [(CX, 44.0), (CX, 42.6)])

    a_diamond(ax, CX, 38.5, 'Has student mastery\nor progress?', w=42, h=8.2, fs=12.2)
    a_wire(ax, [(81, 38.5), (RX, 38.5), (RX, 31.7)], label='Yes', lx=91, ly=40.4)
    a_box(ax, RX, 28.0, 'Open Editor (read-only)\n(Save hidden)', w=34, h=7.4, fs=11.8)
    a_wire(ax, [(118, 28.0), (119, 28.0), (119, 5.0), (62.0, 5.0)], arrow=False)

    a_wire(ax, [(CX, 34.4), (CX, 31.5)], label='No', lx=64.0, ly=33.2)
    a_box(ax, CX, 28.0, 'Fill 10 Words', w=40, h=7.0, fs=13.2)
    a_wire(ax, [(CX, 24.5), (CX, 23.0)])

    a_diamond(ax, CX, 18.8, 'Valid: 10 unique, <= 20 chars,\nno cross-level reuse?',
              w=44, h=8.4, fs=11.6)
    a_wire(ax, [(38, 18.8), (LX, 18.8), (LX, 13.0)], label='No', lx=31, ly=20.5)
    a_box(ax, LX, 9.5, 'Show Validation\nError', w=32, h=7.0, fs=11.2)
    a_wire(ax, [(5, 9.5), (3, 9.5), (3, 28.0), (40, 28.0)],
           label='fix', lx=11, ly=29.4, fs=11.6)

    a_wire(ax, [(82, 18.8), (RX, 18.8), (RX, 13.5)], label='Yes', lx=91, ly=20.5)
    a_box(ax, RX, 10.0, 'saveWithWords()\n(reuse rows by position)', w=34, h=7.0, fs=10.2)
    a_wire(ax, [(RX, 6.5), (RX, 9.0), (82, 9.0)])

    a_box(ax, CX, 9.0, 'Word Module Updated', w=44, h=7.0, fs=12.8)
    a_wire(ax, [(CX, 5.5), (CX, 5.0)])
    a_end(ax, CX, 3.0)
    save(fig, 'wordomatic-act-word-module.png')


# --- 4d Paragraph Module Editing ---
def make_4d():
    fig, ax = new()
    CX, LX, RX = 60, 21, 101
    a_start(ax, CX, 74.0)
    a_wire(ax, [(CX, 72.6), (CX, 71.0)])

    a_box(ax, CX, 67.5, 'Open Paragraph Modules', w=44, h=7.0)
    a_wire(ax, [(CX, 64.0), (CX, 62.6)])

    a_diamond(ax, CX, 58.5, 'Report deadline\npassed?', w=38, h=8.2, fs=12.6)
    a_wire(ax, [(79, 58.5), (RX, 58.5), (RX, 51.7)], label='Yes', lx=90, ly=60.4)
    a_box(ax, RX, 48.0, 'Module Grid Locked\n(Add / Edit disabled)', w=34, h=7.4, fs=11.8)
    a_wire(ax, [(118, 48.0), (119, 48.0), (119, 5.0), (62.0, 5.0)], arrow=False)

    a_wire(ax, [(CX, 54.4), (CX, 52.0)], label='No', lx=64.0, ly=53.2)
    a_box(ax, CX, 48.0, 'Select Existing or\nNext Level', w=44, h=8.0, fs=12.4)
    a_wire(ax, [(CX, 44.0), (CX, 42.6)])

    a_diamond(ax, CX, 38.5, 'Has student mastery\nor progress?', w=42, h=8.2, fs=12.2)
    a_wire(ax, [(81, 38.5), (RX, 38.5), (RX, 31.7)], label='Yes', lx=91, ly=40.4)
    a_box(ax, RX, 28.0, 'Open Editor (read-only)\n(Save hidden)', w=34, h=7.4, fs=11.8)
    a_wire(ax, [(118, 28.0), (119, 28.0), (119, 5.0), (62.0, 5.0)], arrow=False)

    a_wire(ax, [(CX, 34.4), (CX, 31.5)], label='No', lx=64.0, ly=33.2)
    a_box(ax, CX, 28.0, 'Enter Paragraph Content', w=42, h=7.0, fs=12.4)
    a_wire(ax, [(CX, 24.5), (CX, 23.0)])

    a_diamond(ax, CX, 18.8, 'Empty content or\nlevel 0?', w=38, h=8.2, fs=12.2)
    a_wire(ax, [(41, 18.8), (LX, 18.8), (LX, 13.0)], label='Yes', lx=32, ly=20.5)
    a_box(ax, LX, 9.5, 'Reject with\nValidation Error', w=32, h=7.0, fs=11.2)
    a_wire(ax, [(5, 9.5), (3, 9.5), (3, 28.0), (39, 28.0)],
           label='fix', lx=11, ly=29.4, fs=11.6)

    a_wire(ax, [(79, 18.8), (RX, 18.8), (RX, 13.5)], label='No', lx=90, ly=20.5)
    a_box(ax, RX, 10.0, 'saveWithContent()\n(reuse words by position)', w=34, h=7.0, fs=9.6)
    a_wire(ax, [(RX, 6.5), (RX, 9.0), (82, 9.0)])

    a_box(ax, CX, 9.0, 'Paragraph Module Updated\n(sentence stats rebuilt)', w=44, h=7.0, fs=11.8)
    a_wire(ax, [(CX, 5.5), (CX, 5.0)])
    a_end(ax, CX, 3.0)
    save(fig, 'wordomatic-act-paragraph-module.png')


# --- 4e Teacher Monitoring and Report ---
def make_4e():
    fig, ax = new()
    CX, LX, RX = 60, 26, 92
    a_start(ax, CX, 73.5)
    a_wire(ax, [(CX, 72.1), (CX, 67.8)])

    a_box(ax, CX, 64.2, 'Open Teacher Dashboard', w=44, h=7.0)
    a_wire(ax, [(CX, 60.7), (CX, 56.5)])

    a_box(ax, CX, 53.0, 'View Class Health / Live Stats (10s poll)', w=48, h=7.0, fs=10)
    a_wire(ax, [(CX, 49.5), (CX, 45.2)])

    a_diamond(ax, CX, 41.0, 'Action?', w=30, h=8.2)
    a_wire(ax, [(45, 41.0), (LX, 41.0), (LX, 29.8)], label='Inspect', lx=35, ly=42.8)
    a_wire(ax, [(75, 41.0), (RX, 41.0), (RX, 37.5)], label='Report', lx=84, ly=42.8)

    a_box(ax, LX, 26.0, 'Student Details / Drill-down', w=38, h=7.4)

    a_diamond(ax, RX, 33.4, 'Deadline passed?', w=34, h=8.2, fs=12.2)
    a_wire(ax, [(75, 33.4), (62, 33.4), (62, 26.0), (75, 26.0)],
           label='No: Set Deadline', lx=63.5, ly=35.5, fs=11.4)
    a_wire(ax, [(RX, 29.3), (RX, 24.5)], label='Yes', lx=95.5, ly=26.9)
    a_box(ax, RX, 20.8, 'Export Excel (.xlsx) or\nVerify parent_email & Send Emails', w=42, h=7.4, fs=12.2)

    a_wire(ax, [(LX, 22.3), (LX, 11.5), (CX, 11.5)], arrow=False)
    a_wire(ax, [(RX, 17.1), (RX, 11.5), (CX, 11.5)], arrow=False)
    a_wire(ax, [(CX, 11.5), (CX, 6.2)])
    a_end(ax, CX, 4.2)
    save(fig, 'wordomatic-act-monitoring-report.png')


make_4a()
make_4b()
make_4c()
make_4d()
make_4e()


# ==============================================================================
# SEQUENCE DIAGRAMS (Figures 5a–5e) — Clean lifelines, zero border collisions
# ==============================================================================
def sequence(name, actors, msgs):
    fig, ax = new(figsize=(9.9, 6.48), xlim=(0, 120), ylim=(0, 82))
    n = len(actors)
    if n == 4:
        xs = [15.0, 45.0, 75.0, 105.0]
        box_w = 24.0
    else:
        xs = [12.0, 36.0, 60.0, 84.0, 108.0]
        box_w = 21.5

    top_y, foot_y = 72.5, 4.0
    for x, label in zip(xs, actors):
        ax.add_patch(Rectangle((x - box_w / 2, top_y), box_w, 7.4,
                               facecolor='#F8FAFC', edgecolor=LINE, lw=1.15, zorder=3))
        ax.text(x, top_y + 3.7, label, ha='center', va='center',
                fontweight='bold', fontsize=12.4, fontfamily=FONT, zorder=4)
        ax.plot([x, x], [top_y, foot_y], ls='--', color='#9CA3AF', lw=1.0, zorder=1)
        ax.plot([x - 1.5, x + 1.5], [foot_y, foot_y], color=LINE, lw=1.15, zorder=2)

    y = 67.5
    span = 60.0
    step = span / max(len(msgs), 1)
    for idx, msg in enumerate(msgs, 1):
        src, dst, label = msg[:3]
        reply = msg[3] if len(msg) > 3 else False
        x1, x2 = xs[src], xs[dst]
        ls = '--' if reply else '-'
        astyle = '->' if reply else '-|>'

        if src == dst:
            loop_w = 8.0
            drop = min(2.2, step * 0.42)
            ax.plot([x1, x1 + loop_w, x1 + loop_w], [y, y, y - drop],
                    color=LINE, lw=1.15, solid_joinstyle='round', zorder=3)
            ax.add_patch(FancyArrowPatch(
                (x1 + loop_w, y - drop), (x1, y - drop),
                arrowstyle='-|>', mutation_scale=11.0, lw=1.15, color=LINE,
                shrinkA=0, shrinkB=0, zorder=3,
            ))
            lx, ly, ha = x1 + loop_w + 1.1, y - drop / 2, 'left'
        else:
            ax.add_patch(FancyArrowPatch(
                (x1, y), (x2, y),
                arrowstyle=astyle, mutation_scale=12.0, lw=1.2, linestyle=ls,
                color=LINE, shrinkA=0, shrinkB=0, zorder=3,
            ))
            lx = (x1 + x2) / 2
            ly = y + 0.95
            ha = 'center'

        wrapped = textwrap.fill(label, width=44)
        ax.text(lx, ly, wrapped, ha=ha, va='bottom' if src != dst else 'center',
                fontsize=10, fontfamily=FONT, zorder=4,
                bbox=dict(fc='white', ec='none', alpha=0.95, pad=0.3))

        badge_x = x1 + (1.4 if (src == dst or x2 > x1) else -1.4)
        ax.add_patch(Circle((badge_x, y), 1.3, facecolor=LINE, edgecolor=LINE, zorder=6))
        ax.text(badge_x, y, str(idx), ha='center', va='center', fontsize=9.9,
                color='white', fontweight='bold', fontfamily=FONT, zorder=7)
        y -= step

    save(fig, name)


sequence(
    'wordomatic-seq-login.png',
    ['Student', 'Auth\n(UserController)', 'Database', 'BadgeService'],
    [
        (0, 1, 'POST / (name, PIN)'),
        (1, 2, 'Lookup student by name'),
        (2, 1, 'user + student row', True),
        (1, 1, 'Hash::check(pin) & Auth::login()'),
        (1, 3, 'checkAllEligibleBadges() (if custom avatar)'),
        (3, 2, 'Read / write student_badges'),
        (3, 1, 'unlocked badges', True),
        (1, 0, 'Redirect Dashboard / Splash (+ flash)', True),
    ],
)

sequence(
    'wordomatic-seq-wordblast.png',
    ['Student', 'Gameplay\n(React + Audio)', 'Deepgram ASR', 'Student\nController', 'Database'],
    [
        (0, 1, 'Tap mic -> probeConnection()'),
        (1, 3, 'GET /student/deepgram-token'),
        (3, 1, 'Grant token (cached 3500s)', True),
        (1, 2, 'Open stream (wss, nova-3, en-US)'),
        (2, 1, 'Transcript events', True),
        (1, 1, 'Exact match (isWordMatch)'),
        (1, 3, 'POST /student/updateWordMastery'),
        (3, 4, 'Upsert student_word_mastery -> 204'),
        (1, 3, 'POST /student/saveWordProgress'),
        (3, 4, 'Log game_sessions, progress & badges'),
        (3, 0, 'Redirect /student/results/{id}', True),
    ],
)

sequence(
    'wordomatic-seq-storyquest.png',
    ['Student', 'Gameplay\n(React + Audio)', 'Deepgram ASR', 'Student\nController', 'Database'],
    [
        (0, 1, 'Read paragraph (one continuous pass)'),
        (1, 3, 'GET /student/deepgram-token'),
        (3, 1, 'Grant token (cached 3500s)', True),
        (1, 2, 'Open stream (wss, nova-3, en-US)'),
        (2, 1, 'Cumulative transcript', True),
        (1, 1, 'Sentence-aware isWordMatch + 5s watchdog'),
        (1, 3, 'POST /student/updateParagraphMastery -> 204'),
        (1, 3, 'POST /student/saveParagraphProgress (sentence_scores)'),
        (3, 4, 'Log game_sessions, progress & badges'),
        (3, 0, 'Redirect /student/results/{id}', True),
    ],
)

sequence(
    'wordomatic-seq-module-management.png',
    ['Teacher', 'Teacher\nController', 'Module Model\n(Word / Paragraph)', 'Database'],
    [
        (0, 1, 'PUT /teacher/{word|paragraph}Modules'),
        (1, 1, 'Check cutoff, rules & has_progress lock'),
        (1, 2, 'saveWithWords() / saveWithContent()'),
        (2, 3, 'Upsert module; reuse/update words by position'),
        (3, 2, 'done', True),
        (2, 1, 'saved', True),
        (1, 0, 'Redirect back (module list updated)', True),
    ],
)

sequence(
    'wordomatic-seq-report.png',
    ['Teacher', 'Report\nController', 'ReportService /\nReportsExport', 'Database', 'Mailer\n(Gmail SMTP)'],
    [
        (0, 1, 'GET /teacher/reports/export'),
        (1, 2, 'Verify deadline & exportStudents()'),
        (2, 3, 'curriculumForUsers() + SELECT mastery'),
        (3, 2, 'curriculum rows', True),
        (2, 0, 'Download class-report.xlsx', True),
        (0, 1, 'POST /teacher/reports/send-emails'),
        (1, 2, 'Check deadline, parent_email & build payloads'),
        (1, 4, 'Mail::queue() (sync) -> StudentReportMail'),
        (1, 3, 'Update students.report_sent_at'),
        (1, 0, 'Redirect /teacher/reports/thank-you', True),
    ],
)


# ==============================================================================
# DEPLOYMENT DIAGRAM (Figure 7) — Vercel sin1 + TiDB Singapore + Caddyfile paths
# ==============================================================================
def make_deployment():
    fig, ax = new()

    # Client Device (Left)
    ax.add_patch(FancyBboxPatch(
        (3, 22), 40, 38, boxstyle='round,pad=0.0,rounding_size=1.2',
        lw=1.25, edgecolor=LINE, facecolor=FILL_CONTAINER, zorder=2,
    ))
    ax.text(23, 57.0, 'Client Device', ha='center', va='center',
            fontsize=10, fontfamily=FONT, fontweight='bold', zorder=4)
    ax.add_patch(FancyBboxPatch(
        (7, 41), 32, 11.5, boxstyle='round,pad=0.0,rounding_size=0.9',
        lw=1.05, edgecolor=LINE, facecolor=FILL_BOX, zorder=3,
    ))
    ax.text(23, 46.75, 'Browser\n(React 18 + Inertia v2)', ha='center', va='center',
            fontsize=10.7, fontfamily=FONT, zorder=4)
    ax.add_patch(FancyBboxPatch(
        (7, 25.5), 32, 11.5, boxstyle='round,pad=0.0,rounding_size=0.9',
        lw=1.05, edgecolor=LINE, facecolor=FILL_BOX, zorder=3,
    ))
    ax.text(23, 31.25, 'Microphone + RNNoise WASM\n+ AudioGate (16 kHz PCM)', ha='center', va='center',
            fontsize=10.1, fontfamily=FONT, zorder=4)

    # Vercel Container sin1 (Right)
    ax.add_patch(FancyBboxPatch(
        (72, 22), 45, 38, boxstyle='round,pad=0.0,rounding_size=1.2',
        lw=1.25, edgecolor=LINE, facecolor=FILL_CONTAINER, zorder=2,
    ))
    ax.text(94.5, 57.0, 'Vercel Container (sin1)', ha='center', va='center',
            fontsize=10, fontfamily=FONT, fontweight='bold', zorder=4)
    ax.add_patch(FancyBboxPatch(
        (75.5, 45.5), 38, 7.8, boxstyle='round,pad=0.0,rounding_size=0.9',
        lw=1.05, edgecolor=LINE, facecolor=FILL_BOX, zorder=3,
    ))
    ax.text(94.5, 49.4, 'Caddy (immutable /build/*, "/Sound Effects/*",\n/rnnoise/*, /pcm-processor.js)',
            ha='center', va='center', fontsize=9.1, fontfamily=FONT, zorder=4)
    ax.add_patch(FancyBboxPatch(
        (75.5, 34.3), 38, 8.8, boxstyle='round,pad=0.0,rounding_size=0.9',
        lw=1.05, edgecolor=LINE, facecolor=FILL_BOX, zorder=3,
    ))
    ax.text(94.5, 38.7, 'FrankenPHP 1 (PHP 8.4, num_threads=8)\nLaravel 13 + Inertia',
            ha='center', va='center', fontsize=9.9, fontfamily=FONT, zorder=4)
    ax.add_patch(FancyBboxPatch(
        (75.5, 24.8), 38, 7.2, boxstyle='round,pad=0.0,rounding_size=0.9',
        lw=1.05, edgecolor=LINE, facecolor=FILL_BOX, zorder=3,
    ))
    ax.text(94.5, 28.4, 'Vite Build Assets (/public/build)',
            ha='center', va='center', fontsize=9.9, fontfamily=FONT, zorder=4)

    # Parent Email Top-Right
    ax.add_patch(FancyBboxPatch(
        (74.5, 67.5), 40, 7.2, boxstyle='round,pad=0.0,rounding_size=0.9',
        lw=1.1, edgecolor=LINE, facecolor='#F8FAFC', zorder=3,
    ))
    ax.text(94.5, 71.1, 'Parent Email (Gmail SMTP :587)', ha='center', va='center',
            fontsize=10.7, fontfamily=FONT, zorder=4)

    # Deepgram ASR Bottom-Left
    ax.add_patch(FancyBboxPatch(
        (3, 3.5), 40, 8.5, boxstyle='round,pad=0.0,rounding_size=0.9',
        lw=1.1, edgecolor=LINE, facecolor='#F8FAFC', zorder=3,
    ))
    ax.text(23, 7.75, 'Deepgram ASR\n(api.au.deepgram.com)', ha='center', va='center',
            fontsize=10.6, fontfamily=FONT, zorder=4)

    # TiDB Cloud Singapore Bottom-Right
    ax.add_patch(FancyBboxPatch(
        (72, 3.5), 45, 8.5, boxstyle='round,pad=0.0,rounding_size=0.9',
        lw=1.1, edgecolor=LINE, facecolor='#F8FAFC', zorder=3,
    ))
    ax.text(94.5, 7.75, 'TiDB Cloud MySQL (Singapore)\nManaged Database', ha='center', va='center',
            fontsize=10.6, fontfamily=FONT, zorder=4)

    # Connectors
    ax.add_patch(FancyArrowPatch((43, 44.5), (72, 44.5), arrowstyle='-|>',
                                 mutation_scale=13, lw=1.25, color=LINE, shrinkA=0, shrinkB=0, zorder=3))
    ax.text(57.5, 46.8, 'HTTPS (Inertia / Deepgram Token)', ha='center', va='center',
            fontsize=9.6, fontfamily=FONT, zorder=4)

    ax.add_patch(FancyArrowPatch((72, 37.5), (43, 37.5), arrowstyle='-|>',
                                 mutation_scale=12, lw=1.2, linestyle='--', color=LINE, shrinkA=0, shrinkB=0, zorder=3))
    ax.text(57.5, 35.0, 'HTML / JSON', ha='center', va='center',
            fontsize=9.6, fontfamily=FONT, zorder=4)

    ax.add_patch(FancyArrowPatch((23, 22), (23, 12.0), arrowstyle='-|>',
                                 mutation_scale=13, lw=1.25, color=LINE, shrinkA=0, shrinkB=0, zorder=3))
    ax.text(24.5, 17.0, 'WebSocket (wss)\nnova-3, en-US', ha='left', va='center',
            fontsize=9.8, fontfamily=FONT, zorder=4)

    ax.add_patch(FancyArrowPatch((94.5, 22), (94.5, 12.0), arrowstyle='-|>',
                                 mutation_scale=13, lw=1.25, color=LINE, shrinkA=0, shrinkB=0, zorder=3))
    ax.text(96.0, 17.0, 'SSL / TLS\n(isrgrootx1.pem)', ha='left', va='center',
            fontsize=9.8, fontfamily=FONT, zorder=4)

    ax.add_patch(FancyArrowPatch((94.5, 60), (94.5, 67.5), arrowstyle='-|>',
                                 mutation_scale=13, lw=1.25, color=LINE, shrinkA=0, shrinkB=0, zorder=3))
    ax.text(96.0, 63.75, 'SMTP / TLS\nMail::queue() (sync)', ha='left', va='center',
            fontsize=9.8, fontfamily=FONT, zorder=4)

    save(fig, 'wordomatic-deployment.png')


make_deployment()
print('ALL DONE')
