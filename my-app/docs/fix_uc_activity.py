import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch, Circle, Rectangle, Wedge
import numpy as np
import pathlib

OUT = pathlib.Path('/opt/lampp/htdocs/WordOMatic/my-app/docs')
FONT = 'Liberation Serif'
plt.rcParams['font.family'] = FONT
plt.rcParams['font.serif'] = [FONT, 'DejaVu Serif']

LINE = '#1F2937'


def fig_canvas(figsize=(8.55, 5.58), xlim=(0, 100), ylim=(0, 100)):
    f, ax = plt.subplots(figsize=figsize)
    ax.set_xlim(*xlim)
    ax.set_ylim(*ylim)
    ax.axis('off')
    f.patch.set_facecolor('white')
    ax.set_facecolor('white')
    return f, ax


def save(f, name):
    f.tight_layout(pad=0.35)
    f.savefig(OUT / name, dpi=250, bbox_inches='tight', facecolor='white')
    plt.close(f)
    print('saved', name)


# ---------- Figure 1: Agile Methodology (6 phases matching Ch I & Ch III) ----------
def make_agile():
    f, ax = fig_canvas(figsize=(6.48, 6.12), xlim=(0, 100), ylim=(0, 100))
    cx, cy = 50, 51
    r_out, r_in = 36, 21.5
    phases = [
        (90, 30, '2. Analysis\n& Design', '#2563EB'),
        (30, -30, '3. Implementation', '#1D4ED8'),
        (-30, -90, '4. Testing', '#1E40AF'),
        (-90, -150, '5. Deployment', '#1E3A8A'),
        (-150, -210, '6. Evaluation\n& Review', '#172554'),
        (-210, -270, '1. Planning', '#3B82F6'),
    ]
    # Draw clean 6-sector ring with small gaps
    gap = 2.5
    for a1, a2, label, color in phases:
        # Matplotlib Wedge takes theta1 < theta2 counter-clockwise
        t1, t2 = a2 + gap, a1 - gap
        w = Wedge((cx, cy), r_out, t1, t2, width=r_out - r_in,
                  facecolor=color, edgecolor='white', linewidth=2.0, zorder=2)
        ax.add_patch(w)
        mid = np.deg2rad((a1 + a2) / 2)
        rm = (r_out + r_in) / 2
        tx, ty = cx + rm * np.cos(mid), cy + rm * np.sin(mid)
        ax.text(tx, ty, label, ha='center', va='center', color='white',
                fontsize=12.6, fontweight='bold', fontfamily=FONT, zorder=4)

        # Clockwise progression arrow at outer rim gap
        ang_end = np.deg2rad(a2 + gap + 1.5)
        ang_next = np.deg2rad(a2 - gap - 1.5)
        r_arr = r_out + 3.2
        ax.add_patch(FancyArrowPatch(
            (cx + r_arr * np.cos(ang_end), cy + r_arr * np.sin(ang_end)),
            (cx + r_arr * np.cos(ang_next), cy + r_arr * np.sin(ang_next)),
            connectionstyle='arc3,rad=-0.12',
            arrowstyle='-|>', mutation_scale=12, lw=1.4, color='#EA580C', zorder=5,
        ))

    # Inner gear/cycle hub
    ax.add_patch(Circle((cx, cy), r_in - 2.2, facecolor='#FFF7ED',
                        edgecolor='#EA580C', linewidth=2.0, zorder=3))
    ax.text(cx, cy + 2.2, 'AGILE', ha='center', va='center',
            fontsize=19, fontweight='bold', color='#1E293B', fontfamily=FONT, zorder=5)
    ax.text(cx, cy - 4.0, 'Iterative Cycle', ha='center', va='center',
            fontsize=13.8, style='italic', color='#475569', fontfamily=FONT, zorder=5)

    # Bottom entry/exit arrows showing iterative feedback -> release
    ax.add_patch(FancyArrowPatch((8, 12), (26, 12), arrowstyle='-|>',
                                 mutation_scale=13, lw=2.0, color='#2563EB', zorder=4))
    ax.text(17, 7.8, 'Requirements', ha='center', va='center',
            fontsize=12.6, fontweight='bold', color='#1E293B', fontfamily=FONT)
    ax.add_patch(FancyArrowPatch((74, 12), (92, 12), arrowstyle='-|>',
                                 mutation_scale=13, lw=2.0, color='#1E3A8A', zorder=4))
    ax.text(83, 7.8, 'Release', ha='center', va='center',
            fontsize=12.6, fontweight='bold', color='#1E293B', fontfamily=FONT)

    save(f, 'wordomatic-agile-methodology.png')


