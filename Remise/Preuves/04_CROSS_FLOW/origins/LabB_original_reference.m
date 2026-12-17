%%==============================================================================================
%    UNIVERSITÉ DU QUÉBEC A TROIS-RIVIERES
%    Département de génie électrique et de génie informatique
%    COURS: GEI-1064 Conception en VLSI
%    Date: Automne 2019
%%=============================================================================================
%   Réalisé par François Nougarou et Daniel Massicotte
%   Modifié par Samuel Sirois
%%==============================================================================================

clear all;  % Effacement des memoires des toutes les memoires et fonctions
close all;  % On ferme toutes les figures en cours
clc;        % Effacement des commandes precedement tappees dans la Command Window
seed = 1; randn('state', seed); %-- pour avoir toujours la même séquence aléatoire

%-- PAramètres ------------------------------------------------------------
Nseq = 200;
N_Bit = 8;
%%=========================================================================
% VIRGULE FLOTTANTE (précision maximale)
%%=========================================================================
i_x    = 0.5*randn(Nseq,1);i_x(1,1) = 0;
i_x_ref  = 0.5*randn(Nseq,1);
mu = 0.125;
mu_fix =  Quantize_func(mu,N_Bit);
mu_fix_bin = QuantizedNum2StdLogicVector_func(mu_fix,N_Bit);
%--> Construction du signal du signal Ybin_norm quantifie -------------------
for n=1:Nseq
    i_x_fix(n,1)= Quantize_func(i_x(n,1),N_Bit);
    i_x_ref_fix(n,1) = Quantize_func(i_x_ref(n,1),N_Bit);
end
i_x_fix_mat = [];
i_x_fix_mat=[i_x_fix [0;i_x_fix(1:end-1,1)] [0;0;i_x_fix(1:end-2,1)] [0;0;0;i_x_fix(1:end-3,1)] [0;0;0;0;i_x_fix(1:end-4,1)]];

