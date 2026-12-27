"""Draws the Question 1 charts. Every number is read from the csv files
that the AMPL run files write (Q1_compare.run and Q1_sweep.run)."""
import csv
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import logging
logging.getLogger("matplotlib.font_manager").setLevel(logging.ERROR)   # missing fonts are fine
import matplotlib.pyplot as plt
from matplotlib.patches import PathPatch, Rectangle
from matplotlib.path import Path as P

BASE = Path(__file__).resolve().parent.parent
OUT = BASE / "charts"
OUT.mkdir(exist_ok=True)
BLUE, ORANGE = "#257de0", "#f47230"
COL = [BLUE, ORANGE, "#00b894"]
INK, MUTED, GRID = "#191919", "#666666", "#e4e4e4"
plt.rcParams.update({"font.family": ["Liberation Sans", "Arial", "DejaVu Sans"], "font.size": 10,
                     "text.color": INK, "axes.labelcolor": MUTED, "xtick.color": MUTED,
                     "ytick.color": MUTED, "axes.edgecolor": "#bbbbbb"})

def read(name):
    with open(BASE / "csv" / name) as f:
        return list(csv.DictReader(f))

def clean(ax, axis="y"):
    for s in ("top", "right", "left" if axis == "y" else "bottom"):
        ax.spines[s].set_visible(False)
    ax.grid(axis=axis, color=GRID, lw=0.8)
    ax.set_axisbelow(True)
    ax.tick_params(length=0)

def save(fig, name):
    fig.savefig(OUT / name, dpi=200, facecolor="white", bbox_inches="tight", pad_inches=0.12)
    plt.close(fig)

# 1. cost of one ton of pulp for each input and process
rows = read("unit_cost.csv")
inputs = sorted({int(r["input"]) for r in rows})
procs = sorted({int(r["process"]) for r in rows})
fig, ax = plt.subplots(figsize=(6.6, 3.3))
h = 0.8 / len(procs)
for n, k in enumerate(procs):
    vals = [float(r["cost_per_ton_pulp"]) for r in rows if int(r["process"]) == k]
    ys = [i + (n - (len(procs) - 1) / 2) * h for i in range(len(inputs))]
    ax.barh(ys, vals, h * 0.9, color=COL[n], label=f"Process {k}")
    for y, v in zip(ys, vals):
        ax.text(v + 2, y, f"{v + 1e-9:.2f}", va="center", fontsize=9)
ax.set_yticks(range(len(inputs)), [f"Input {i}" for i in inputs])
ax.invert_yaxis()
ax.set_xlabel("Input cost plus process cost, per ton of pulp obtained")
clean(ax, "x")
ax.legend(frameon=False, loc="upper left", bbox_to_anchor=(0, 1.13), ncols=2, borderaxespad=0)
save(fig, "1_cost_per_ton_of_pulp.png")

# 2. flow of the optimal plan: input to process to grade
plan = [dict(i=int(r["input"]), j=int(r["grade"]), k=int(r["process"]), t=float(r["tons"]))
        for r in read("x_plan.csv") if float(r["tons"]) > 1e-6]
fig, ax = plt.subplots(figsize=(6.6, 3.5))
gap = 0.13 * sum(p["t"] for p in plan)
total = sum(p["t"] for p in plan)
def layout(key):
    ids = sorted({p[key] for p in plan})
    y = (total + gap - (total + gap * (len(ids) - 1))) / 2
    pos = {}
    for a in ids:
        s = sum(p["t"] for p in plan if p[key] == a)
        pos[a] = [y, s, y, y]
        y += s + gap
    return pos
cols = [("i", "Input", 0.0), ("k", "Process", 1.0), ("j", "Grade", 2.0)]
pos = {c[0]: layout(c[0]) for c in cols}
w = 0.05
def ribbon(x0, x1, a, b, t, color):
    m = (x0 + x1) / 2
    v = [(x0, a), (m, a), (m, b), (x1, b), (x1, b + t), (m, b + t), (m, a + t), (x0, a + t), (x0, a)]
    c = [P.MOVETO, P.CURVE4, P.CURVE4, P.CURVE4, P.LINETO, P.CURVE4, P.CURVE4, P.CURVE4, P.CLOSEPOLY]
    ax.add_patch(PathPatch(P(v, c), facecolor=color, alpha=0.35, lw=0))
