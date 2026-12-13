"""Consolide uniquement les preuves MC executees, sans supposer un PASS timing."""
from pathlib import Path
import csv,hashlib,json,re
root=Path(__file__).resolve().parents[2];folder=root/'synthesis/A1/MC_regenerated'
def read(name):return (folder/name).read_text(encoding='utf-8-sig',errors='replace')
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
assert 'A1_MC_NETLIST_PASS_REFERENCE' in read('A1_MC_netlist_check.log')
rows=list(csv.DictReader((folder/'A1_MC_netlist_results.csv').open()))
assert len(rows)==2000 and all(r['equal']=='1' for r in rows)
def path(name):
 t=read(name)
 return {'source':re.search(r'Source:\s+([^\r\n]+)',t)[1].strip(),
         'destination':re.search(r'Destination:\s+([^\r\n]+)',t)[1].strip(),
         'requirement_ns':float(re.search(r'Requirement:\s+([\d.]+)ns',t)[1]),
         'data_delay_ns':float(re.search(r'Data Path Delay:\s+([\d.]+)ns',t)[1]),
         'slack_ns':float(re.search(r'Slack \([^)]*\)\s*:\s+(-?[\d.]+)ns',t)[1])}
t=read('A1_MC_timing_summary.rpt')
values=re.search(r'WNS\(ns\).*?\n\s*[- ]+\n\s*([^\r\n]+)',t,re.S)[1].split()
u=read('A1_MC_utilization.rpt')
def count(label):return int(re.search(r'\|\s*'+re.escape(label)+r'\s*\|\s*(\d+)',u)[1])
h={'model_composer':'2022.2','matlab':'R2021b Update 8','vivado':'2022.2.2',
   'target':'xc7k160tfbg676-3','clock_period_ns':25,'sample_period_ns':50,
   'synthesis_done':True,'netlist_samples':2000,'netlist_errors':0,
   'LUT':count('Slice LUTs*'),'FF':count('Slice Registers'),'DSP':count('DSPs'),'BRAM':count('Block RAM Tile'),
   'WNS_ns':float(values[0]),'TNS_ns':float(values[1]),'setup_failing_endpoints':int(values[2]),
   'WHS_ns':float(values[4]),'THS_ns':float(values[5]),'timing_analysis_done':True,
   'setup_pass':float(values[0])>=0,'hold_pass':float(values[4])>=0,
   'global_path':path('A1_MC_critical_paths.rpt'),
   'register_path':path('A1_MC_register_paths.rpt'),
   'weight_loop':path('A1_MC_weight_loops.rpt'),
   'interface_contract':'Entrees front descendant, sorties front montant suivant; delais externes nuls',
   'stage':'post-synthesis, routing estimated, no board validation',
   'model_sha256':sha(root/'model_composer/A1_LMS/A1_LMS.slx')}
checks=read('A1_MC_check_timing.rpt')
for key in ['no_clock','unconstrained_internal_endpoints','no_input_delay','no_output_delay','loops']:
 assert re.search(r'checking '+key+r' \(0\)',checks),key
h['constraint_coverage_checked']=True
for p in folder.glob('*.csv'):p.write_text(p.read_text(encoding='utf-8-sig'),encoding='utf-8',newline='\n')
h['proof_sha256']={p.name:sha(p) for p in sorted(folder.iterdir()) if p.suffix in {'.rpt','.csv','.v','.sv','.xdc'} }
(folder/'hardware_metrics.json').write_text(json.dumps(h,indent=2)+'\n')
m=json.loads(read('metrics.json'));assert m['exact_match']
m.update(synthesis_done=True,timing_analysis_done=True,timing_validated=h['setup_pass'] and h['hold_pass'],netlist_validated=True)
(folder/'metrics.json').write_text(json.dumps(m,indent=2)+'\n')
matrix=root/'synthesis/A1/A1_completion_matrix.csv'
with matrix.open(encoding='utf-8-sig') as f:matrix_rows=list(csv.DictReader(f))
for r in matrix_rows:
 if r['rubric_id']=='S4.2':r['remaining']='Aucun : comparaison MC et netlist executee'
 if r['rubric_id'] in ['S4.6','S4.7','S4.8']:
  r['status']={'S4.6':'MODEL_COMPOSER_SYNTHESIZED','S4.7':'MC_TIMING_MEASURED_SETUP_FAIL_HOLD_PASS','S4.8':'MC_WEIGHT_LOOP_ANALYSED'}[r['rubric_id']]
  r['evidence']='synthesis/A1/MC_regenerated/hardware_metrics.json;synthesis/A1/MC_regenerated/A1_MC_cross_probing.txt'
  r['remaining']='Aucun pour la mesure A1 ; fermeture temporelle a traiter dans A2/A3'
with matrix.open('w',newline='',encoding='utf-8') as f:
 writer=csv.DictWriter(f,fieldnames=matrix_rows[0].keys(),lineterminator='\n');writer.writeheader();writer.writerows(matrix_rows)
for p in folder.glob('*.csv'):p.write_text(p.read_text(encoding='utf-8-sig'),encoding='utf-8',newline='\n')
print(json.dumps({k:h[k] for k in ['LUT','FF','DSP','BRAM','WNS_ns','WHS_ns','netlist_errors','weight_loop']},indent=2))
