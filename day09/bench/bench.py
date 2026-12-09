#!/usr/bin/env python3
"""Banc d'essai jour 9.

Mesure, pour chaque langage et chaque solution « mauvais outil » :
  - le temps écoulé du processus complet (CLOCK_MONOTONIC dans bench/rusage_wrap.c, du fork à la sortie)
  - le temps CPU user+sys (getrusage / wait4)
  - la mémoire max (ru_maxrss, en KiB sous Linux)

Les langages s'alternent à chaque ronde pour que le bruit de la machine
touche tout le monde pareil. Chaque exécution est vérifiée (stdout exact).

Python tourne deux fois : python3 et pypy3 (la course de la nuit lance les deux).

En plus, pour C, Rust, Go, Python (python3 et pypy3), JS et Java : calcul seul, fichier déjà
en mémoire, après une boucle de réchauffement dans le même processus
(variable d'environnement AOC_BENCH). Assembleur et COBOL n'ont pas cette
mesure : horloge haute résolution trop lourde à exposer sans libc / en COBOL.
"""
from __future__ import annotations

import json, os, re, statistics, subprocess, sys, time
from datetime import datetime, timezone, timedelta
from pathlib import Path

D = Path(__file__).resolve().parent
DAY = D.parent
P = DAY / "ports"
INP = DAY / "input.txt"
EXPECT = b"7976009703\n8752893467\n"
# Le SQL ne fait que la partie 1.
EXPECT_FOR = {"SQL (sqlite3)": b"7976009703\n"}
B = Path("/tmp/aoc09_bench")
B.mkdir(parents=True, exist_ok=True)

BUILDS = {
    "C (gcc -O2)":          ["gcc", "-O2", "-o", str(B / "c"), str(P / "c/solve.c"), "-lm"],
    "Rust (rustc -O3)":     ["rustc", "-C", "opt-level=3", "-o", str(B / "rust"), str(P / "rust/solve.rs")],
    "Go (go build)":        ["go", "build", "-o", str(B / "go"), str(P / "go/solve.go")],
    "Assembleur (NASM)":    ["sh", "-c", f"nasm -f elf64 -o {B}/asm.o {P}/asm/solve.asm && ld -o {B}/asm {B}/asm.o"],
    "COBOL (GnuCOBOL -O2)": ["cobc", "-x", "-O2", "-free", "-o", str(B / "cobol"), str(P / "cobol/solve.cob")],
    "Java (javac)":         ["javac", "-d", str(B / "java"), str(P / "java/Solve.java")],
}

FLAGS = {
    "C (gcc -O2)":          "gcc -O2 (-lm)",
    "Rust (rustc -O3)":     "rustc -C opt-level=3",
    "Go (go build)":        "go build (GOFLAGS=-trimpath, GOCACHE vidé à chaque mesure de compilation)",
    "Assembleur (NASM)":    "nasm -f elf64 && ld (aucun libc, binaire statique)",
    "COBOL (GnuCOBOL -O2)": "cobc -x -O2 -free",
    "Java (javac)":         "javac, puis java (flags JVM par défaut, mixed mode)",
    "JavaScript (Node)":    "node (flags par défaut)",
    "Python (best.py)":     "python3 (flags par défaut)",
    "Python (best.py, pypy3)": "pypy3 (flags par défaut)",
    "SQL (sqlite3)":        "sqlite3 :memory: + .read (partie 1 seulement : CTE récursive, une ligne = un balayage Jacobi de la règle « exactement 2 sur 4 » sur un blob de 2N arêtes, sous-requête corrélée + group_concat ordonné ; 23 balayages)",
    "awk":                  "awk -f (mawk), les deux parties : même propagation + anti-boucle + retour arrière que les ports (tableaux associatifs, doubles exacts < 2^53)",
}

