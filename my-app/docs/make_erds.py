import re
import pathlib
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Circle, Rectangle
from matplotlib.lines import Line2D

SQL = pathlib.Path('/opt/lampp/htdocs/WordOMatic/my-app/docs/word-o-matic.sql').read_text()
OUTDIR = pathlib.Path('/opt/lampp/htdocs/WordOMatic/my-app/docs')

# ---- parse DDL schema (SSOT from word-o-matic.sql) ----
blocks = re.findall(r'CREATE TABLE `(\w+)` \((.*?)\n\) ENGINE', SQL, re.S)
SCHEMA = {}
for name, body in blocks:
    cols = []
    for line in body.splitlines():
        m = re.match(r'\s*`(\w+)`\s+([a-zA-Z]+(?:\([^)]*\))?(?:\s+UNSIGNED)?)', line)
        if m:
            typ = m.group(2).strip()
            typ = re.sub(r'\s+UNSIGNED$', '', typ)
            cols.append((m.group(1), typ))
    SCHEMA[name] = cols

PK = {t: 'id' for t in SCHEMA}
PK.update({'cache': 'key', 'cache_locks': 'key'})

FONT = 'Liberation Serif'
plt.rcParams['font.family'] = FONT
plt.rcParams['font.serif'] = [FONT, 'DejaVu Serif']

BLUE = '#2F5597'
GREY = '#6B7280'
EDGE_SOLID = '#1F2937'
EDGE_LOGICAL = '#4F46E5'

BOX_W = 30.5


def short_type(t):
    t = t.split('(')[0]
    return {
        'bigint': 'bigint',
        'int': 'int',
        'smallint': 'smallint',
        'tinyint': 'bool',
        'varchar': 'varchar',
        'decimal': 'decimal',
        'timestamp': 'stamp',
        'enum': 'enum',
        'text': 'text',
        'mediumtext': 'text',
        'longtext': 'json',
    }.get(t, t)


def draw_crows_foot(ax, bx, y, out_dir, card, color, lw, tick_h=0.8):
    """
    Draw IE Crow's Foot cardinality marker cleanly along a horizontal box wall stub.
    out_dir: +1 if wire exits rightward from bx, -1 if leftward.
    card: '1' (||), '0..1' (o|), '0..N' (o<)
    """
    d = out_dir
    z = 5
    if card == '1':
        for dist in (0.7, 1.35):
            ax.plot([bx + d * dist, bx + d * dist], [y - tick_h, y + tick_h],
                    color=color, lw=lw, solid_capstyle='round', zorder=z)
    elif card == '0..1':
        ax.plot([bx + d * 0.7, bx + d * 0.7], [y - tick_h, y + tick_h],
                color=color, lw=lw, solid_capstyle='round', zorder=z)
        ax.add_patch(Circle((bx + d * 1.8, y), 0.48, facecolor='white',
                            edgecolor=color, lw=lw, zorder=z + 1))
    elif card == '0..N':
        prong_x = bx + d * 1.5
        ax.plot([prong_x, bx], [y, y + 0.85], color=color, lw=lw, solid_capstyle='round', zorder=z)
        ax.plot([prong_x, bx], [y, y - 0.85], color=color, lw=lw, solid_capstyle='round', zorder=z)
        ax.add_patch(Circle((bx + d * 2.2, y), 0.48, facecolor='white',
                            edgecolor=color, lw=lw, zorder=z + 1))


