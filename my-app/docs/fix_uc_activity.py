import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch, Polygon, Circle, Rectangle
import pathlib

OUT = pathlib.Path('/opt/lampp/htdocs/WordOMatic/my-app/docs')
FONT = 'Liberation Serif'
plt.rcParams['font.family'] = FONT
plt.rcParams['font.serif'] = [FONT, 'DejaVu Serif']

def fig(title):
    f, ax = plt.subplots(figsize=(9.5, 6.2))
    ax.set_xlim(0,100); ax.set_ylim(0,100); ax.axis('off')
    f.patch.set_facecolor('white'); ax.set_facecolor('white')
    ax.text(50,97,title,ha='center',va='center',fontsize=16,fontweight='bold',fontfamily=FONT)
    return f, ax

def save(f,name):
    f.tight_layout(pad=0.5)
    f.savefig(OUT/name,dpi=230,bbox_inches='tight',facecolor='white')
    plt.close(f); print('saved',name)

# ---------- USE CASE: per-actor mapping ----------
def actor(ax,x,y,label):
    ax.add_patch(Circle((x,y+5),2.6,facecolor='#D1D5DB',edgecolor='black',lw=1.2))
    ax.plot([x,x],[y+2.4,y-3],color='black',lw=1.1)
    ax.plot([x-3,x+3],[y+0.6,y+0.6],color='black',lw=1.1)
    ax.plot([x,x-3],[y-3,y-6],color='black',lw=1.1)
    ax.plot([x,x+3],[y-3,y-6],color='black',lw=1.1)
    ax.text(x,y-9,label,ha='center',va='top',fontsize=15,fontweight='bold',fontfamily=FONT)

def oval(ax,y,label):
    ax.add_patch(FancyBboxPatch((60,y-4.4),36,8.8,boxstyle='round,pad=0.02,rounding_size=4.2',
                                linewidth=1.1,edgecolor='black',facecolor='#E5E7EB'))
    ax.text(78,y,label,ha='center',va='center',fontsize=12.5,fontfamily=FONT)

f,ax=fig('Figure 2a. Use Case Diagram — Overview / Actors')
ax.add_patch(Rectangle((55,12),43,74,fill=False,edgecolor='black',lw=1.2))
ax.text(76.5,82,'WORD-O-MATIC',ha='center',va='center',fontsize=17,fontweight='bold',fontfamily=FONT)
actor(ax,20,68,'Student'); actor(ax,20,34,'Teacher')
student=[(70,'Log In (Name + PIN)'),(58,'Play Word Blast / Story Quest'),(46,'View Results & Badges')]
teacher=[(34,'Log In (Username + Password)'),(24,'Manage Students & Modules'),(15,'Monitor Class & Generate Reports')]
# draw lines first, only to own cases
for y,_ in student:
    ax.add_patch(FancyArrowPatch((24,70),(60,y),arrowstyle='-',lw=0.9,color='black',zorder=0))
for y,_ in teacher:
    ax.add_patch(FancyArrowPatch((24,36),(60,y),arrowstyle='-',lw=0.9,color='black',zorder=0))
for y,l in student+teacher: oval(ax,y,l)
save(f,'wordomatic-uc-overview.png')

# ---------- ACTIVITY with orthogonal routing ----------
NODES={}
EDGES=[]
ORDER=[]

def reg(name,x,y,kind,text,w=46,h=9):
    ORDER.append(name)
    NODES[name]=(x,y,kind,text,w,h)

def draw_node(ax,name):
    x,y,kind,text,w,h=NODES[name]
    if kind=='box':
        ax.add_patch(FancyBboxPatch((x-w/2,y-h/2),w,h,boxstyle='round,pad=0.02,rounding_size=1.6',
                                    linewidth=1.1,edgecolor='black',facecolor='white',zorder=2))
        ax.text(x,y,text,ha='center',va='center',fontsize=12.5,fontfamily=FONT,zorder=3)
    else:
        d=min(w,h)*0.62
        ax.add_patch(Polygon([[x,y+d/2],[x+w/2,y],[x,y-d/2],[x-w/2,y]],closed=True,
                             linewidth=1.1,edgecolor='black',facecolor='white',zorder=2))
        ax.text(x,y,text,ha='center',va='center',fontsize=11.5,fontfamily=FONT,zorder=3)