for a, b, idx in (("i", "k", 0), ("k", "j", 1)):
    pairs = sorted({(p[a], p[b]) for p in plan})
    for s, d in pairs:
        t = sum(p["t"] for p in plan if (p[a], p[b]) == (s, d))
        y0, y1 = pos[a][s][3], pos[b][d][2]
        k = s if a == "k" else d
        ribbon(idx + w, idx + 1 - w, y0, y1, t, COL[procs.index(k)])
        end = b == "j"
        ax.text(idx + (1 - w - 0.03 if end else w + 0.03), (y1 if end else y0) + t / 2,
                f"{t:,.1f}", va="center", ha="right" if end else "left", fontsize=9)
        pos[a][s][3] += t
        pos[b][d][2] += t
for key, name, x in cols:
    for a, (y, s, *_) in pos[key].items():
        ax.add_patch(Rectangle((x - w, y), 2 * w, s, color=COL[procs.index(a)] if key == "k" else "#8a8a8a", lw=0))
        side = {"i": (-w - 0.03, "right"), "j": (w + 0.03, "left"), "k": (0, "center")}[key]
        if key == "k":
            ax.text(x, y - gap * 0.18, f"Process {a}: {s:,.1f} t", ha="center", va="bottom", fontsize=9.5, weight="bold")
        else:
            ax.text(x + side[0], y + s / 2, f"{name} {a}\n{s:,.1f} t", ha=side[1], va="center", fontsize=9.5, weight="bold")
ax.set_xlim(-0.5, 2.5)
ax.set_ylim(max(v[0] + v[1] for d in pos.values() for v in d.values()) + gap * 0.3,
            min(v[0] for d in pos.values() for v in d.values()) - gap * 0.9)
ax.axis("off")
save(fig, "2_optimal_flow.png")

# 3 and 4. what-if runs
sweep = [r for r in read("sweep.csv") if r["result"] == "solved"]
base = float(read("compare.csv")[0]["objective"])
def lines(lever, name, xlabel, file, field, colors, note, up):
    fig, ax = plt.subplots(figsize=(6.6, 3.3))
    nos = sorted({int(r["no"]) for r in sweep if r["lever"] == lever})
    seen = {}
    for n in nos:
        pts = tuple((float(r[field]), float(r["cost"])) for r in sweep if r["lever"] == lever and int(r["no"]) == n)
        seen.setdefault(pts, []).append(n)
    for m, (pts, ns) in enumerate(seen.items()):
        c = colors[m]
        ax.plot(*zip(*pts), color=c, lw=2)
        label = f"{name} {ns[0]}" if len(ns) == 1 else f"{name}s " + " and ".join(map(str, ns)) + " (same line)"
        above = m in up   # put the name above the line end when lines are close
        ax.annotate(label, pts[-1], xytext=(0, 9) if above else (6, 0), textcoords="offset points",
                    va="center", ha="right" if above else "left", fontsize=9.5)
        x0 = [float(r[field]) for r in sweep if r["lever"] == lever and int(r["no"]) == ns[0] and r["pct"] == "100"][0]
        ax.plot([x0], [base], "o", ms=8, color=INK, mec="white", mew=1.5, zorder=5)
    ax.annotate("class data", (x0, base), xytext=note, textcoords="offset points", ha="right" if note[0] < 0 else "left", fontsize=9)
    ax.yaxis.set_major_formatter(lambda v, _: f"{v:,.0f}")
    ax.xaxis.set_major_formatter(lambda v, _: f"{v:,.0f}")
    ax.set_xlabel(xlabel); ax.set_ylabel("Total cost")
    clean(ax)
    save(fig, file)
lines("capacity", "Process", "Capacity of the process (tons of input)", "3_cost_vs_capacity.png", "value",
      [BLUE, ORANGE, "#00b894"], (-7, -15), ())
lines("pulp", "Grade", "Pulp needed for the grade (% of class data)", "4_cost_vs_pulp_needed.png", "pct",
      ["#00b894", "#6a4ce2", "#ee7fac"], (9, -13), (1,))
print("charts written to", OUT)