RUNS = {
    "C (gcc -O2)":          [str(B / "c"), str(INP)],
    "Rust (rustc -O3)":     [str(B / "rust"), str(INP)],
    "Go (go build)":        [str(B / "go"), str(INP)],
    "Assembleur (NASM)":    [str(B / "asm"), str(INP)],
    "COBOL (GnuCOBOL -O2)": [str(B / "cobol"), str(INP)],
    "Java (javac)":         ["java", "-cp", str(B / "java"), "Solve", str(INP)],
    "JavaScript (Node)":    ["node", str(P / "javascript/solve.js"), str(INP)],
    "Python (best.py)":     ["python3", str(DAY / "best.py"), str(INP)],
    "Python (best.py, pypy3)": ["pypy3", str(DAY / "best.py"), str(INP)],
    "SQL (sqlite3)":        ["sh", "-c", f"sqlite3 :memory: '.read {DAY}/wrong-tool/solve.sql' < {INP}"],
    "awk":                  ["awk", "-f", str(DAY / "wrong-tool/parlor.awk"), str(INP)],
}

INNER = {
    "C (gcc -O2)":          [str(B / "c"), str(INP)],
    "Rust (rustc -O3)":     [str(B / "rust"), str(INP)],
    "Go (go build)":        [str(B / "go"), str(INP)],
    "Java (javac)":         ["java", "-cp", str(B / "java"), "Solve", str(INP)],
    "JavaScript (Node)":    ["node", str(P / "javascript/solve.js"), str(INP)],
    "Python (best.py)":     ["python3", str(DAY / "best.py"), str(INP)],
    "Python (best.py, pypy3)": ["pypy3", str(DAY / "best.py"), str(INP)],
}
INNER_NOTE = (
    "fichier déjà lu en mémoire ; découpage de la grille 140 × 140 + partie 1 (propagation « exactement 2 sur 4 ») "
    "+ partie 2 (propagation + anti-boucle, recherche si besoin) + les deux sommes ; tout est refait à chaque itération ; "
    "réchauffement puis médiane de N itérations individuelles ; "
    "chaque itération doit reproduire la même réponse"
)
INNER_SKIP = {
    "Assembleur (NASM)": "horloge haute résolution à exposer sans libc (clock_gettime + tri), pas fait pour rester simple",
    "COBOL (GnuCOBOL -O2)": "chronométrage nanoseconde mal commode en COBOL standard, pas fait pour rester simple",
    "SQL (sqlite3)": "processus unique par requête, pas une boucle in-process du même calcul",
    "awk": "pas ajouté : ce serait un autre programme que le script publié",
}

env = dict(os.environ, GOCACHE="/tmp/aoc09_gocache", GOFLAGS="-trimpath")
# Le mode banc d'essai interne ne doit pas fuiter dans les mesures « processus complet ».
env.pop("AOC_BENCH", None)


def which(cmd0: str) -> str:
    r = subprocess.run(["bash", "-lc", f"command -v {cmd0}"], stdout=subprocess.PIPE, text=True)
    return r.stdout.strip()


def first_line(cmd, *, stderr=False) -> str:
    r = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, env=env)
    out = (r.stdout + "\n" + r.stderr).strip() if not stderr else (r.stderr or r.stdout).strip()
    # Toujours combiner : javac -version et java -version varient entre stdout et stderr.
    out = (r.stdout + "\n" + r.stderr).strip()
    return out.splitlines()[0] if out else ""


def collect_versions() -> dict:
    return {
        "C (gcc -O2)":          first_line(["gcc", "--version"]),
        "Rust (rustc -O3)":     first_line(["rustc", "--version"]),
        "Go (go build)":        first_line(["go", "version"]),
        "Assembleur (NASM)":    first_line(["nasm", "-v"]) + " ; " + first_line(["ld", "--version"]),
        "COBOL (GnuCOBOL -O2)": first_line(["cobc", "--version"]),
        "Java (javac)":         first_line(["javac", "-version"], stderr=True)
                                + " ; "
                                + first_line(["java", "-version"], stderr=True),
        "JavaScript (Node)":    "Node " + first_line(["node", "--version"]),
        "Python (best.py)":     first_line(["python3", "--version"]),
        "Python (best.py, pypy3)": " ".join(subprocess.run(["pypy3", "--version"], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True).stdout.split()),
        "SQL (sqlite3)":        "sqlite3 " + first_line(["sqlite3", "--version"]),
        "awk":                  first_line(["awk", "-W", "version"], stderr=True) or first_line(["awk", "--version"]),
    }


WRAP = B / "rusage_wrap"
META = B / "meta.txt"
WRAP_SRC = D / "rusage_wrap.c"