def draw_ortho_edge(ax, boxes, box_w, head_h, row_h, edge):
    """
    edge dict keys:
      src, scol, dst, dcol, src_side ('L'|'R'), dst_side ('L'|'R'),
      src_card ('1'|'0..1'|'0..N'), dst_card ('1'|'0..1'|'0..N'),
      lane_x (float) OR (via_x, sky_y, stub_x) for 2-turn sky bypass,
      logical (bool, optional), sy_off (float, optional), dy_off (float, optional)
    """
    def col_y(tbl, col):
        b = boxes[tbl]
        idx = [c[0] for c in b['cols']].index(col)
        return b['y'] - head_h - (idx + 0.5) * row_h

    src, scol = edge['src'], edge['scol']
    dst, dcol = edge['dst'], edge['dcol']
    sb, db = boxes[src], boxes[dst]

    sy = col_y(src, scol) + edge.get('sy_off', 0.0)
    dy = col_y(dst, dcol) + edge.get('dy_off', 0.0)

    sx = sb['x'] if edge['src_side'] == 'L' else sb['x'] + box_w
    dx = db['x'] if edge['dst_side'] == 'L' else db['x'] + box_w
    s_dir = -1 if edge['src_side'] == 'L' else 1
    d_dir = -1 if edge['dst_side'] == 'L' else 1

    logical = edge.get('logical', False)
    color = EDGE_LOGICAL if logical else EDGE_SOLID
    ls = (0, (4, 2.5)) if logical else '-'
    lw = 1.6

    if 'via_x' in edge:
        vx = edge['via_x']
        pts = [(sx, sy), (vx, sy), (vx, dy), (dx, dy)]
    elif 'sky_route' in edge:
        vx, sky_y, stub_x = edge['sky_route']
        pts = [(sx, sy), (vx, sy), (vx, sky_y), (stub_x, sky_y), (stub_x, dy), (dx, dy)]
    else:
        lx = edge['lane_x']
        pts = [(sx, sy), (lx, sy), (lx, dy), (dx, dy)]

    xs = [p[0] for p in pts]
    ys = [p[1] for p in pts]
    ax.add_line(Line2D(xs, ys, color=color, lw=lw, linestyle=ls,
                       solid_joinstyle='round', solid_capstyle='round', zorder=4))

    s_tick_h = 0.42 if edge.get('sy_off') else 0.8
    d_tick_h = 0.42 if edge.get('dy_off') else 0.8
    draw_crows_foot(ax, sx, sy, s_dir, edge['src_card'], color, lw, tick_h=s_tick_h)
    draw_crows_foot(ax, dx, dy, d_dir, edge['dst_card'], color, lw, tick_h=d_tick_h)


