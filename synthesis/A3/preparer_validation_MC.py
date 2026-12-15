"""Reference entiere A2 independante, mots A3 et vidage apres un echantillon."""
from pathlib import Path
from decimal import Decimal, ROUND_HALF_UP
import csv,hashlib
root=Path(__file__).resolve().parents[2];out=root/'synthesis/A3/MC_regenerated'
dataset=root/'data/inputs/common_regenerated/common_inputs.csv'
assert hashlib.sha256(dataset.read_bytes()).hexdigest()=='cb3967797de584b88a32d930a547c530d8029124ba48bb6ad87854955f1aaa43'
rows=list(csv.DictReader(dataset.open()))
signals=list(csv.DictReader((out/'A3_RLA_Retimed_signals.csv').open()))
weights=list(csv.DictReader((out/'A3_RLA_Retimed_weights.csv').open()))
assert len(rows)==len(signals)==len(weights)==2000
clip=lambda v:max(-32768,min(32767,v))
def quant(s):return clip(int((Decimal(s)*16384).to_integral_value(rounding=ROUND_HALF_UP)))
def rnd(a,b):return (1 if a>=0 else -1)*((abs(a)+b//2)//b)
def word(s,scale):
 v=Decimal(s)*scale;q=int(v.to_integral_value(rounding=ROUND_HALF_UP));assert abs(v-q)<Decimal('.001');return q
hist=[0]*5;W=[];G=[];vectors=[];previous=[0]*8
for n,(r,s,w) in enumerate(zip(rows,signals,weights)):
 x,d=quant(r['x']),quant(r['d']);hist=[x]+hist[:4];old=W[n-3] if n>=3 else [0]*5
 y=sum(a*b for a,b in zip(hist,old));e=clip(d-clip(rnd(y,16384)))
 sums=[sum(G[j][k] for j in (n-5,n-6,n-7) if j>=0) for k in range(5)]
 new=[clip(rnd(old[k]*65536+sums[k],65536)) for k in range(5)]
 G.append([e*z for z in hist]);W.append(new)
 assert word(s['y_A3_MC'],1<<28)==y and word(s['e_A3_MC'],1<<14)==e,n
 assert all(word(w[f'w{k}_A3_MC'],1<<14)==new[k] for k in range(5)),n
 vectors.append([x,d]+previous);previous=[y>>16,y&65535,e]+new
vectors.append([0,0]+previous)
assert len(vectors)==2001
(out/'vectors.txt').write_text(''.join(' '.join(map(str,v))+'\n' for v in vectors))
print('A3_INTEGER_REFERENCE_PASS: 2000 pairs + explicit zero-fill/flush')