def build_wrap():
    """Petit superviseur C : wait4 honnête (un wait4 depuis Python gonfle la RSS)."""
    r = subprocess.run(["gcc", "-O2", "-o", str(WRAP), str(WRAP_SRC)],
                       stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if r.returncode != 0:
        raise SystemExit(f"ERREUR compilation rusage_wrap: {r.stderr!r}")


def run_with_rusage(cmd, *, env=env, check=None, wrap=True):
    """Lance cmd, vérifie stdout, retourne elapsed_s, cpu_s, max_rss_kib, stderr.

    Par défaut, un superviseur C très petit fait le fork/exec/wait4 : le temps
    écoulé, le CPU et la RSS sont ceux du processus cible, pas du harnais Python.
    (Depuis Python, ru_maxrss compte aussi le clone de l'interpréteur avant exec.)
    wrap=False : lancement direct, pour le banc « calcul seul » (AOC_BENCH).
    """
    if wrap:
        r = subprocess.run(
            [str(WRAP), str(META), *cmd],
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, env=env,
        )
        stdout, stderr = r.stdout, r.stderr
        try:
            elapsed_ns, cpu_ns, rss, exitcode = META.read_text().split()
        except FileNotFoundError:
            raise SystemExit(f"ERREUR meta absent {cmd}: code={r.returncode} stderr={stderr[:400]!r}")
        elapsed = int(elapsed_ns) / 1e9
        cpu = int(cpu_ns) / 1e9
        rss = int(rss)
        if r.returncode != 0 or int(exitcode) != 0 or (check is not None and stdout != check):
            raise SystemExit(
                f"ERREUR {cmd}: code={r.returncode} exit={exitcode} stdout={stdout!r} stderr={stderr[:400]!r}"
            )
        return elapsed, cpu, rss, stderr

    t0 = time.perf_counter()
    r = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, env=env)
    elapsed = time.perf_counter() - t0
    if r.returncode != 0 or (check is not None and r.stdout != check):
        raise SystemExit(f"ERREUR {cmd}: code={r.returncode} stdout={r.stdout!r} stderr={r.stderr[:400]!r}")
    return elapsed, 0.0, 0, r.stderr


def timed_build(cmd):
    t = time.perf_counter()
    r = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, env=env)
    dt = time.perf_counter() - t
    if r.returncode != 0:
        raise SystemExit(f"ERREUR compilation {cmd}: {r.returncode} {r.stderr!r}")
    return dt


def parse_bench_line(stderr: bytes) -> dict:
    text = stderr.decode("utf-8", "replace")
    m = re.search(
        r"BENCH median_ns=(?P<median>\d+) min_ns=(?P<min>\d+) max_ns=(?P<max>\d+) "
        r"mean_ns=(?P<mean>\d+) n=(?P<n>\d+) warmup=(?P<warmup>\d+)",
        text,
    )
    if not m:
        raise SystemExit(f"ligne BENCH introuvable dans stderr: {text!r}")
    d = {k: int(v) for k, v in m.groupdict().items()}
    return {
        "median_us": d["median"] / 1e3,
        "min_us": d["min"] / 1e3,
        "max_us": d["max"] / 1e3,
        "mean_us": d["mean"] / 1e3,
        "n": d["n"],
        "warmup": d["warmup"],
        "note": INNER_NOTE,
    }


def stats_ms(values):
    return {
        "min_ms": min(values) * 1e3,
        "median_ms": statistics.median(values) * 1e3,
        "max_ms": max(values) * 1e3,
        "n": len(values),
    }


def stats_num(values, key):
    return {"min": min(values), "median": statistics.median(values), "max": max(values), "n": len(values), "unit": key}


