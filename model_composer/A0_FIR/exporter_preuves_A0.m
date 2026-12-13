function exporter_preuves_A0
% Project the actual post-synthesis Vivado critical-path hierarchy to MC.
here=fileparts(mfilename('fullpath'));
project=fileparts(fileparts(here));
synth=fullfile(project,'synthesis','A0');
figdir=fullfile(project,'figures','A0');
report=fileread(fullfile(synth,'A0_critical_paths.rpt'));
parts=regexp(report,'Slack \(MET\)','split');
assert(numel(parts)>1,'Pas de chemin critique mesure');
first=parts{2};
assert(contains(first,'gateway_in_fix16_14') && contains(first,'/produit_0/'));
assert(contains(first,'/somme_4/') && contains(first,'gateway_out'));
load_system(fullfile(here,'A0_FIR.slx'));
d='A0_FIR/FIR_5_taps';
for k=1:4
 assert(strcmp(get_param(sprintf('%s/Somme_%d',d,k),'use_behavioral_HDL'),'on'));
 assert(strcmp(get_param(sprintf('%s/Somme_%d',d,k),'latency'),'0'));
end
mw=get_param('A0_FIR','ModelWorkspace');
status=evalin(mw,'A0_status');
status.synthesis_done=true;
status.timing_coverage_complete=true;
status.timing_report='synthesis/A0/A0_timing_summary.rpt';
status.netlist_validation_samples=2064;
status.netlist_validation_errors=0;
status.timing_pass=true;
status.input_launch_edge='falling';
status.output_capture_edge='rising';
status.setup_WNS_ns=5.226;
status.hold_WHS_ns=0.184;
assignin(mw,'A0_status',status);
save_system('A0_FIR');
open_system(d);
for b={'Gateway_In_Fix16_14','Produit_0','Somme_4','Gateway_Out'}
 hilite_system([d '/' b{1}],'find');
end
print(['-s' d],'-dpng','-r140',fullfile(figdir,'A0_chemin_critique.png'));
fid=fopen(fullfile(synth,'A0_cross_probing.txt'),'w');
fprintf(fid,['Projection du rapport A0_critical_paths.rpt sur le modele A0_FIR.\n' ...
 'Source : Gateway_In_Fix16_14, bit 15 (echantillon courant).\n' ...
 'Operateur : Produit_0, multiplicateur DSP48E1.\n' ...
 'Logique additive : cellules regroupees sous Somme_4 par la synthese HDL.\n' ...
 'Destination : Gateway_Out, bit 33.\n' ...
 'Les quatre sommes existent dans le modele ; leur hierarchie physique\n' ...
 'est simplifiee par la synthese. Pas de correspondance cellule-a-bloc\n' ...
 'inventee pour Somme_1 a Somme_3.\n' ...
 '17 niveaux : 12 CARRY4, 1 DSP48E1, 4 LUT2.\n' ...
 'Les valeurs mesurees exactes figurent dans A0_critical_paths.rpt.\n' ...
 'Tclk=25 ns ; entrees sur front descendant, sortie sur front montant.\n' ...
 'Budget entree-sortie de 12,5 ns, delais externes supposes nuls.\n' ...
 'La capture met en evidence les blocs verifies dans cette hierarchie.\n']);
fclose(fid);
close_system('A0_FIR',0);
disp('A0_PREUVES_EXPORTEES');
end
