"""Convert the frozen MATLAB/MC CSV into exact fixed-point simulator words."""
import csv
from decimal import Decimal, ROUND_HALF_EVEN
from pathlib import Path
import sys

root = Path(__file__).resolve().parents[2]
dest = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).with_name('simulation')
dest.mkdir(parents=True, exist_ok=True)
source = Path(sys.argv[2]) if len(sys.argv) > 2 else root/'data/csv'
rows = list(csv.DictReader((source/'A0_FIR_signals.csv').open()))
assert len(rows) == 2000
def word(text, frac, bits):
    scaled = Decimal(text) * (1 << frac)
    exact = int(scaled.to_integral_value(rounding=ROUND_HALF_EVEN))
    assert abs(scaled-exact) < Decimal('0.001'), 'CSV does not identify a fixed-point word'
    assert -(1 << (bits-1)) <= exact < (1 << (bits-1))
    return f'{exact & ((1 << bits)-1):0{(bits+3)//4}x}'
for name, col, frac, bits in [('input.hex','x',14,16), ('expected.hex','y_matlab',28,36)]:
    (dest/name).write_text('\n'.join(word(r[col], frac, bits) for r in rows)+'\n')
samples=[int((Decimal(r['x'])*(1<<14)).to_integral_value()) for r in rows]
coefs=list(csv.DictReader((source/'A0_FIR_coefficients.csv').open()))
w=[int((Decimal(coefs[0][f'w{k}_matlab'])*(1<<14)).to_integral_value()) for k in range(5)]
samples += [0]*8 + [-32768,32767,0,1,-1,16384,-16384,32766]*7
expected=[sum(w[k]*samples[n-k] for k in range(5) if n>=k) for n in range(len(samples))]
assert all(word(rows[n]['y_matlab'],28,36)==f'{expected[n]&((1<<36)-1):09x}' for n in range(2000))
(dest/'input.hex').write_text('\n'.join(f'{v&65535:04x}' for v in samples)+'\n')
(dest/'expected.hex').write_text('\n'.join(f'{v&((1<<36)-1):09x}' for v in expected)+'\n')
print('A0_VALIDATION_WORDS=2000 official + 64 boundary/history vectors')