def draw_plot(res, dest: Path):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    groups = {
        "natif compilé": ["Assembleur (NASM)", "C (gcc -O2)", "Rust (rustc -O3)", "Go (go build)", "COBOL (GnuCOBOL -O2)"],
        "machine virtuelle": ["Java (javac)", "Python (best.py)", "Python (best.py, pypy3)", "JavaScript (Node)"],
        "mauvais outil": ["SQL (sqlite3)", "awk"],
    }
    colors = {"natif compilé": "#1f4e79", "machine virtuelle": "#c45911", "mauvais outil": "#548235"}
    short = {
        "Assembleur (NASM)": "ASM",
        "C (gcc -O2)": "C",
        "Rust (rustc -O3)": "Rust",
        "Go (go build)": "Go",
        "COBOL (GnuCOBOL -O2)": "COBOL",
        "Java (javac)": "Java",
        "Python (best.py)": "Python",
        "Python (best.py, pypy3)": "PyPy",
        "JavaScript (Node)": "JS",
        "SQL (sqlite3)": "SQL",
        "awk": "awk",
    }
    fig, ax = plt.subplots(figsize=(9.5, 6.2), dpi=140)
    for group, keys in groups.items():
        xs, ys, labels = [], [], []
        for k in keys:
            if k not in res["run"]:
                continue
            xs.append(res["run"][k]["elapsed"]["median_ms"])
            ys.append(res["run"][k]["max_rss_kib"]["median"])
            labels.append(short[k])
        ax.scatter(xs, ys, s=70, color=colors[group], label=group, zorder=3)
        offsets = {"Rust": (-32, 4), "C": (6, -12), "JS": (6, 8), "Java": (8, -12), "Go": (6, -12), "awk": (6, 8),
                   "pipeline": (6, 6), "SQL": (6, 6), "COBOL": (6, 6)}
        for x, y, lab in zip(xs, ys, labels):
            dx, dy = offsets.get(lab, (6, 5))
            ax.annotate(lab, (x, y), textcoords="offset points", xytext=(dx, dy),
                        fontsize=8, color=colors[group])
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xlabel("Temps écoulé médian du processus complet (ms)")
    ax.set_ylabel("Mémoire max médiane — RSS (KiB)")
    ax.set_title("Jour 9 — efficacité temps vs mémoire\nDay 9 — wall time vs peak RSS  (plus bas à gauche = mieux / better)")
    ax.grid(True, which="both", ls=":", alpha=0.5)
    ax.legend(loc="upper left", framealpha=0.92)
    fig.tight_layout()
    fig.savefig(dest)
    plt.close(fig)


