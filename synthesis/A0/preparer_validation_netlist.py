"""Prepare exact simulator words from the MATLAB reference and the five FIR coefficients."""
import argparse
import csv
from decimal import Decimal, ROUND_HALF_EVEN
from pathlib import Path

root = Path(__file__).resolve().parents[2]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('output', type=Path, nargs='?', default=Path(__file__).with_name('simulation'))
parser.add_argument('--dataset', choices=('historical', 'common'), default='historical')
args = parser.parse_args()

if args.dataset == 'historical':
    data = root / 'data/csv'
else:
    data = root / 'synthesis/A0/common_regenerated'
    if not (data / 'A0_FIR_signals.csv').is_file():
        data = root / 'Remise/Preuves/01_CSV'

def read_csv(name):
    with (data / name).open(encoding='utf-8-sig', newline='') as stream:
        return list(csv.DictReader(stream))

def fixed_integer(text, fraction, bits):
    scaled = Decimal(text) * (1 << fraction)
    exact = int(scaled.to_integral_value(rounding=ROUND_HALF_EVEN))
    if abs(scaled - exact) >= Decimal('0.001') or not -(1 << (bits-1)) <= exact < (1 << (bits-1)):
        raise ValueError(f'Invalid fixed-point sample: {text}')
    return exact

def write_words(filename, values, bits):
    mask = (1 << bits) - 1
    width = (bits + 3) // 4
    words = (f'{value & mask:0{width}x}' for value in values)
    (args.output / filename).write_text('\n'.join(words) + '\n', encoding='ascii')

rows = read_csv('A0_FIR_signals.csv')
if len(rows) != 2000:
    raise ValueError('The reference must contain 2000 rows.')
coefficients = read_csv('A0_FIR_coefficients.csv')[0]
weights = [fixed_integer(coefficients[f'w{k}_matlab'], 14, 16) for k in range(5)]
samples = [fixed_integer(row['x'], 14, 16) for row in rows]
samples += [0] * 8 + [-32768, 32767, 0, 1, -1, 16384, -16384, 32766] * 7
expected = [sum(weights[k] * samples[n-k] for k in range(min(5, n+1))) for n in range(len(samples))]
reference = [fixed_integer(row['y_matlab'], 28, 36) for row in rows]
if expected[:len(rows)] != reference:
    raise ValueError('The integer FIR disagrees with the MATLAB reference.')
args.output.mkdir(parents=True, exist_ok=True)
write_words('input.hex', samples, 16)
write_words('expected.hex', expected, 36)
print(f'{len(samples)} vectors prepared ({args.dataset}).')
