import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch, Polygon, Circle
from matplotlib.lines import Line2D

# Figure 4 — Portrait ratio matching Monsalve_Dan-Manuscript.docx extent (5.687in x 8.022in)
FONT = 'Liberation Serif'
plt.rcParams['font.family'] = FONT
plt.rcParams['font.serif'] = [FONT, 'DejaVu Serif']

fig, ax = plt.subplots(figsize=(7.0, 9.87))
ax.set_xlim(0, 100)
ax.set_ylim(0, 141)
ax.axis('off')
ax.set_facecolor('white')
fig.patch.set_facecolor('white')

LINE = '#1F2937'
FILL_DECISION = '#F8FAFC'
BOX_W, BOX_H = 42, 6.4
DIAM_W, DIAM_H = 30, 7.2


def box(x, y, text, w=BOX_W, h=BOX_H, fs=9.2):
    rect = FancyBboxPatch((x - w / 2, y - h / 2), w, h,
                          boxstyle="round,pad=0.0,rounding_size=1.3",
                          linewidth=1.15, edgecolor=LINE, facecolor='white', zorder=3)
    ax.add_patch(rect)
    ax.text(x, y, text, ha='center', va='center', fontsize=fs, fontfamily=FONT, zorder=4)


def diamond(x, y, text, w=DIAM_W, h=DIAM_H, fs=8.8):
    pts = [[x, y + h / 2], [x + w / 2, y], [x, y - h / 2], [x - w / 2, y]]
    ax.add_patch(Polygon(pts, closed=True, linewidth=1.15, edgecolor=LINE, facecolor=FILL_DECISION, zorder=3))
    ax.text(x, y, text, ha='center', va='center', fontsize=fs, fontfamily=FONT, zorder=4)


def start(x, y, r=1.6):
    ax.add_patch(Circle((x, y), r, facecolor='black', edgecolor='black', zorder=5))


def end(x, y, r=1.45):
    ax.add_patch(Circle((x, y), r + 0.65, facecolor='white', edgecolor='black', linewidth=1.2, zorder=4))
    ax.add_patch(Circle((x, y), r, facecolor='black', edgecolor='black', zorder=5))


def ortho_arrow(pts, label=None, lx=None, ly=None, fs=8.3, arrow=True):
    xs = [p[0] for p in pts]
    ys = [p[1] for p in pts]
    if not arrow:
        ax.add_line(Line2D(xs, ys, color=LINE, lw=1.2, solid_joinstyle='round', zorder=2))
    else:
        if len(pts) > 2:
            ax.add_line(Line2D(xs[:-1], ys[:-1], color=LINE, lw=1.2, solid_joinstyle='round', zorder=2))
        ax.add_patch(FancyArrowPatch(
            pts[-2], pts[-1],
            arrowstyle='-|>', mutation_scale=12, lw=1.2, color=LINE,
            shrinkA=0, shrinkB=0, zorder=2,
        ))
    if label:
        tx = lx if lx is not None else (pts[0][0] + pts[-1][0]) / 2
        ty = ly if ly is not None else (pts[0][1] + pts[-1][1]) / 2
        ax.text(tx, ty, label, fontsize=fs, fontfamily=FONT, ha='center', va='center', zorder=5,
                bbox=dict(boxstyle='round,pad=0.2', fc='white', ec='none', alpha=0.95))


CX = 50
Y = {
    'start': 135.5,
    'login': 127.0,
    'valid': 116.5,
    'onboard': 106.0,
    'avatar': 106.0,
    'dash': 95.5,
    'select': 85.5,
    'round': 75.5,
    'speak': 65.5,
    'match': 54.5,
    'needs': 44.5,
    'correct': 44.5,
    'merge': 37.0,
    'more': 28.5,
    'save': 18.0,
    'result': 8.8,
    'end': 2.2,
}

ax.text(50, 139.2, 'Figure 4. Student Gameplay Activity Diagram',
        ha='center', va='center', fontsize=13.2, fontfamily=FONT, fontweight='bold')

# Start -> Login
start(CX, Y['start'])
ortho_arrow([(CX, Y['start'] - 1.6), (CX, Y['login'] + BOX_H / 2)])

box(CX, Y['login'], 'Enter Name + 4-digit PIN')
ortho_arrow([(CX, Y['login'] - BOX_H / 2), (CX, Y['valid'] + DIAM_H / 2)])

diamond(CX, Y['valid'], 'Valid\ncredentials?')
ortho_arrow(
    [(CX - DIAM_W / 2, Y['valid']), (14, Y['valid']), (14, Y['login']), (CX - BOX_W / 2, Y['login'])],
    label='No', lx=22, ly=Y['valid'] + 1.8,
)
ortho_arrow(
    [(CX, Y['valid'] - DIAM_H / 2), (CX, Y['onboard'] + DIAM_H / 2)],
    label='Yes', lx=CX + 4.2, ly=(Y['valid'] + Y['onboard']) / 2,
)

