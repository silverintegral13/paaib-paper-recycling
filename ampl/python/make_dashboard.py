"""Builds the Q1 dashboard from paper.dat and the csv files written by AMPL.
dashboard/Q1_dashboard.html  the page (also index.html on GitHub)
dashboard/data.json          class data, fetched by the Colab notebook
dashboard/saved_runs.json    saved AMPL runs, used when the notebook is not open"""
import csv, json, re
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent
PAGE = "https://silverintegral13.github.io/paaib-paper-recycling/"
COLAB = "https://colab.research.google.com/github/silverintegral13/paaib-paper-recycling/blob/main/Q1_Paper_Recycling.ipynb"
def read(n):
    with open(BASE / "csv" / n) as f:
        return list(csv.DictReader(f))

# ---- class data from paper.dat
dat = re.sub(r"#.*", "", (BASE / "paper.dat").read_text())
def param(name):
    body = re.search(rf"param {name} :=(.*?);", dat, re.S)[1].split()
    return [float(v) if "." in v else int(v) for v in body[1::2]]
fc = [r.split() for r in re.search(r"param FC:(.*?);", dat, re.S)[1].strip().splitlines()[1:]]
base = {n: param(n) for n in ("PC", "CI", "E", "K", "CP", "D")}
base["FC"] = [[int(v) for v in r[1:]] for r in fc]

# ---- saved AMPL runs. The name of a run is what differs from the class data.
num = lambda v: f"{float(v):.10g}"
plan = lambda rows: [[int(r["input"]), int(r["process"]), int(r["grade"]), float(r["tons"])] for r in rows if float(r["tons"]) > 1e-6]
moved = {}
for r in read("sweep_plan.csv"):
    moved.setdefault((r["lever"], r["no"], r["pct"]), []).append(r)
runs = {"": dict(cost=float(read("compare.csv")[0]["objective"]), x=plan(read("x_plan.csv")),
                 v=[abs(float(r["shadow_price"])) for r in read("process.csv")],
                 u=[float(r["marginal_cost"]) for r in read("grade.csv")])}
for r in read("sweep.csv"):
    if r["pct"] != "100":
        ok = r["result"] == "solved"
        runs[("K" if r["lever"] == "capacity" else "D") + r["no"] + "=" + num(r["value"])] = dict(
            cost=float(r["cost"]) if ok else None, x=plan(moved.get((r["lever"], r["no"], r["pct"]), [])), v=None, u=None)

out = BASE / "dashboard"; out.mkdir(exist_ok=True)
data = dict(base=base, runs=runs, compare=read("compare.csv"),
            inputs=["box board", "tissue paper", "newsprint", "book paper"], processes=["de-inking", "asphalt dispersion"])
html = (Path(__file__).parent / "dashboard_template.html").read_text()
html = html.replace("__DATA__", json.dumps(data, separators=(",", ":"))).replace("__COLAB__", COLAB).replace("__PAGE__", PAGE)
(out / "Q1_dashboard.html").write_text(html)
(out / "data.json").write_text(json.dumps(base, indent=1))
if not (out / "saved_runs.json").exists():      # keep a newer file written by the notebook
    (out / "saved_runs.json").write_text(json.dumps(runs, separators=(",", ":")))
print("written", out)