%%=========================================================================
% FIR ==> VIRGULE FIXE (précision limitée par le nb. de bit)
%=========================================================================
%-- Conversion des entrées en décimale représentable en binaire
for n=1:Nseq
    if n == 1 
        W_fix(n,1) = Quantize_func(0,N_Bit);
        W_fix(n,2) = Quantize_func(0,N_Bit);
        W_fix(n,3) = Quantize_func(0,N_Bit);
        W_fix(n,4) = Quantize_func(0,N_Bit);
        W_fix(n,5) = Quantize_func(0,N_Bit);
    end

    %-- Premier Coefficient -----------------------------------------------
    Mult2(n,1) = i_x_fix_mat(n,1)*W_fix(n,1);
    Mult2_fix(n,1) = Quantize_func(Mult2(n,1),2*N_Bit);

    %-- Deuxième Coefficient ----------------------------------------------
    Mult2(n,2) = i_x_fix_mat(n,2)*W_fix(n,2);
    Mult2_fix(n,2) = Quantize_func(Mult2(n,2),2*N_Bit);

    %-- Troisième Coefficient ---------------------------------------------
    Mult2(n,3) = i_x_fix_mat(n,3)*W_fix(n,3);
    Mult2_fix(n,3) = Quantize_func(Mult2(n,3),2*N_Bit);
    
    %-- Quatrième Coefficient ---------------------------------------------
    Mult2(n,4) = i_x_fix_mat(n,4)*W_fix(n,4);
    Mult2_fix(n,4) = Quantize_func(Mult2(n,4),2*N_Bit);
    
    %-- Cinquième Coefficient ---------------------------------------------
    Mult2(n,5) = i_x_fix_mat(n,5)*W_fix(n,5);
    Mult2_fix(n,5) = Quantize_func(Mult2(n,5),2*N_Bit);

    %-- Somme des résultats -----------------------------------------------
    Sum_1 =  Mult2_fix(n,1)+ Mult2_fix(n,2);
    Sum_1_fix = Quantize_func(Sum_1,2*N_Bit);
    Sum_2 =  Sum_1_fix + Mult2_fix(n,3);
    Sum_2_fix = Quantize_func(Sum_2,2*N_Bit);
    Sum_3 = Sum_2_fix + Mult2_fix(n,4);
    Sum_3_fix = Quantize_func(Sum_3,2*N_Bit);
    Sum_4 = Sum_3_fix + Mult2_fix(n,5);
    out_x_est_fix(n,1) = Quantize_func(Sum_4,2*N_Bit);

    %-- PE_adapt1 ---------------------------------------------------------

    %--> Passage dans le concateur ------------------------
    temp_bin16 = QuantizedNum2StdLogicVector_func(out_x_est_fix(n,1),N_Bit*2);
    temp_bin8 = temp_bin16(1,1:8);
    x_est_fix_conc(n,1) = StdLogicVector2QuantizedNum_func(temp_bin8, N_Bit);

    S_sous(n,1) = i_x_ref_fix(n,1)-x_est_fix_conc(n,1);
    S_sous_fix(n,1)=Quantize_func(S_sous(n,1),N_Bit);
    S_mult1(n,1) = mu_fix*S_sous_fix(n,1);
    S_mult1_fix(n,1)=Quantize_func(S_mult1(n,1),2*N_Bit);
    
    %--> Passage dans le concateur ------------------------
    temp_bin16 = QuantizedNum2StdLogicVector_func(S_mult1_fix(n,1),2*N_Bit);
    temp_bin8 = temp_bin16(1,1:8);
    Err_fix(n,1) = StdLogicVector2QuantizedNum_func(temp_bin8, N_Bit);

    %-- PE_adapt2 ---------------------------------------------------------
    %-- Premier coefficient -----------------------------------------------
    S_mult(n,1) = i_x_fix_mat(n,1)*Err_fix(n,1);
    S_mult_fix(n,1)=Quantize_func(S_mult(n,1),2*N_Bit);
    if n == 1
        S_add(n,1) = 0;
        S_add_fix(n,1) = Quantize_func(S_add(n,1),2*N_Bit);
    end
    S_add(n+1,1)     = S_mult_fix(n,1)+ S_add_fix(n,1);
    S_add_fix(n+1,1) = Quantize_func(S_add(n+1,1),2*N_Bit);

    %--> Passage dans le concateur ------------------------
    temp_bin16 = QuantizedNum2StdLogicVector_func(S_add_fix(n+1,1),2*N_Bit);
    temp_bin8 = temp_bin16(1,1:8);
    W_fix(n+1,1) = StdLogicVector2QuantizedNum_func(temp_bin8, N_Bit);

    %-- Deuxième coefficient ----------------------------------------------
    S_mult(n,2) = i_x_fix_mat(n,2)*Err_fix(n,1);
    S_mult_fix(n,2)=Quantize_func(S_mult(n,2),2*N_Bit);
    if n == 1
        S_add(n,2) = 0;
        S_add_fix(n,2) = Quantize_func(S_add(n,2),2*N_Bit);
    end
    S_add(n+1,2)     = S_mult_fix(n,2)+ S_add_fix(n,2);
    S_add_fix(n+1,2) = Quantize_func(S_add(n+1,2),2*N_Bit);

    %--> Passage dans le concateur ------------------------
    temp_bin16 = QuantizedNum2StdLogicVector_func(S_add_fix(n+1,2),2*N_Bit);
    temp_bin8 = temp_bin16(1,1:8);
    W_fix(n+1,2) = StdLogicVector2QuantizedNum_func(temp_bin8, N_Bit);

    %-- Troisième coefficient ---------------------------------------------
    S_mult(n,3) = i_x_fix_mat(n,3)*Err_fix(n,1);
    S_mult_fix(n,3)=Quantize_func(S_mult(n,3),2*N_Bit);
    if n == 1
        S_add(n,3) = 0;
        S_add_fix(n,3) = Quantize_func(S_add(n,3),2*N_Bit);
    end
    S_add(n+1,3)     = S_mult_fix(n,3)+ S_add_fix(n,3);
    S_add_fix(n+1,3) = Quantize_func(S_add(n+1,3),2*N_Bit);
    
    %--> Passage dans le concateur ------------------------
    temp_bin16 = QuantizedNum2StdLogicVector_func(S_add_fix(n+1,3),2*N_Bit);
    temp_bin8 = temp_bin16(1,1:8);
    W_fix(n+1,3) = StdLogicVector2QuantizedNum_func(temp_bin8, N_Bit);
    
    %-- Quatrième coefficient----------------------------------------------
    S_mult(n,4) = i_x_fix_mat(n,4)*Err_fix(n,1);
    S_mult_fix(n,4)=Quantize_func(S_mult(n,4),2*N_Bit);
    if n == 1
        S_add(n,4) = 0;
        S_add_fix(n,4) = Quantize_func(S_add(n,4),2*N_Bit);
    end
    S_add(n+1,4)     = S_mult_fix(n,4)+ S_add_fix(n,4);
    S_add_fix(n+1,4) = Quantize_func(S_add(n+1,4),2*N_Bit);
    
    %--> Passage dans le concateur ------------------------
    temp_bin16 = QuantizedNum2StdLogicVector_func(S_add_fix(n+1,4),2*N_Bit);
    temp_bin8 = temp_bin16(1,1:8);
    W_fix(n+1,4) = StdLogicVector2QuantizedNum_func(temp_bin8, N_Bit);
    
    %-- Cinquième coefficient----------------------------------------------
    S_mult(n,5) = i_x_fix_mat(n,5)*Err_fix(n,1);
    S_mult_fix(n,5)=Quantize_func(S_mult(n,5),2*N_Bit);
    if n == 1
        S_add(n,5) = 0;
        S_add_fix(n,5) = Quantize_func(S_add(n,5),2*N_Bit);
    end
    S_add(n+1,5)     = S_mult_fix(n,5)+ S_add_fix(n,5); 
    S_add_fix(n+1,5) = Quantize_func(S_add(n+1,5),2*N_Bit);
    
    %--> Passage dans le concateur ------------------------
    temp_bin16 = QuantizedNum2StdLogicVector_func(S_add_fix(n+1,5),2*N_Bit);
    temp_bin8 = temp_bin16(1,1:8);
    W_fix(n+1,5) = StdLogicVector2QuantizedNum_func(temp_bin8, N_Bit);