def draw(name, title, pos, edges, cols_filter=None, show_types=True,
         note=None, box_w=BOX_W, head_h=3.2, row_h=2.05, font_col=8.8):
    # Matching 6.00in x 3.86in aspect in Monsalve_Dan-Manuscript.docx (~1.554)
    fig, ax = plt.subplots(figsize=(10.5, 6.75))
    ax.set_xlim(0, 120)
    ax.set_ylim(0, 77)
    ax.axis('off')
    fig.patch.set_facecolor('white')
    ax.set_facecolor('white')
    ax.set_title(title, fontsize=15, fontfamily=FONT, fontweight='bold', pad=8)

    boxes = {}
    for tbl, (x, y) in pos.items():
        cols = SCHEMA[tbl]
        if cols_filter and tbl in cols_filter:
            allowed = set(cols_filter[tbl])
            cols = [(c, t) for c, t in cols if c in allowed]
        boxes[tbl] = {'x': x, 'y': y, 'cols': cols}

    # Boxes first (zorder 2..3), edges in clean empty gutters (zorder 4..5)
    fk_cols = {(e['src'], e['scol']) for e in edges if not e.get('logical')}
    logical_cols = {(e['src'], e['scol']) for e in edges if e.get('logical')}

    for tbl, (x, y) in pos.items():
        cols = boxes[tbl]['cols']
        h = head_h + len(cols) * row_h
        ax.add_patch(FancyBboxPatch((x, y - h), box_w, h,
                                    boxstyle='round,pad=0.0,rounding_size=0.45',
                                    linewidth=1.0, edgecolor='#1F2D45',
                                    facecolor='white', zorder=2))
        ax.add_patch(FancyBboxPatch((x, y - head_h), box_w, head_h,
                                    boxstyle='round,pad=0.0,rounding_size=0.45',
                                    linewidth=0, facecolor=BLUE, zorder=3))
        # Square off bottom corners of header strip cleanly
        ax.add_patch(Rectangle((x, y - head_h), box_w, head_h * 0.45,
                               linewidth=0, facecolor=BLUE, zorder=3))
        ax.text(x + box_w / 2, y - head_h / 2, tbl, color='white', fontsize=11.0,
                fontfamily=FONT, fontweight='bold', ha='center', va='center', zorder=4)

        for i, (col, typ) in enumerate(cols):
            ry = y - head_h - (i + 0.5) * row_h
            if i % 2 == 0:
                ax.add_patch(Rectangle((x + 0.08, ry - row_h / 2), box_w - 0.16, row_h,
                                       facecolor='#F3F4F6', edgecolor='none', alpha=0.65, zorder=2))
            tag = ''
            color = '#111827'
            if col == PK.get(tbl):
                tag, color = 'PK', '#B45309'
            elif (tbl, col) in fk_cols:
                tag, color = 'FK', '#1D4ED8'
            elif (tbl, col) in logical_cols:
                tag, color = 'FK*', '#6D28D9'

            ax.text(x + 0.65, ry, col, fontsize=font_col, fontfamily=FONT,
                    color=color, ha='left', va='center', zorder=4)
            if tag:
                tag_x = x + box_w * 0.72 if show_types else x + box_w - 0.85
                ha_tag = 'center' if show_types else 'right'
                ax.text(tag_x, ry, tag, fontsize=font_col - 0.7, fontfamily=FONT,
                        color=color, fontweight='bold', ha=ha_tag, va='center', zorder=4)
            if show_types:
                ax.text(x + box_w - 0.65, ry, short_type(typ), fontsize=font_col - 1.0,
                        fontfamily=FONT, color='#4B5563', ha='right', va='center', zorder=4)

    for edge in edges:
        draw_ortho_edge(ax, boxes, box_w, head_h, row_h, edge)

    legend = (
        'PK = Primary Key   FK = Foreign Key   FK* = Logical Link (no DB constraint)   |   '
        '|| = One (1)   o| = Zero or One (0..1)   o< = Zero or Many (0..N)'
    )
    ax.text(60, 1.8, legend, fontsize=8.3, fontfamily=FONT, color=GREY, ha='center', va='center')
    if note:
        ax.text(60, 4.6, note, fontsize=8.8, fontfamily=FONT, color='#374151',
                ha='center', va='center', fontweight='bold')

    fig.tight_layout(pad=0.5)
    out = OUTDIR / name
    fig.savefig(out, dpi=250, bbox_inches='tight', facecolor='white')
    plt.close(fig)
    print('saved', out.name)


# ==============================================================================
# Figure 21a — Overview / Domain Map (Zero-crossing orthogonal gutter routing)
# ==============================================================================
draw(
    'wordomatic-erd-overview.png',
    'Figure 21a. ERD — Overview / Domain Map',
    pos={
        'users': (6.0, 72.0),
        'students': (6.0, 44.0),
        'word_modules': (48.0, 50.0),
        'paragraph_modules': (48.0, 27.5),
        'badges': (88.0, 72.0),
    },
    edges=[
        # students.user_id -> users.id via left outer lane (zero overlap with right wires)
        {
            'src': 'students', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..1',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'L', 'dst_card': '1',
            'lane_x': 2.5, 'logical': True,
        },
        # students.badges -> badges.id via x=39.5 up into top corridor above word_modules
        {
            'src': 'students', 'scol': 'badges', 'src_side': 'R', 'src_card': '0..N',
            'dst': 'badges', 'dcol': 'id', 'dst_side': 'L', 'dst_card': '0..1',
            'lane_x': 39.5, 'logical': True,
        },
        # students.read_level -> word_modules.level cleanly in Gutter A (x=42.8)
        {
            'src': 'students', 'scol': 'read_level', 'src_side': 'R', 'src_card': '0..N',
            'dst': 'word_modules', 'dcol': 'level', 'dst_side': 'L', 'dst_card': '1',
            'lane_x': 43.0, 'logical': True,
        },
        # students.speak_level -> paragraph_modules.level cleanly down in Gutter A (x=43.0)
        {
            'src': 'students', 'scol': 'speak_level', 'src_side': 'R', 'src_card': '0..N',
            'dst': 'paragraph_modules', 'dcol': 'level', 'dst_side': 'L', 'dst_card': '1',
            'lane_x': 43.0, 'logical': True,
        },
    ],
    cols_filter={
        'users': ['id', 'name', 'role'],
        'students': ['id', 'user_id', 'status', 'read_level', 'speak_level', 'badges', 'wordBlastAcc', 'storyQuestAcc'],
        'word_modules': ['id', 'level', 'title'],
        'paragraph_modules': ['id', 'level', 'title'],
        'badges': ['id', 'name', 'metric', 'mode'],
    },
    show_types=False,
    row_h=2.3,
    font_col=9.2,
    note='Conceptual domain map — dashed lines show logical links; column types omitted. See Figures 21b–21e for FK-level ERDs.',
)

