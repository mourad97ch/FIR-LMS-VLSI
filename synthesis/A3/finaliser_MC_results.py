"""Consolide uniquement les preuves MC executees, sans supposer un PASS timing."""
from pathlib import Path
import csv,hashlib,json,re
root=Path(__file__).resolve().parents[2];folder=root/'synthesis/A3/MC_regenerated'
def read(name):return (folder/name).read_text(encoding='utf-8-sig',errors='replace')
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
assert 'A3_MC_NETLIST_PASS_REFERENCE' in read('A3_MC_netlist_check.log')
rows=list(csv.DictReader((folder/'A3_MC_netlist_results.csv').open()))
assert len(rows)==2000 and all(r['equal']=='1' for r in rows)
def path(name):
 t=read(name)
 return {'source':re.search(r'Source:\s+([^\r\n]+)',t)[1].strip(),
         'destination':re.search(r'Destination:\s+([^\r\n]+)',t)[1].strip(),
         'requirement_ns':float(re.search(r'Requirement:\s+([\d.]+)ns',t)[1]),
         'data_delay_ns':float(re.search(r'Data Path Delay:\s+([\d.]+)ns',t)[1]),
         'slack_ns':float(re.search(r'Slack \([^)]*\)\s*:\s+(-?[\d.]+)ns',t)[1])}
t=read('A3_MC_timing_summary.rpt')
values=re.search(r'WNS\(ns\).*?\n\s*[- ]+\n\s*([^\r\n]+)',t,re.S)[1].split()
u=read('A3_MC_utilization.rpt')
def count(label):return int(re.search(r'\|\s*'+re.escape(label)+r'\s*\|\s*(\d+)',u)[1])
h={'model_composer':'2022.2','matlab':'R2021b Update 8','vivado':'2022.2.2',
   'target':'xc7k160tfbg676-3','clock_period_ns':25,'sample_period_ns':50,
   'synthesis_done':True,'netlist_samples':2000,'netlist_errors':0,
   'LUT':count('Slice LUTs*'),'FF':count('Slice Registers'),'DSP':count('DSPs'),'BRAM':count('Block RAM Tile'),
   'WNS_ns':float(values[0]),'TNS_ns':float(values[1]),'setup_failing_endpoints':int(values[2]),
   'WHS_ns':float(values[4]),'THS_ns':float(values[5]),'timing_analysis_done':True,
   'setup_pass':float(values[0])>=0,'hold_pass':float(values[4])>=0,
   'global_path':path('A3_MC_critical_paths.rpt'),
   'register_path':path('A3_MC_register_paths.rpt'),
   'weight_loop':path('A3_MC_weight_loops.rpt'),
   'interface_contract':'Entrees front descendant, sorties front montant suivant; delais externes nuls',
   'stage':'post-synthesis, routing estimated, no board validation',
   'model_sha256':sha(root/'model_composer/A3_Retiming/A3_RLA_Retimed.slx')}
checks=read('A3_MC_check_timing.rpt')
for key in ['no_clock','unconstrained_internal_endpoints','no_input_delay','no_output_delay','loops']:
 assert re.search(r'checking '+key+r' \(0\)',checks),key
h['constraint_coverage_checked']=True
for p in folder.glob('*.csv'):p.write_text(p.read_text(encoding='utf-8-sig'),encoding='utf-8',newline='\n')
h['proof_sha256']={p.name:sha(p) for p in sorted(folder.iterdir()) if p.suffix in {'.rpt','.csv','.v','.sv','.xdc'} }
(folder/'hardware_metrics.json').write_text(json.dumps(h,indent=2)+'\n')
m=json.loads(read('metrics.json'));assert m['exact_match']
m.update(synthesis_done=True,timing_analysis_done=True,timing_validated=h['setup_pass'] and h['hold_pass'],netlist_validated=True)
(folder/'metrics.json').write_text(json.dumps(m,indent=2)+'\n')
assert 'A3_MC_GENERATION_COMPLETE' in read('generation_MC.txt')
assert 'A3_MODEL_COMPOSER_EQUIVALENCE_PASS' in read('validation_MC.txt')
projection=list(csv.DictReader((folder/'frequency_projection.csv').open()))
assert len(projection)==2
for row in projection:
 assert float(row['probe_WNS_ns'])>=0 and float(row['probe_WHS_ns'])>=0
frequency={row['architecture']:float(row['Fmax_est_MHz']) for row in projection}
comparison=[]
for arch in ['A2','A3']:
 z=h if arch=='A3' else json.loads((root/'synthesis/A2/MC_regenerated/hardware_metrics.json').read_text())
 comparison.append({'architecture':arch,'LUT':z['LUT'],'FF':z['FF'],'DSP':z['DSP'],
 'BRAM':z['BRAM'],'WNS_ns':z['WNS_ns'],'WHS_ns':z['WHS_ns'],
 'latency_samples':int(arch=='A3'),'latency_base_cycles':2*int(arch=='A3'),
 'Fmax_estimated_MHz':frequency[arch],'stage':'post-synthesis estimated routing'})
with (folder/'A2_A3_comparison.csv').open('w',newline='') as f:
 writer=csv.DictWriter(f,fieldnames=comparison[0].keys());writer.writeheader();writer.writerows(comparison)
h['latency_samples']=1;h['latency_base_cycles']=2
h['Fmax_estimated_MHz']=frequency['A3'];h['Fmax_is_measured']=False
h['frequency_gain_percent']=100*(frequency['A3']/frequency['A2']-1)
h['projection_limiting_group']='register-to-register at projected frequency'
for p in folder.glob('*.csv'):p.write_text(p.read_text(encoding='utf-8-sig'),encoding='utf-8',newline='\n')
h['proof_sha256']={p.name:sha(p) for p in sorted(folder.iterdir()) if p.suffix in {'.rpt','.csv','.v','.sv','.xdc'}}
(folder/'hardware_metrics.json').write_text(json.dumps(h,indent=2)+'\n')
summary={'architecture':'A3_RLA_Retimed','base_A2_commit':'fb5e19641e95cb82cca564c8e2bfd17a2b565646',
 'samples':2000,'raw_observations':2001,'latency_samples':1,'latency_base_cycles':2,
 'MATLAB_A2_vs_MC_A3_PASS':True,'MC_A2_vs_MC_A3_PASS':True,'native_netlist_PASS':True,
 'setup_PASS':h['setup_pass'],'hold_PASS':h['hold_pass'],'model_sha256':h['model_sha256'],
 'publication_requested':False,'human_cross_review_performed':False,'physical_validation_performed':False}
(folder/'validation_finale.json').write_text(json.dumps(summary,indent=2)+'\n')
print(json.dumps(comparison,indent=2))