def main():
    build_rounds = int(sys.argv[1]) if len(sys.argv) > 1 else 5
    rounds, per = (int(sys.argv[2]), int(sys.argv[3])) if len(sys.argv) > 3 else (7, 10)
    # Valeurs officielles du banc « calcul seul ». On les passe explicitement
    # au sous-processus ; on ne lit pas l'environnement du harnais (un essai
    # précédent pourrait y avoir laissé un N trop petit).
    warmup_inner = 300    # le calcul dure ~1 ms en natif : 300 itérations de réchauffement (JIT Java / Node)
    n_inner = 500
    # Python : ~100 ms par itération ; PyPy a besoin de réchauffer son JIT.
    inner_iters = {"Python (best.py)": (3, 15), "Python (best.py, pypy3)": (30, 50)}
    # Le SQL prend ~3 s par exécution : 2 par ronde (14 en tout) au lieu de 10.
    global PER
    PER = {"SQL (sqlite3)": 2}

    load0 = os.getloadavg()
    nproc = os.cpu_count()
    print(f"Machine : {nproc} cœurs, charge au départ {load0}", flush=True)
    if load0[0] > nproc * 0.5:
        print("ATTENTION : charge élevée, les langages sont entrelacés.", flush=True)

    (B / "java").mkdir(parents=True, exist_ok=True)
    build_wrap()

    versions = collect_versions()
    print("Versions :")
    for k, v in versions.items():
        print(f"  {k}: {v}")

    bt = {k: [] for k in BUILDS}
    for _ in range(build_rounds):
        for k, cmd in BUILDS.items():
            if k.startswith("Go"):
                subprocess.run(["rm", "-rf", "/tmp/aoc09_gocache"])
            if k.startswith("Java"):
                (B / "java").mkdir(parents=True, exist_ok=True)
            bt[k].append(timed_build(cmd))

    # Réchauffement + vérification (processus complet, pas AOC_BENCH).
    errors = 0
    for k, cmd in RUNS.items():
        run_with_rusage(cmd, check=EXPECT_FOR.get(k, EXPECT))

    elapsed, cpu, rss = ({k: [] for k in RUNS} for _ in range(3))
    for _ in range(rounds):
        for k, cmd in RUNS.items():
            for _ in range(PER.get(k, per)):
                e, c, m, _ = run_with_rusage(cmd, check=EXPECT_FOR.get(k, EXPECT))
                elapsed[k].append(e)
                cpu[k].append(c)
                rss[k].append(m)

    inner = {}
    for k, cmd in INNER.items():
        wu, nn = inner_iters.get(k, (warmup_inner, n_inner))
        inner_env = dict(env, AOC_BENCH="1", AOC_BENCH_WARMUP=str(wu), AOC_BENCH_N=str(nn))
        _, _, _, stderr = run_with_rusage(cmd, env=inner_env, check=EXPECT, wrap=False)
        inner[k] = parse_bench_line(stderr)

    load1 = os.getloadavg()
    tz = timezone(timedelta(hours=-5), name="America/Toronto")
    # L'horloge de la boîte est déjà en heure de Toronto ; on l'étiquette clairement.
    now = datetime.now().astimezone()

    res = {
        "meta": {
            "when": now.isoformat(timespec="seconds"),
            "tz_label": "America/Toronto",
            "nproc": nproc,
            "load_before": list(load0),
            "load_after": list(load1),
            "rounds": rounds,
            "per_round": per,
            "n_run": rounds * per,
            "wall": "CLOCK_MONOTONIC autour du fork/exec/wait4 d un petit superviseur C (bench/rusage_wrap.c) : processus cible seul, hors harnais Python",
            "cpu": "ru_utime + ru_stime du processus cible, via wait4 dans le superviseur C",
            "max_rss": "ru_maxrss du processus cible (KiB, Linux), via wait4 dans le superviseur C ; un wait4 depuis Python gonfle ce chiffre (clone de l interpréteur avant exec)",
            "inner": INNER_NOTE,
            "inner_warmup": warmup_inner,
            "inner_n": n_inner,
            "inner_iters_override": {k: {"warmup": a, "n": b} for k, (a, b) in inner_iters.items()},
            "input_lines": len(INP.read_text().splitlines()) if INP.exists() else None,
            "input_bytes": INP.stat().st_size if INP.exists() else None,
        },
        "versions": versions,
        "flags": FLAGS,
        "build": {k: stats_ms(v) for k, v in bt.items()},
        "run": {
            k: {
                "elapsed": stats_ms(elapsed[k]),
                "cpu": stats_ms(cpu[k]),
                "max_rss_kib": {
                    "min": min(rss[k]),
                    "median": statistics.median(rss[k]),
                    "max": max(rss[k]),
                    "n": len(rss[k]),
                    "unit": "KiB",
                },
            }
            for k in RUNS
        },
        "inner": inner,
        "inner_skipped": INNER_SKIP,
        "errors": errors,
    }
    out = D / "results.json"
    out.write_text(json.dumps(res, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    plot = D / "efficacite.png"
    draw_plot(res, plot)

    def fmt_row(k, v):
        e, c, m = v["elapsed"], v["cpu"], v["max_rss_kib"]
        inn = res["inner"].get(k)
        inn_s = f"{inn['median_us']:8.2f} µs" if inn else "        —"
        return (f"  {k:24s} {e['median_ms']:7.2f} {e['min_ms']:7.2f} {e['max_ms']:7.2f} "
                f"{c['median_ms']:7.2f} {m['median']:8.0f}  {inn_s}")

    print("\nCompilation (ms)       min    médiane")
    for k, v in res["build"].items():
        print(f"  {k:22s} {v['min_ms']:7.0f} {v['median_ms']:8.0f}")
    print("\nProcessus complet          écoulé méd/min/max     CPU méd  RSS méd  calcul seul")
    print("                          (ms)                    (ms)     (KiB)    (médiane)")
    for k, v in sorted(res["run"].items(), key=lambda kv: kv[1]["elapsed"]["median_ms"]):
        print(fmt_row(k, v))
    print(f"\nErreurs : {errors}")
    print(f"Écrit : {out}")
    print(f"Graphique : {plot}")
    print(f"Charge après : {load1}")


if __name__ == "__main__":
    main()