diamond(CX, Y['onboard'], 'Default\navatar?')
AX = 84
ortho_arrow(
    [(CX + DIAM_W / 2, Y['onboard']), (AX - 12.5, Y['onboard'])],
    label='Yes', lx=68.2, ly=Y['onboard'] + 1.8,
)
box(AX, Y['avatar'], 'Select Avatar\n(Onboarding)', w=25, h=BOX_H, fs=8.5)
ortho_arrow([(AX, Y['avatar'] - BOX_H / 2), (AX, Y['dash']), (CX + BOX_W / 2, Y['dash'])])
ortho_arrow(
    [(CX, Y['onboard'] - DIAM_H / 2), (CX, Y['dash'] + BOX_H / 2)],
    label='No', lx=CX + 4.0, ly=(Y['onboard'] + Y['dash']) / 2,
)

box(CX, Y['dash'], 'Student Dashboard')
ortho_arrow([(CX, Y['dash'] - BOX_H / 2), (CX, Y['select'] + BOX_H / 2)])

box(CX, Y['select'], 'Select Level & Mode\n(Word Blast / Story Quest)')
ortho_arrow([(CX, Y['select'] - BOX_H / 2), (CX, Y['round'] + BOX_H / 2)])

box(CX, Y['round'], 'Start 60-second Round')
ortho_arrow([(CX, Y['round'] - BOX_H / 2), (CX, Y['speak'] + BOX_H / 2)])

box(CX, Y['speak'], 'Student Speaks;\nDeepgram ASR Transcribes')
ortho_arrow([(CX, Y['speak'] - BOX_H / 2), (CX, Y['match'] + DIAM_H / 2)])

diamond(CX, Y['match'], 'Exact\nmatch?')
LX, RX = 22.5, 77.5
ortho_arrow(
    [(CX - DIAM_W / 2, Y['match']), (LX, Y['match']), (LX, Y['needs'] + BOX_H / 2)],
    label='No', lx=28.5, ly=Y['match'] + 1.8,
)
box(LX, Y['needs'], 'Mark Needs Attention\n(Recoverable later)', w=30, h=BOX_H, fs=8.3)
ortho_arrow([(LX, Y['needs'] - BOX_H / 2), (LX, Y['merge']), (CX, Y['merge'])], arrow=False)

ortho_arrow(
    [(CX + DIAM_W / 2, Y['match']), (RX, Y['match']), (RX, Y['correct'] + BOX_H / 2)],
    label='Yes', lx=71.5, ly=Y['match'] + 1.8,
)
box(RX, Y['correct'], 'Mark Correct;\nUpdate Word Mastery', w=30, h=BOX_H, fs=8.3)
ortho_arrow([(RX, Y['correct'] - BOX_H / 2), (RX, Y['merge']), (CX, Y['merge'])], arrow=False)

# Single merged stem entering top of More decision
ortho_arrow([(CX, Y['merge']), (CX, Y['more'] + DIAM_H / 2)])

diamond(CX, Y['more'], 'Time up /\nround complete?')
# Left side exclusively for No (next word) loop — clean outer rail x=3.5 clear of Needs Attention (x=7.5)
ortho_arrow(
    [(CX - DIAM_W / 2, Y['more']), (3.5, Y['more']), (3.5, Y['speak']), (CX - BOX_W / 2, Y['speak'])],
    label='No\n(next word)', lx=11.0, ly=68.5,
)
ortho_arrow(
    [(CX, Y['more'] - DIAM_H / 2), (CX, Y['save'] + BOX_H / 2)],
    label='Yes', lx=CX + 4.2, ly=(Y['more'] + Y['save']) / 2,
)

box(CX, Y['save'], 'Save Best Score & Mastery\n(no overwrite on lower score)')
ortho_arrow([(CX, Y['save'] - BOX_H / 2), (CX, Y['result'] + BOX_H / 2)])

box(CX, Y['result'], 'View Results;\nTeacher Dashboard Monitoring')
ortho_arrow([(CX, Y['result'] - BOX_H / 2), (CX, Y['end'] + 2.15)])

end(CX, Y['end'])

out = '/opt/lampp/htdocs/WordOMatic/my-app/docs/wordomatic-student-gameplay-activity-diagram.png'
plt.tight_layout(pad=0.35)
plt.savefig(out, dpi=250, bbox_inches='tight', facecolor='white')
plt.close(fig)
print('saved', out)
