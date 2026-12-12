import pathlib
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Circle, Rectangle
from matplotlib.lines import Line2D

OUTDIR = pathlib.Path('/opt/lampp/htdocs/WordOMatic/my-app/docs')

# Schema SSOT derived directly from database/migrations/*.php (MySQL/TiDB types)
SCHEMA = {
    'users': [
        ('id', 'bigint'),
        ('student_id', 'varchar'),
        ('name', 'varchar'),
        ('email', 'varchar'),
        ('password', 'varchar'),
        ('pin', 'varchar'),
        ('role', 'enum'),
    ],
    'students': [
        ('id', 'bigint'),
        ('user_id', 'bigint'),
        ('teacher_id', 'bigint'),
        ('points', 'int'),
        ('read_progress', 'int'),
        ('avatar', 'text'),
        ('gender', 'varchar'),
        ('speak_progress', 'int'),
        ('read_level', 'int'),
        ('speak_level', 'int'),
        ('section', 'varchar'),
        ('parent_email', 'varchar'),
        ('report_sent_at', 'stamp'),
        ('status', 'enum'),
        ('wordBlastAcc', 'decimal'),
        ('storyQuestAcc', 'decimal'),
        ('tutorial_completed_at', 'stamp'),
        ('tutorial_skipped_at', 'stamp'),
    ],
    'badges': [
        ('id', 'bigint'),
        ('name', 'varchar'),
        ('slug', 'varchar'),
        ('icon', 'varchar'),
        ('description', 'text'),
        ('metric', 'varchar'),
        ('mode', 'varchar'),
        ('threshold_score', 'decimal'),
    ],
    'student_badges': [
        ('id', 'bigint'),
        ('user_id', 'bigint'),
        ('badge_id', 'bigint'),
        ('earned_at', 'stamp'),
        ('progress', 'decimal'),
        ('status', 'enum'),
        ('unlocked_session_id', 'bigint'),
    ],
    'game_sessions': [
        ('id', 'bigint'),
        ('user_id', 'bigint'),
        ('module_id', 'bigint'),
        ('module_type', 'varchar'),
        ('score', 'int'),
        ('accuracy', 'decimal'),
        ('streak', 'int'),
        ('sentence_scores', 'json'),
        ('is_deadline_hit', 'bool'),
    ],
    'word_modules': [
        ('id', 'bigint'),
        ('teacher_id', 'bigint'),
        ('level', 'int'),
        ('title', 'varchar'),
        ('is_tutorial', 'bool'),
    ],
    'words': [
        ('id', 'bigint'),
        ('word_module_id', 'bigint'),
        ('word', 'varchar'),
        ('position', 'int'),
    ],
    'student_word_progress': [
        ('id', 'bigint'),
        ('user_id', 'bigint'),
        ('word_module_id', 'bigint'),
        ('status', 'varchar'),
        ('words_smashed', 'int'),
        ('accuracy', 'decimal'),
    ],
    'student_word_mastery': [
        ('id', 'bigint'),
        ('user_id', 'bigint'),
        ('word_id', 'bigint'),
        ('status', 'enum'),
        ('failed_attempts', 'int'),
    ],
    'paragraph_modules': [
        ('id', 'bigint'),
        ('teacher_id', 'bigint'),
        ('level', 'int'),
        ('title', 'varchar'),
        ('content', 'text'),
        ('is_tutorial', 'bool'),
    ],
    'paragraph_words': [
        ('id', 'bigint'),
        ('paragraph_module_id', 'bigint'),
        ('word', 'varchar'),
        ('position', 'int'),
    ],
    'student_paragraph_progress': [
        ('id', 'bigint'),
        ('user_id', 'bigint'),
        ('paragraph_module_id', 'bigint'),
        ('status', 'varchar'),
        ('words_smashed', 'int'),
        ('accuracy', 'decimal'),
    ],
    'student_paragraph_mastery': [
        ('id', 'bigint'),
        ('user_id', 'bigint'),
        ('paragraph_word_id', 'bigint'),
        ('status', 'enum'),
        ('failed_attempts', 'int'),
    ],
    'settings': [
        ('id', 'bigint'),
        ('teacher_id', 'bigint'),
        ('key', 'varchar'),
        ('value', 'text'),
    ],
    'password_reset_tokens': [
        ('email', 'varchar'),
        ('token', 'varchar'),
        ('created_at', 'stamp'),
    ],
    'sessions': [
        ('id', 'varchar'),
        ('user_id', 'bigint'),
        ('ip_address', 'varchar'),
        ('payload', 'text'),
        ('last_activity', 'int'),
    ],
    'cache': [
        ('key', 'varchar'),
        ('value', 'text'),
        ('expiration', 'bigint'),
    ],
    'cache_locks': [
        ('key', 'varchar'),
        ('owner', 'varchar'),
        ('expiration', 'bigint'),
    ],
    'jobs': [
        ('id', 'bigint'),
        ('queue', 'varchar'),
        ('payload', 'text'),
        ('attempts', 'smallint'),
        ('reserved_at', 'int'),
        ('available_at', 'int'),
    ],
}