# ==============================================================================
# Figure 21b — User and Gamification (Zero-crossing hub & spoke + bridge)
# ==============================================================================
draw(
    'wordomatic-erd-user-gamification.png',
    'Figure 21b. ERD — User and Gamification',
    pos={
        'students': (6.0, 73.5),
        'users': (6.0, 34.5),
        'student_badges': (48.0, 73.5),
        'game_sessions': (48.0, 35.8),
        'badges': (88.0, 73.5),
    },
    edges=[
        # students.user_id -> users.id via left outer lane
        {
            'src': 'students', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..1',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'L', 'dst_card': '1',
            'lane_x': 2.5,
        },
        # student_badges.user_id -> users.id via Gutter A (x=41.2), enters top half of users.id row
        {
            'src': 'student_badges', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 41.2, 'dy_off': 0.52,
        },
        # game_sessions.user_id -> users.id via Gutter A (x=43.4), enters bottom half of users.id row
        {
            'src': 'game_sessions', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 43.4, 'dy_off': -0.52,
        },
        # student_badges.badge_id -> badges.id directly across Gutter B
        {
            'src': 'student_badges', 'scol': 'badge_id', 'src_side': 'R', 'src_card': '0..N',
            'dst': 'badges', 'dcol': 'id', 'dst_side': 'L', 'dst_card': '1',
            'lane_x': 83.2,
        },
        # student_badges.unlocked_session_id -> game_sessions.id (dashed FK*) down Gutter B
        {
            'src': 'student_badges', 'scol': 'unlocked_session_id', 'src_side': 'R', 'src_card': '0..N',
            'dst': 'game_sessions', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '0..1',
            'lane_x': 83.2, 'logical': True,
        },
    ],
    cols_filter={
        'users': ['id', 'student_id', 'name', 'email', 'username', 'password', 'pin', 'role'],
        'students': ['id', 'user_id', 'points', 'status', 'read_level', 'speak_level', 'read_progress', 'speak_progress', 'wordBlastAcc', 'storyQuestAcc', 'section', 'gender'],
        'badges': ['id', 'name', 'slug', 'metric', 'mode', 'threshold_score'],
        'student_badges': ['id', 'user_id', 'badge_id', 'unlocked_session_id', 'status', 'progress', 'earned_at'],
        'game_sessions': ['id', 'user_id', 'module_id', 'module_type', 'score', 'accuracy', 'streak', 'sentence_scores', 'is_deadline_hit'],
    },
    row_h=2.05,
    font_col=8.7,
)