def pt(name,side):
    x,y,kind,t,w,h=NODES[name]
    if kind=='diamond':
        d=min(w,h)*0.62
        return {'top':(x,y+d/2),'bottom':(x,y-d/2),'left':(x-w/2,y),'right':(x+w/2,y)}[side]
    return {'top':(x,y+h/2),'bottom':(x,y-h/2),'left':(x-w/2,y),'right':(x+w/2,y)}[side]

def normal(side):
    return {'top':(0,1),'bottom':(0,-1),'left':(-1,0),'right':(1,0)}[side]

def link(src,sside,dst,dside,label=None,loff=None):
    EDGES.append((src,sside,dst,dside,label,loff))

def draw_edge(ax,e):
    src,sside,dst,dside,label,loff=e
    x1,y1=pt(src,sside); x2,y2=pt(dst,dside)
    dx1,dy1=normal(sside); dx2,dy2=normal(dside)
    gap=abs(y1-y2) if (sside in ('top','bottom') and dside in ('top','bottom')) else abs(x1-x2)
    off=min(5, max(1.5,gap/3))
    p1=(x1+dx1*off,y1+dy1*off); p2=(x2+dx2*off,y2+dy2*off)
    if abs(p1[1]-p2[1])<0.1:
        mid=((p1[0]+p2[0])/2,p1[1])
    else:
        mid=(p1[0],p2[1])
    xs=[p1[0],mid[0],p2[0]]; ys=[p1[1],mid[1],p2[1]]
    ax.plot([x1,p1[0]],[y1,p1[1]],color='black',lw=1.0,zorder=1)
    ax.plot(xs,ys,color='black',lw=1.0,zorder=1)
    ax.add_patch(FancyArrowPatch(p2,(x2,y2),arrowstyle='->',lw=1.0,color='black',zorder=1))
    if label:
        lx,ly=loff if loff else ((p1[0]+p2[0])/2,(p1[1]+p2[1])/2)
        ax.text(lx,ly,label,ha='center',va='center',fontsize=10.5,fontfamily=FONT,zorder=4,
                bbox=dict(fc='white',ec='none',alpha=0.95,pad=0.4))

def render(name,title,start=92,end=7):
    f,ax=fig(title)
    ax.add_patch(Circle((50,start),1.7,facecolor='black',edgecolor='black',zorder=5))
    if ORDER:
        fx,fy,_,_,_,fh=NODES[ORDER[0]]
        ax.plot([50,fx],[start-1.7,fy+fh/2],color='black',lw=1.0,zorder=1)
        lx,ly,_,_,_,lh=NODES[ORDER[-1]]
        ax.plot([lx,50],[ly-lh/2,end+2.4],color='black',lw=1.0,zorder=1)
    for n in NODES: draw_node(ax,n)
    for e in EDGES: draw_edge(ax,e)
    ax.add_patch(Circle((50,end),2.4,facecolor='white',edgecolor='black',lw=1.1,zorder=4))
    ax.add_patch(Circle((50,end),1.7,facecolor='black',edgecolor='black',zorder=5))
    save(f,name)
    NODES.clear(); EDGES.clear(); ORDER.clear()

# Fig 4 — Student gameplay (6 nodes)
reg('a',50,82,'box','Log In + Select Level / Mode')
reg('b',50,68,'diamond','Valid?',w=34,h=9)
reg('c',50,54,'box','60s Round: Speak; Deepgram ASR')
reg('d',50,40,'diamond','Exact match?',w=34,h=9)
reg('e',50,26,'box','Verdict: Correct / Needs Attention → Recovered')
reg('f',50,12,'box','Save Best Score & Mastery')
link('a','bottom','b','top')
link('b','left','a','left','No',(29,75))
link('b','bottom','c','top','Yes',(54,61))
link('c','bottom','d','top')
link('d','right','e','right','Yes',(72,40))
link('d','left','e','left','No',(28,40))
link('e','left','c','left','next word',(12,54))
link('e','bottom','f','top','round over',(62,19))
render('wordomatic-student-gameplay-activity-diagram.png','Figure 4. Student Gameplay Activity Diagram')