# ---------- USE CASE DIAGRAMS (Figures 2a, 2b, 2c) ----------
def actor(ax, x, y, label):
    ax.add_patch(Circle((x, y + 5.2), 2.8, facecolor='#E5E7EB', edgecolor=LINE, lw=1.2, zorder=3))
    ax.plot([x, x], [y + 2.4, y - 3.2], color=LINE, lw=1.2, zorder=3)
    ax.plot([x - 3.2, x + 3.2], [y + 0.5, y + 0.5], color=LINE, lw=1.2, zorder=3)
    ax.plot([x, x - 3.2], [y - 3.2, y - 6.8], color=LINE, lw=1.2, zorder=3)
    ax.plot([x, x + 3.2], [y - 3.2, y - 6.8], color=LINE, lw=1.2, zorder=3)
    ax.text(x, y - 8.5, label, ha='center', va='top', fontsize=14,
            fontweight='bold', fontfamily=FONT, zorder=4)


def oval(ax, cx, y, w, h, label, fs=14.5):
    ax.add_patch(FancyBboxPatch(
        (cx - w / 2, y - h / 2), w, h,
        boxstyle=f'round,pad=0.0,rounding_size={h / 2}',
        linewidth=1.1, edgecolor=LINE, facecolor='#F3F4F6', zorder=3,
    ))
    ax.text(cx, y, label, ha='center', va='center', fontsize=fs, fontfamily=FONT, zorder=4)


def make_use_case(filename, actors_specs, box_x=36, box_w=60, box_y=6, box_h=88):
    f, ax = fig_canvas(figsize=(8.82, 5.76), xlim=(0, 100), ylim=(0, 100))
    ax.add_patch(Rectangle((box_x, box_y), box_w, box_h, fill=False,
                           edgecolor=LINE, lw=1.3, zorder=2))
    ax.text(box_x + box_w / 2, box_y + box_h - 4.8, 'WORD-O-MATIC',
            ha='center', va='center', fontsize=15.5, fontweight='bold',
            fontfamily=FONT, zorder=4)

    pill_cx = box_x + box_w / 2
    pill_w = box_w - 8.0
    for ax_x, ax_y, actor_name, cases in actors_specs:
        actor(ax, ax_x, ax_y, actor_name)
        pill_h = 8.4 if len(cases) <= 6 else 7.4
        for y, label in cases:
            ax.add_patch(FancyArrowPatch(
                (ax_x + 3.6, ax_y + 0.5),
                (pill_cx - pill_w / 2, y),
                arrowstyle='-', lw=1.0, color=LINE, zorder=1,
            ))
            oval(ax, pill_cx, y, pill_w, pill_h, label, fs=14)

    save(f, filename)


make_agile()

# Figure 2a: Overview / Actors
make_use_case(
    'wordomatic-uc-overview.png',
    [
        (17, 71, 'Student', [
            (80.0, 'Log In (Name + 4-digit PIN)'),
            (69.5, 'Onboarding & Tutorial (Complete / Skip)'),
            (59.0, 'Play Word Blast & Story Quest'),
            (48.5, 'View Results, Badges & Leaderboard'),
        ]),
        (17, 29, 'Teacher', [
            (37.5, 'Register / Log In (Email + Password)'),
            (27.0, 'Manage Students & Modules'),
            (16.5, 'View Dashboard, Live Stats & Reports'),
        ]),
    ],
    box_x=35, box_w=61, box_y=9, box_h=86,
)

# Figure 2b: Student Use Cases
make_use_case(
    'wordomatic-uc-student.png',
    [
        (17, 50, 'Student', [
            (80.0, 'Log In (Name + 4-digit PIN)'),
            (67.5, 'Select Avatar & Complete / Skip Tutorial'),
            (55.0, 'Play Word Blast (Read Mode)'),
            (42.5, 'Play Story Quest (Speak Mode)'),
            (30.0, 'Pause / Resume Live Round'),
            (17.5, 'View Results, Badges & Leaderboard'),
        ]),
    ],
    box_x=35, box_w=61, box_y=9, box_h=86,
)

# Figure 2c: Teacher Use Cases
make_use_case(
    'wordomatic-uc-teacher.png',
    [
        (17, 50, 'Teacher', [
            (80.0, 'Register, Log In (Email + Password) & Reset Password'),
            (67.5, 'Add / Bulk-Add / Edit / Delete Students & Reset PIN'),
            (55.0, 'Edit Word & Paragraph Modules (Locked if Played)'),
            (42.5, 'View Dashboard, Live Stats, Leaderboards & Badges'),
            (30.0, 'Set Deadline, Export Excel & Email Parent Reports'),
            (17.5, 'Manage Settings (Sender Email & Password)'),
        ]),
    ],
    box_x=35, box_w=61, box_y=9, box_h=86,
)
print('ALL DONE')
