# builds every benchmark in nili, c (cc -O2) and rust (-C opt-level=3), checks they all print the same, then
# measures each with hyperfine: median wall time, peak memory and instructions.
# usage, from the repo root: python3 bench/run.py [names...]   env: NILI, BENCH_OUT, RUNS
import json, os, subprocess, sys

names = sys.argv[1:] or ['fib', 'sieve', 'sum', 'push', 'strings', 'map', 'sort', 'nbody', 'trees', 'matmul']
out = os.environ.get('BENCH_OUT', '/tmp/nili-bench')
nili = os.environ.get('NILI', 'build/nili')
runs = os.environ.get('RUNS', '5')
os.makedirs(out, exist_ok=True)

def build(n):
    subprocess.run([nili, 'build', f'bench/nili/{n}.nili', '-o', f'{out}/nili_{n}'], check=True)
    subprocess.run(['cc', '-O2', '-o', f'{out}/c_{n}', f'bench/c/{n}.c', '-lm'], check=True)
    subprocess.run(['rustc', '-C', 'opt-level=3', '-o', f'{out}/rust_{n}', f'bench/rust/{n}.rs'], check=True,
                   stderr=subprocess.DEVNULL)

def measure(exe):
    j = f'{exe}.json'
    subprocess.run(['hyperfine', '-N', '-w', '1', '-r', runs, '--export-json', j, exe], check=True,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    s = json.load(open(j))['results'][0]['summary']
    return (s['time_wall_clock']['median'] * 1000, s['memory_peak_resident']['median'] / 2**20,
            s['instructions']['median'] / 1e6)

print(f"{'bench':8} {'nili ms':>9} {'c ms':>9} {'rust ms':>9} {'x c':>6} | {'nili MB':>8} {'c MB':>8} {'rust MB':>8} | {'nili Mi':>9} {'c Mi':>9}")
for n in names:
    build(n)
    want = subprocess.run([f'{out}/c_{n}'], capture_output=True, text=True).stdout
    for lang in ['nili', 'rust']:
        got = subprocess.run([f'{out}/{lang}_{n}'], capture_output=True, text=True).stdout
        if got != want:
            sys.exit(f'{n}: {lang} prints {got!r}, c prints {want!r}')
    r = {lang: measure(f'{out}/{lang}_{n}') for lang in ['nili', 'c', 'rust']}
    print(f"{n:8} {r['nili'][0]:9.1f} {r['c'][0]:9.1f} {r['rust'][0]:9.1f} {r['nili'][0] / r['c'][0]:6.2f} | "
          f"{r['nili'][1]:8.1f} {r['c'][1]:8.1f} {r['rust'][1]:8.1f} | {r['nili'][2]:9.0f} {r['c'][2]:9.0f}", flush=True)
