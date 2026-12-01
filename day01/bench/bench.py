#!/usr/bin/env python3
"""Banc d'essai jour 1 : compile chaque port dans /tmp (jetable), puis mesure l'exécution
de bout en bout (lancement du processus inclus), en alternant les langages à chaque ronde
pour que le bruit de la machine touche tout le monde pareil. Chaque exécution est vérifiée."""
import os, statistics, subprocess, sys, time, json
D = os.path.dirname(os.path.abspath(__file__)); DAY = os.path.dirname(D); P = os.path.join(DAY, "ports")
INP = os.path.join(DAY, "input.txt"); EXPECT = b"228101132\n82294380\n"
B = "/tmp/aoc01_bench"; os.makedirs(B, exist_ok=True)
BUILDS = {
    "C (gcc -O2)":          ["gcc", "-O2", "-o", f"{B}/c", f"{P}/c/solve.c"],
    "Rust (rustc -O3)":     ["rustc", "-C", "opt-level=3", "-o", f"{B}/rust", f"{P}/rust/solve.rs"],
    "Go (go build)":        ["go", "build", "-o", f"{B}/go", f"{P}/go/solve.go"],
    "Assembleur (NASM)":    ["sh", "-c", f"nasm -f elf64 -o {B}/asm.o {P}/asm/solve.asm && ld -o {B}/asm {B}/asm.o"],
    "COBOL (GnuCOBOL -O2)": ["cobc", "-x", "-O2", "-free", "-o", f"{B}/cobol", f"{P}/cobol/solve.cob"],
}
RUNS = {
    "C (gcc -O2)": [f"{B}/c", INP], "Rust (rustc -O3)": [f"{B}/rust", INP], "Go (go build)": [f"{B}/go", INP],
    "Assembleur (NASM)": [f"{B}/asm", INP], "COBOL (GnuCOBOL -O2)": [f"{B}/cobol", INP],
    "JavaScript (Node)": ["node", f"{P}/javascript/solve.js", INP],
    "Python (best.py)": ["python3", f"{DAY}/best.py", INP],
    "SQL (sqlite3)": ["sh", "-c", f"sqlite3 :memory: '.read {DAY}/wrong-tool/solve.sql' < {INP}"],
    "Pipeline Unix": ["bash", f"{DAY}/wrong-tool/pipeline.sh", INP],
    "awk": ["awk", "-f", f"{DAY}/wrong-tool/oneliner.awk", INP],
}
env = dict(os.environ, GOCACHE="/tmp/aoc01_gocache", GOFLAGS="-trimpath")
def timed(cmd, check=None):
    t = time.perf_counter(); r = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, env=env); dt = time.perf_counter() - t
    if r.returncode != 0 or (check is not None and r.stdout != check): raise SystemExit(f"ERREUR {cmd}: {r.returncode} {r.stdout!r}")
    return dt
build_rounds = int(sys.argv[1]) if len(sys.argv) > 1 else 5
rounds, per = (int(sys.argv[2]), int(sys.argv[3])) if len(sys.argv) > 3 else (7, 20)
# Compilation : Go en cache froid à chaque fois (on vide GOCACHE) pour comparer des compilations complètes.
bt = {k: [] for k in BUILDS}
for _ in range(build_rounds):
    for k, cmd in BUILDS.items():
        if k.startswith("Go"): subprocess.run(["rm", "-rf", "/tmp/aoc01_gocache"])
        bt[k].append(timed(cmd))
rt = {k: [] for k in RUNS}; errors = 0
for k, cmd in RUNS.items(): timed(cmd, EXPECT)  # réchauffement + vérification
for _ in range(rounds):
    for k, cmd in RUNS.items():  # alternance A, B, C… à chaque ronde
        for _ in range(per): rt[k].append(timed(cmd, EXPECT))
res = {"build": {k: {"min_ms": min(v)*1e3, "median_ms": statistics.median(v)*1e3, "n": len(v)} for k, v in bt.items()},
       "run": {k: {"min_ms": min(v)*1e3, "median_ms": statistics.median(v)*1e3, "max_ms": max(v)*1e3, "n": len(v)} for k, v in rt.items()},
       "errors": errors, "load": os.getloadavg(), "nproc": os.cpu_count()}
json.dump(res, open(os.path.join(D, "results.json"), "w"), indent=2, ensure_ascii=False)
print("Compilation (ms)       min    médiane")
for k, v in res["build"].items(): print(f"  {k:22s} {v['min_ms']:7.0f} {v['median_ms']:8.0f}")
print("Exécution bout en bout (ms)   min  médiane   max   n")
for k, v in sorted(res["run"].items(), key=lambda kv: kv[1]["median_ms"]): print(f"  {k:24s} {v['min_ms']:6.2f} {v['median_ms']:7.2f} {v['max_ms']:7.2f} {v['n']}")
