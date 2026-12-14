"""Reference entiere independante A2 et vecteurs pour sa netlist MC."""
from pathlib import Path
from decimal import Decimal, ROUND_HALF_UP
import csv, hashlib

root=Path(__file__).resolve().parents[2]
out=root/'synthesis/A2/MC_regenerated'
dataset=root/'data/inputs/common_regenerated/common_inputs.csv'
assert hashlib.sha256(dataset.read_bytes()).hexdigest()=='cb3967797de584b88a32d930a547c530d8029124ba48bb6ad87854955f1aaa43'
rows=list(csv.DictReader(dataset.open()))
observed=list(csv.DictReader((out/'A2_signals.csv').open()))
weights=list(csv.DictReader((out/'A2_weights.csv').open()))
assert len(rows)==len(observed)==len(weights)==2000
clip=lambda x:max(-32768,min(32767,x))
def quant(s):return clip(int((Decimal(s)*16384).to_integral_value(rounding=ROUND_HALF_UP)))
def divround(a,b):return (1 if a>=0 else -1)*((abs(a)+b//2)//b)
def word(s,scale):
 v=Decimal(s)*scale; rounded=int(v.to_integral_value(rounding=ROUND_HALF_UP))
 assert abs(v-rounded)<Decimal('.001')
 return rounded
history=[0]*5; W=[]; G=[]; vectors=[]
for n,(r,o,ws) in enumerate(zip(rows,observed,weights)):
 x,d=quant(r['x']),quant(r['d']);history=[x]+history[:4]
 old=W[n-3] if n>=3 else [0]*5
 y=sum(a*b for a,b in zip(history,old))
 e=clip(d-clip(divround(y,16384)))
 g=[e*z for z in history]
 sums=[sum(G[j][k] for j in (n-5,n-6,n-7) if j>=0) for k in range(5)]
 new=[clip(divround(old[k]*65536+sums[k],65536)) for k in range(5)]
 W.append(new);G.append(g)
 assert word(o['y_MC'],1<<28)==y and word(o['e_MC'],1<<14)==e,(n,'signals')
 assert all(word(ws[f'w{k}_MC'],1<<14)==new[k] for k in range(5)),(n,'weights')
 vectors.append([x,d,y>>16,y&65535,e]+new)
(out/'vectors.txt').write_text(''.join(' '.join(map(str,v))+'\n' for v in vectors))
print('A2_INTEGER_REFERENCE_PASS: 2000 y/e and five weight trajectories')
