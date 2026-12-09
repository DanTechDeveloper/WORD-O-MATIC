import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch, Polygon, Circle
from matplotlib.lines import Line2D

# Student Gameplay Activity Diagram (Portrait ratio, zero baked-in duplicate title)
FONT = 'Liberation Serif'
plt.rcParams['font.family'] = FONT
plt.rcParams['font.serif'] = [FONT, 'DejaVu Serif']

fig, ax = plt.subplots(figsize=(6.66, 9.54))
ax.set_xlim(0, 100)
ax.set_ylim(0, 148)
ax.axis('off')
ax.set_facecolor('white')
fig.patch.set_facecolor('white')

LINE = '#1F2937'
FILL_DECISION = '#F8FAFC'
BOX_W, BOX_H = 44, 6.4
DIAM_W, DIAM_H = 31, 7.6


def box(x, y, text, w=BOX_W, h=BOX_H, fs=10.3):
    rect = FancyBboxPatch(
        (x - w / 2, y - h / 2), w, h,
        boxstyle='round,pad=0.0,rounding_size=1.3',
        linewidth=1.15, edgecolor=LINE, facecolor='white', zorder=3,
    )
    ax.add_patch(rect)
    ax.text(x, y, text, ha='center', va='center', fontsize=fs, fontfamily=FONT, zorder=4)


def diamond(x, y, text, w=DIAM_W, h=DIAM_H, fs=9.9):
    pts = [[x, y + h / 2], [x + w / 2, y], [x, y - h / 2], [x - w / 2, y]]
    ax.add_patch(Polygon(pts, closed=True, linewidth=1.15, edgecolor=LINE,
                         facecolor=FILL_DECISION, zorder=3))
    ax.text(x, y, text, ha='center', va='center', fontsize=fs, fontfamily=FONT, zorder=4)


def start(x, y, r=1.6):
    ax.add_patch(Circle((x, y), r, facecolor='black', edgecolor='black', zorder=5))


def end(x, y, r=1.45):
    ax.add_patch(Circle((x, y), r + 0.65, facecolor='white', edgecolor='black', linewidth=1.2, zorder=4))
    ax.add_patch(Circle((x, y), r, facecolor='black', edgecolor='black', zorder=5))


def ortho_arrow(pts, label=None, lx=None, ly=None, fs=9.4, arrow=True):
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
    'start': 144.0,
    'login': 135.5,
    'valid': 124.8,
    'onboard': 114.0,
    'avatar': 114.0,
    'dash': 103.0,
    'select': 92.8,
    'prep': 82.6,
    'speak': 72.0,
    'match': 60.5,
    'needs': 49.5,
    'correct': 49.5,
    'merge': 42.0,
    'more': 33.5,
    'scored': 22.5,
    'practice': 22.5,
    'result': 11.5,
    'end': 3.5,
}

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
AX = 84.5
ortho_arrow(
    [(CX + DIAM_W / 2, Y['onboard']), (AX - 12.5, Y['onboard'])],
    label='Yes', lx=68.5, ly=Y['onboard'] + 1.8,
)
box(AX, Y['avatar'], 'Splash & Select\nCustom Avatar', w=25, h=BOX_H, fs=9.5)
ortho_arrow([(AX, Y['avatar'] - BOX_H / 2), (AX, Y['dash']), (CX + BOX_W / 2, Y['dash'])])
ortho_arrow(
    [(CX, Y['onboard'] - DIAM_H / 2), (CX, Y['dash'] + BOX_H / 2)],
    label='No', lx=CX + 4.0, ly=(Y['onboard'] + Y['dash']) / 2,
)

box(CX, Y['dash'], 'Student Dashboard (Complete / Skip Tutorial)')
ortho_arrow([(CX, Y['dash'] - BOX_H / 2), (CX, Y['select'] + BOX_H / 2)])

box(CX, Y['select'], 'Select Unlocked Level & Mode\n(Word Blast / Story Quest)')
ortho_arrow([(CX, Y['select'] - BOX_H / 2), (CX, Y['prep'] + BOX_H / 2)])