end

%=== Transfert de données =================================================
fid=fopen('i_x_IN_MATLAB.txt','wt');
for i=1:Nseq
    fprintf(fid,QuantizedNum2StdLogicVector_func(i_x_fix(i,1),N_Bit));
    fprintf(fid,'\n');
end
fclose(fid);

fid=fopen('i_x_ref_IN_MATLAB.txt','wt');
for i=1:Nseq
    fprintf(fid,QuantizedNum2StdLogicVector_func(i_x_ref_fix(i,1),N_Bit));
    fprintf(fid,'\n');
end
fclose(fid);

fid=fopen('out_x_est_OUT_MATLAB.txt','wt');
for i=1:Nseq
    fprintf(fid,QuantizedNum2StdLogicVector_func(out_x_est_fix(i,1),2*N_Bit));
    fprintf(fid,'\n');
end
fclose(fid);

%END PART 1
%%=========================================================================
%START PART 2

%=== Lecture du fichier Vivado ===========================================
nom_fichier_Vivado= 'out_x_est_OUT_VIVADO.txt';

pid = fopen(nom_fichier_Vivado,'rb');
i = 1;
while 1
    line = fgetl(pid);
    if ~ischar(line), break, end
    C_Vivado_bin(i,:) = line;
    i=i+1;
end
fclose(pid);

%-- Application à tous les mots binaires --
for i=1:size(C_Vivado_bin,1)
    C_fix_Vivado(i,1) = StdLogicVector2QuantizedNum_func(C_Vivado_bin(i,:),2*N_Bit);
end

%=== Lecture du fichier matlab virgule fixe =============================
nom_fichier_matlab  = 'out_x_est_OUT_MATLAB.txt';
pid = fopen(nom_fichier_matlab,'rb');
i = 1;
while 1
    line = fgetl(pid);
    if ~ischar(line), break, end
    C_matlab_bin(i,:) = line;
    i=i+1;
end
fclose(pid);

for i=1:size(C_matlab_bin,1)
    C_fix_matlab(i,1) = StdLogicVector2QuantizedNum_func(C_matlab_bin(i,:),2*N_Bit);
end

%==========================================================================
% Courbes de comparaisons virgules flottantes, virgules fixes et ModelSim
%==========================================================================

%=== Comparaison des résultats VHDL et MATLAB =============================

figure(1);
plot(C_fix_Vivado,'o-b')
hold on
plot(C_fix_matlab,'*-r')
hold off
legend('Sortie Vivado','Sortie Matlab')
xlabel('Échantillons')
ylabel( 'Amplitudes')
title('Comparaison filtre fir-lms Vivado vs Matlab')
axis([1 length(C_fix_matlab) -1 1])