# 5a Student login & onboarding (5 nodes)
reg('a',50,82,'box','Enter Name + 4-digit PIN')
reg('b',50,68,'diamond','Valid?',w=34,h=9)
reg('c',50,52,'box','Select Avatar (if default)')
reg('d',50,36,'box','Tutorial (Word Blast + Story Quest)')
reg('e',50,20,'box','Student Dashboard')
link('a','bottom','b','top')
link('b','left','a','left','No',(29,75))
link('b','bottom','c','top','Yes',(54,60))
link('c','bottom','d','top')
link('d','bottom','e','top')
render('wordomatic-act-login-onboarding.png','Figure 5a. Student Login and Onboarding Activity Diagram')

# 5b Teacher student management (6 nodes)
reg('a',50,82,'box','Teacher Login (Username + Password)')
reg('b',50,68,'box','Open Student Management')
reg('c',50,54,'diamond','Add or Edit?',w=34,h=9)
reg('d',22,36,'box','Add New Student')
reg('e',78,36,'box','Edit / Reset PIN')
reg('f',50,18,'box','Save → Student List')
link('a','bottom','b','top'); link('b','bottom','c','top')
link('c','left','d','top','Add',(30,47))
link('c','right','e','top','Edit',(70,47))
link('d','bottom','f','left'); link('e','bottom','f','right')
render('wordomatic-act-student-management.png','Figure 5b. Teacher Student Management Activity Diagram')

# 5c Word module editing (6 nodes)
reg('a',50,82,'box','Open Word Modules')
reg('b',50,68,'box','Select Level & Fill 10 Words')
reg('c',50,54,'diamond','Valid words?',w=34,h=9)
reg('d',22,36,'box','Show Error / Confirm Reset')
reg('e',78,36,'box','saveWithWords()')
reg('f',50,18,'box','Module Updated')
link('a','bottom','b','top'); link('b','bottom','c','top')
link('c','left','d','top','No',(30,47))
link('c','right','e','top','Yes',(70,47))
link('d','top','b','left','fix',(12,53))
link('e','bottom','f','right')
render('wordomatic-act-word-module.png','Figure 5c. Word Module Editing Activity Diagram')

# 5d Paragraph module editing (6 nodes)
reg('a',50,82,'box','Open Paragraph Modules')
reg('b',50,68,'box','Select Level & Enter Content')
reg('c',50,54,'diamond','Empty or level 0?',w=36,h=9)
reg('d',22,36,'box','Reject with Error')
reg('e',78,36,'box','saveWithContent()')
reg('f',50,18,'box','Levels Rebuilt (sentence_stats)')
link('a','bottom','b','top'); link('b','bottom','c','top')
link('c','left','d','top','Yes',(30,47))
link('c','right','e','top','No',(70,47))
link('d','top','b','left','fix',(12,53))
link('e','bottom','f','right')
render('wordomatic-act-paragraph-module.png','Figure 5d. Paragraph Module Editing Activity Diagram')

# 5e Teacher monitoring (5 nodes)
reg('a',50,82,'box','Open Teacher Dashboard')
reg('b',50,66,'box','View Class Health / Live Stats')
reg('c',50,50,'diamond','Action?',w=34,h=9)
reg('d',24,32,'box','Student Drill-down')
reg('e',76,32,'box','Generate / Send Report')
link('a','bottom','b','top'); link('b','bottom','c','top')
link('c','left','d','top','Inspect',(30,44))
link('c','right','e','top','Report',(70,44))
render('wordomatic-act-monitoring-report.png','Figure 5e. Teacher Monitoring and Report Activity Diagram')
print('ALL DONE')