PK = {t: 'id' for t in SCHEMA}
PK.update({'cache': 'key', 'cache_locks': 'key', 'password_reset_tokens': 'email'})

FONT = 'Liberation Serif'
plt.rcParams['font.family'] = FONT
plt.rcParams['font.serif'] = [FONT, 'DejaVu Serif']

BLUE = '#2F5597'
GREY = '#6B7280'
EDGE_SOLID = '#1F2937'
EDGE_LOGICAL = '#4F46E5'
BOX_W = 31.0


def draw_crows_foot(ax, bx, y, out_dir, card, color, lw, tick_h=0.75):
    d = out_dir
    z = 5
    if card == '1':
        for dist in (0.7, 1.35):
            ax.plot([bx + d * dist, bx + d * dist], [y - tick_h, y + tick_h],
                    color=color, lw=lw, solid_capstyle='round', zorder=z)
    elif card == '0..1':
        ax.plot([bx + d * 0.7, bx + d * 0.7], [y - tick_h, y + tick_h],
                color=color, lw=lw, solid_capstyle='round', zorder=z)
        ax.add_patch(Circle((bx + d * 1.8, y), 0.46, facecolor='white',
                            edgecolor=color, lw=lw, zorder=z + 1))
    elif card == '0..N':
        prong_x = bx + d * 1.5
        ax.plot([prong_x, bx], [y, y + 0.8], color=color, lw=lw, solid_capstyle='round', zorder=z)
        ax.plot([prong_x, bx], [y, y - 0.8], color=color, lw=lw, solid_capstyle='round', zorder=z)
        ax.add_patch(Circle((bx + d * 2.2, y), 0.46, facecolor='white',
                            edgecolor=color, lw=lw, zorder=z + 1))


def draw_ortho_edge(ax, boxes, box_w, head_h, row_h, edge):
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
    lw = 1.55

    if 'sky_route' in edge:
        vx, sky_y, stub_x = edge['sky_route']
        pts = [(sx, sy), (vx, sy), (vx, sky_y), (stub_x, sky_y), (stub_x, dy), (dx, dy)]
    else:
        lx = edge['lane_x']
        pts = [(sx, sy), (lx, sy), (lx, dy), (dx, dy)]

    xs = [p[0] for p in pts]
    ys = [p[1] for p in pts]
    ax.add_line(Line2D(xs, ys, color=color, lw=lw, linestyle=ls,
                       solid_joinstyle='round', solid_capstyle='round', zorder=4))

    s_tick_h = 0.42 if edge.get('sy_off') else 0.75
    d_tick_h = 0.42 if edge.get('dy_off') else 0.75
    draw_crows_foot(ax, sx, sy, s_dir, edge['src_card'], color, lw, tick_h=s_tick_h)
    draw_crows_foot(ax, dx, dy, d_dir, edge['dst_card'], color, lw, tick_h=d_tick_h)


