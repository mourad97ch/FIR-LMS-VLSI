from pathlib import Path
import csv
import math
import re

root = Path(__file__).resolve().parents[1]

def rows(name):
    with (root / '01_CSV' / name).open(encoding='utf-8-sig', newline='') as stream:
        return list(csv.DictReader(stream))

signals = rows('A3_RLA_Retimed_signals.csv')
weights = rows('A3_RLA_Retimed_weights.csv')
p1 = rows('Chapter11_P1_ROUND_SAT_signals.csv')
edges = rows('A3_retiming_edges.csv')
architectures = {row['architecture']: row for row in rows('A0_A3_comparison.csv')}
assert len(signals) == len(weights) == len(p1) == 2000
assert [r['n'] for r in signals] == [r['n'] for r in weights] == [r['n'] for r in p1]
mse = math.fsum((float(row['y_A2_MC']) - float(row['y_A3_MC'])) ** 2 for row in signals) / len(signals)
weight_error = max(abs(float(row[f'w{i}_A2_MC']) - float(row[f'w{i}_A3_MC']))
                   for row in weights for i in range(5))
for row in signals:
    assert math.isclose(float(row['time_A3_s']) - float(row['time_s']), 50e-9, abs_tol=1e-15)
snr = 10 * math.log10(math.fsum(float(row['y_HP']) ** 2 for row in p1)
                     / math.fsum((float(row['y_HP']) - float(row['y_fixed'])) ** 2 for row in p1))
gain = 100 * (1 - float(architectures['A3']['critical_path_ns'])
              / float(architectures['A2']['critical_path_ns']))
for row in edges:
    weight = int(row['w_A3'])
    assert weight >= 0
    assert weight == int(row['w_A2_boundary_aligned']) + int(row['r_destination']) - int(row['r_source'])
report = (root / '03_TIMING_RESOURCES/Chapter11_P1_timing_summary.rpt').read_text(encoding='utf-8')
wns = float(re.search(r'^\s*clk\s+(-?\d+\.\d+)\s', report, re.MULTILINE).group(1))
source = re.search(r'^\s*Source:\s+(.+)$', report, re.MULTILINE).group(1)
target = re.search(r'^\s*Destination:\s+(.+)$', report, re.MULTILINE).group(1)
delay = float(re.search(r'Data Path Delay:\s+(\d+\.\d+)ns', report).group(1))
assert mse == weight_error == 0
assert wns == 9.609 and delay == 3.334
assert abs(snr - 57.8477717592) < 1e-8
assert abs(gain - 68.0498322952) < 1e-8
print(f'CC1 MSE_y={mse:g}, E_wmax={weight_error:g}, retard=50 ns')
print(f'CC2 WNS={wns:+.3f} ns, délai={delay:.3f} ns, chemin {source} → {target}')
print(f'CC3 Gain du chemin à la cible={gain:.6f} %')
print(f'CC4 SNRq={snr:.9f} dB')
print(f'CC5 {len(edges)} arêtes, zéro violation')