# ==============================================================================
# Figure 21c — Word Learning (Strict 3-col non-crossing hierarchy)
# ==============================================================================
draw(
    'wordomatic-erd-word-learning.png',
    'Figure 21c. ERD — Word Learning',
    pos={
        'users': (2.5, 72.5),
        'word_modules': (2.5, 29.0),
        'student_word_progress': (46.0, 58.0),
        'words': (46.0, 29.0),
        'student_word_mastery': (88.0, 55.0),
    },
    edges=[
        # student_word_mastery.user_id -> users.id via Gutter B up over sky highway above progress box
        {
            'src': 'student_word_mastery', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 82.5, 'dy_off': 0.52,
        },
        # student_word_progress.user_id -> users.id via Gutter A x=37.5 up to users.id lower slot
        {
            'src': 'student_word_progress', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 37.5, 'dy_off': -0.52,
        },
        # student_word_progress.word_module_id -> word_modules.id via Gutter A x=37.5 down to upper slot
        {
            'src': 'student_word_progress', 'scol': 'word_module_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'word_modules', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 37.5, 'dy_off': 0.52,
        },
        # words.word_module_id -> word_modules.id via Gutter A x=41.5 across to lower slot
        {
            'src': 'words', 'scol': 'word_module_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'word_modules', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 41.5, 'dy_off': -0.52,
        },
        # student_word_mastery.word_id -> words.id via Gutter B x=82.5 down to words.id
        {
            'src': 'student_word_mastery', 'scol': 'word_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'words', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 82.5,
        },
    ],
    cols_filter={
        'users': ['id', 'student_id', 'name', 'email', 'username', 'password', 'pin', 'role'],
        'word_modules': ['id', 'level', 'title', 'is_tutorial'],
        'words': ['id', 'word_module_id', 'word', 'position'],
        'student_word_progress': ['id', 'user_id', 'word_module_id', 'status', 'words_smashed', 'accuracy'],
        'student_word_mastery': ['id', 'user_id', 'word_id', 'status', 'failed_attempts'],
    },
    row_h=2.05,
    font_col=8.7,
)

# ==============================================================================
# Figure 21d — Paragraph Learning (Mirrors 21c zero-crossing layout)
# ==============================================================================
draw(
    'wordomatic-erd-paragraph-learning.png',
    'Figure 21d. ERD — Paragraph Learning',
    pos={
        'users': (2.5, 72.5),
        'paragraph_modules': (2.5, 29.0),
        'student_paragraph_progress': (46.0, 58.0),
        'paragraph_words': (46.0, 29.0),
        'student_paragraph_mastery': (88.0, 55.0),
    },
    edges=[
        {
            'src': 'student_paragraph_mastery', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 82.5, 'dy_off': 0.52,
        },
        {
            'src': 'student_paragraph_progress', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 37.5, 'dy_off': -0.52,
        },
        {
            'src': 'student_paragraph_progress', 'scol': 'paragraph_module_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'paragraph_modules', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 37.5, 'dy_off': 0.52,
        },
        {
            'src': 'paragraph_words', 'scol': 'paragraph_module_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'paragraph_modules', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 41.5, 'dy_off': -0.52,
        },
        {
            'src': 'student_paragraph_mastery', 'scol': 'paragraph_word_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'paragraph_words', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 82.5,
        },
    ],
    cols_filter={
        'users': ['id', 'student_id', 'name', 'email', 'username', 'password', 'pin', 'role'],
        'paragraph_modules': ['id', 'level', 'title', 'content', 'is_tutorial'],
        'paragraph_words': ['id', 'paragraph_module_id', 'word', 'position'],
        'student_paragraph_progress': ['id', 'user_id', 'paragraph_module_id', 'status', 'words_smashed', 'accuracy'],
        'student_paragraph_mastery': ['id', 'user_id', 'paragraph_word_id', 'status', 'failed_attempts'],
    },
    row_h=2.05,
    font_col=8.7,
)

# ==============================================================================
# Figure 21e — System Tables
# ==============================================================================
draw(
    'wordomatic-erd-system-tables.png',
    'Figure 21e. ERD — System Tables',
    pos={
        'sessions': (2.5, 68.0),
        'cache': (45.0, 68.0),
        'cache_locks': (87.5, 68.0),
        'jobs': (2.5, 38.0),
        'migrations': (45.0, 38.0),
        'settings': (87.5, 38.0),
    },
    edges=[],
    cols_filter={
        'sessions': ['id', 'user_id', 'ip_address', 'payload', 'last_activity'],
        'jobs': ['id', 'queue', 'payload', 'attempts', 'reserved_at', 'available_at'],
    },
    show_types=True,
    row_h=2.3,
    font_col=9.0,
    note='sessions.user_id \u2192 users.id is an index only; no foreign-key constraint is defined.',
)