def draw(name, pos, edges, cols_filter=None, show_types=True,
         note=None, box_w=BOX_W, head_h=3.1, row_h=2.0, font_col=10.8,
         ylim=(0, 77)):
    fig, ax = plt.subplots(figsize=(9.45, 6.08))
    ax.set_xlim(0, 120)
    ax.set_ylim(*ylim)
    ax.axis('off')
    fig.patch.set_facecolor('white')
    ax.set_facecolor('white')

    boxes = {}
    for tbl, (x, y) in pos.items():
        cols = SCHEMA[tbl]
        if cols_filter and tbl in cols_filter:
            allowed = set(cols_filter[tbl])
            cols = [(c, t) for c, t in cols if c in allowed]
        boxes[tbl] = {'x': x, 'y': y, 'cols': cols}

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
        ax.add_patch(Rectangle((x, y - head_h), box_w, head_h * 0.45,
                               linewidth=0, facecolor=BLUE, zorder=3))
        ax.text(x + box_w / 2, y - head_h / 2, tbl, color='white', fontsize=10.5,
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
                ax.text(x + box_w - 0.65, ry, typ, fontsize=font_col - 1.0,
                        fontfamily=FONT, color='#4B5563', ha='right', va='center', zorder=4)

    for edge in edges:
        draw_ortho_edge(ax, boxes, box_w, head_h, row_h, edge)

    legend = (
        'PK = Primary Key   FK = Foreign Key   FK* = Logical Link (no DB constraint)   |   '
        '|| = One (1)   o| = Zero or One (0..1)   o< = Zero or Many (0..N)'
    )
    ax.text(60, 1.8, legend, fontsize=10.4, fontfamily=FONT, color=GREY, ha='center', va='center')
    if note:
        ax.text(60, 4.5, note, fontsize=10.9, fontfamily=FONT, color='#374151',
                ha='center', va='center', fontweight='bold')

    fig.tight_layout(pad=0.35)
    out = OUTDIR / name
    fig.savefig(out, dpi=250, bbox_inches='tight', facecolor='white')
    plt.close(fig)
    print('saved', out.name)


# Figure 6a — Overview / Domain Map (multi-teacher + real join domains)
draw(
    'wordomatic-erd-overview.png',
    pos={
        'users': (5.0, 72.5),
        'students': (5.0, 46.5),
        'word_modules': (46.5, 72.5),
        'paragraph_modules': (46.5, 48.0),
        'settings': (46.5, 25.0),
        'badges': (86.0, 72.5),
    },
    edges=[
        {
            'src': 'students', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..1',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'L', 'dst_card': '1',
            'lane_x': 2.2, 'dy_off': 0.45,
        },
        {
            'src': 'students', 'scol': 'teacher_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'L', 'dst_card': '0..1',
            'lane_x': 1.2, 'dy_off': -0.45,
        },
        {
            'src': 'word_modules', 'scol': 'teacher_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '0..1',
            'lane_x': 40.0, 'dy_off': 0.55,
        },
        {
            'src': 'paragraph_modules', 'scol': 'teacher_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '0..1',
            'lane_x': 42.0, 'dy_off': 0.0,
        },
        {
            'src': 'settings', 'scol': 'teacher_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '0..1',
            'lane_x': 44.0, 'dy_off': -0.55,
        },
        {
            'src': 'badges', 'scol': 'id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '0..N',
            'sky_route': (81.5, 75.5, 38.0), 'logical': True, 'dy_off': 0.85,
        },
    ],
    cols_filter={
        'users': ['id', 'name', 'email', 'role'],
        'students': ['id', 'user_id', 'teacher_id', 'status', 'read_level', 'speak_level', 'wordBlastAcc', 'storyQuestAcc'],
        'word_modules': ['id', 'teacher_id', 'level', 'title'],
        'paragraph_modules': ['id', 'teacher_id', 'level', 'title'],
        'settings': ['id', 'teacher_id', 'key', 'value'],
        'badges': ['id', 'name', 'metric', 'mode'],
    },
    show_types=False,
    row_h=2.2,
    font_col=11.2,
    note='Unified ERD (domain map) — dashed line shows M:N badge awards via student_badges; teacher_id scopes modules and settings.',
)

# Figure 6b — User and Gamification (NO username; WITH teacher_id, parent_email, tutorial_*, report_sent_at)
draw(
    'wordomatic-erd-user-gamification.png',
    pos={
        'students': (5.5, 74.5),
        'users': (5.5, 30.0),
        'student_badges': (46.5, 74.5),
        'game_sessions': (46.5, 35.0),
        'badges': (86.5, 74.5),
    },
    edges=[
        {
            'src': 'students', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..1',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'L', 'dst_card': '1',
            'lane_x': 2.6, 'dy_off': 0.48,
        },
        {
            'src': 'students', 'scol': 'teacher_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'L', 'dst_card': '0..1',
            'lane_x': 1.4, 'dy_off': -0.48,
        },
        {
            'src': 'student_badges', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 40.8, 'dy_off': 0.50,
        },
        {
            'src': 'game_sessions', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 43.0, 'dy_off': -0.50,
        },
        {
            'src': 'student_badges', 'scol': 'badge_id', 'src_side': 'R', 'src_card': '0..N',
            'dst': 'badges', 'dcol': 'id', 'dst_side': 'L', 'dst_card': '1',
            'lane_x': 82.0,
        },
        {
            'src': 'student_badges', 'scol': 'unlocked_session_id', 'src_side': 'R', 'src_card': '0..N',
            'dst': 'game_sessions', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '0..1',
            'lane_x': 82.0, 'logical': True,
        },
    ],
    cols_filter={
        'users': ['id', 'student_id', 'name', 'email', 'password', 'pin', 'role'],
        'students': [
            'id', 'user_id', 'teacher_id', 'points', 'status', 'read_level', 'speak_level',
            'read_progress', 'speak_progress', 'wordBlastAcc', 'storyQuestAcc',
            'section', 'gender', 'parent_email', 'report_sent_at',
            'tutorial_completed_at', 'tutorial_skipped_at',
        ],
        'badges': ['id', 'name', 'slug', 'metric', 'mode', 'threshold_score'],
        'student_badges': ['id', 'user_id', 'badge_id', 'unlocked_session_id', 'status', 'progress', 'earned_at'],
        'game_sessions': ['id', 'user_id', 'module_id', 'module_type', 'score', 'accuracy', 'streak', 'sentence_scores', 'is_deadline_hit'],
    },
    row_h=1.95,
    font_col=10.2,
)

# Figure 6c — Word Learning (teacher_id FK on word_modules; NO username)
draw(
    'wordomatic-erd-word-learning.png',
    pos={
        'users': (3.5, 72.5),
        'word_modules': (3.5, 32.0),
        'student_word_progress': (46.5, 58.0),
        'words': (46.5, 30.0),
        'student_word_mastery': (87.5, 55.0),
    },
    edges=[
        {
            'src': 'word_modules', 'scol': 'teacher_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'L', 'dst_card': '0..1',
            'lane_x': 1.2,
        },
        {
            'src': 'student_word_mastery', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'sky_route': (83.0, 68.0, 39.5), 'dy_off': 0.55,
        },
        {
            'src': 'student_word_progress', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 37.5, 'dy_off': -0.55,
        },
        {
            'src': 'student_word_progress', 'scol': 'word_module_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'word_modules', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 37.5, 'dy_off': 0.50,
        },
        {
            'src': 'words', 'scol': 'word_module_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'word_modules', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 41.5, 'dy_off': -0.50,
        },
        {
            'src': 'student_word_mastery', 'scol': 'word_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'words', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 82.5,
        },
    ],
    cols_filter={
        'users': ['id', 'student_id', 'name', 'email', 'password', 'pin', 'role'],
        'word_modules': ['id', 'teacher_id', 'level', 'title', 'is_tutorial'],
        'words': ['id', 'word_module_id', 'word', 'position'],
        'student_word_progress': ['id', 'user_id', 'word_module_id', 'status', 'words_smashed', 'accuracy'],
        'student_word_mastery': ['id', 'user_id', 'word_id', 'status', 'failed_attempts'],
    },
    row_h=2.05,
    font_col=10.6,
)

# Figure 6d — Paragraph Learning (teacher_id FK on paragraph_modules; NO username)
draw(
    'wordomatic-erd-paragraph-learning.png',
    pos={
        'users': (3.5, 72.5),
        'paragraph_modules': (3.5, 32.0),
        'student_paragraph_progress': (46.5, 58.0),
        'paragraph_words': (46.5, 30.0),
        'student_paragraph_mastery': (87.5, 55.0),
    },
    edges=[
        {
            'src': 'paragraph_modules', 'scol': 'teacher_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'L', 'dst_card': '0..1',
            'lane_x': 1.2,
        },
        {
            'src': 'student_paragraph_mastery', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'sky_route': (83.0, 68.0, 39.5), 'dy_off': 0.55,
        },
        {
            'src': 'student_paragraph_progress', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 37.5, 'dy_off': -0.55,
        },
        {
            'src': 'student_paragraph_progress', 'scol': 'paragraph_module_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'paragraph_modules', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 37.5, 'dy_off': 0.50,
        },
        {
            'src': 'paragraph_words', 'scol': 'paragraph_module_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'paragraph_modules', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 41.5, 'dy_off': -0.50,
        },
        {
            'src': 'student_paragraph_mastery', 'scol': 'paragraph_word_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'paragraph_words', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '1',
            'lane_x': 82.5,
        },
    ],
    cols_filter={
        'users': ['id', 'student_id', 'name', 'email', 'password', 'pin', 'role'],
        'paragraph_modules': ['id', 'teacher_id', 'level', 'title', 'content', 'is_tutorial'],
        'paragraph_words': ['id', 'paragraph_module_id', 'word', 'position'],
        'student_paragraph_progress': ['id', 'user_id', 'paragraph_module_id', 'status', 'words_smashed', 'accuracy'],
        'student_paragraph_mastery': ['id', 'user_id', 'paragraph_word_id', 'status', 'failed_attempts'],
    },
    row_h=2.05,
    font_col=10.6,
)

# Figure 6e — System, Config & Auth Support Tables
draw(
    'wordomatic-erd-system-tables.png',
    pos={
        'users': (3.5, 69.0),
        'settings': (45.5, 69.0),
        'password_reset_tokens': (86.5, 69.0),
        'sessions': (3.5, 38.0),
        'cache': (45.5, 38.0),
        'cache_locks': (86.5, 38.0),
        'jobs': (45.5, 22.0),
    },
    edges=[
        {
            'src': 'settings', 'scol': 'teacher_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'R', 'dst_card': '0..1',
            'lane_x': 39.5,
        },
        {
            'src': 'sessions', 'scol': 'user_id', 'src_side': 'L', 'src_card': '0..N',
            'dst': 'users', 'dcol': 'id', 'dst_side': 'L', 'dst_card': '0..1',
            'lane_x': 1.4, 'logical': True,
        },
    ],
    cols_filter={
        'users': ['id', 'name', 'email', 'role'],
    },
    show_types=True,
    row_h=2.15,
    font_col=10.6,
    note='settings.teacher_id enforces teacher scoping; sessions.user_id is indexed (no FK). Prod uses cookie sessions + sync mail.',
)
print('ALL DONE')