box(CX, Y['prep'], 'Probe Connection, Mic Permission & 3-2-1 Countdown', w=48, fs=9.3)
ortho_arrow([(CX, Y['prep'] - BOX_H / 2), (CX, Y['speak'] + BOX_H / 2)])

box(CX, Y['speak'], 'Speak (60s or Untimed Tutorial; Pausable)\nRNNoise + AudioGate -> Deepgram ASR (nova-3)', w=48)
ortho_arrow([(CX, Y['speak'] - BOX_H / 2), (CX, Y['match'] + DIAM_H / 2)])

diamond(CX, Y['match'], 'Exact match\n(isWordMatch)?')
LX, RX = 22.0, 78.0
ortho_arrow(
    [(CX - DIAM_W / 2, Y['match']), (LX, Y['match']), (LX, Y['needs'] + BOX_H / 2)],
    label='No / 5s silence', lx=28.0, ly=Y['match'] + 2.0,
)
box(LX, Y['needs'], 'POST training (+failed_attempts)\n(Needs Attention if >= 3)', w=32, h=BOX_H, fs=9.3)
ortho_arrow([(LX, Y['needs'] - BOX_H / 2), (LX, Y['merge']), (CX, Y['merge'])], arrow=False)

ortho_arrow(
    [(CX + DIAM_W / 2, Y['match']), (RX, Y['match']), (RX, Y['correct'] + BOX_H / 2)],
    label='Yes', lx=71.5, ly=Y['match'] + 2.0,
)
box(RX, Y['correct'], 'POST mastered (sticky)\n(Recovered if failed >= 3)', w=32, h=BOX_H, fs=9.3)
ortho_arrow([(RX, Y['correct'] - BOX_H / 2), (RX, Y['merge']), (CX, Y['merge'])], arrow=False)

ortho_arrow([(CX, Y['merge']), (CX, Y['more'] + DIAM_H / 2)])

diamond(CX, Y['more'], 'Round finished /\ntime up?')
ortho_arrow(
    [(CX - DIAM_W / 2, Y['more']), (3.0, Y['more']), (3.0, Y['speak']), (CX - 24.0, Y['speak'])],
    label='No\n(continue)', lx=11.0, ly=72.0,
)
ortho_arrow(
    [(CX, Y['more'] - DIAM_H / 2), (CX, Y['scored'] + DIAM_H / 2)],
    label='Yes', lx=CX + 4.0, ly=(Y['more'] + Y['scored']) / 2,
)

# Scored vs Tutorial/Post-Deadline Practice
diamond(CX, Y['scored'], 'Tutorial or\npast deadline?')
ortho_arrow(
    [(CX - DIAM_W / 2, Y['scored']), (LX, Y['scored']), (LX, Y['result'] + 1.0), (CX - BOX_W / 2, Y['result'] + 1.0)],
    label='Yes (unlock status only;\nno score/badges)', lx=22.0, ly=Y['scored'] + 3.2,
)
ortho_arrow(
    [(CX + DIAM_W / 2, Y['scored']), (RX + 1.0, Y['scored'])],
    label='No', lx=70.0, ly=Y['scored'] + 1.8,
)
box(83.5, Y['practice'], 'Log GameSession, Best Score,\nPoints & Badges', w=29, h=BOX_H, fs=9.3)
ortho_arrow([(83.5, Y['practice'] - BOX_H / 2), (83.5, Y['result']), (CX + BOX_W / 2, Y['result'])])

box(CX, Y['result'], 'View GameResults & Teacher Monitoring')
ortho_arrow([(CX, Y['result'] - BOX_H / 2), (CX, Y['end'] + 2.15)])

end(CX, Y['end'])

out = '/opt/lampp/htdocs/WordOMatic/my-app/docs/wordomatic-student-gameplay-activity-diagram.png'
plt.tight_layout(pad=0.35)
plt.savefig(out, dpi=250, bbox_inches='tight', facecolor='white')
plt.close(fig)
print('saved', out)
