function [par, metaPar, txtPar] = pars_init_Colinus_virginianus(~)

metaPar.model = 'nat'; 

%% tox parameters
par.c_0 = 0.0073492;   free.c_0   = 0;   units.c_0 = 'mol/g';      label.c_0 = 'no effect concentration'; 
par.c_T = 39.6929;    free.c_T   = 0;   units.c_T = 'mol/g';      label.c_T = 'tolerance concentration'; 
par.k_e = 0.11719;    free.k_e   = 0;   units.k_e = '1/d';        label.k_e = 'elimination rate at T'; 
par.s_ej = 0.58729;   free.s_ej  = 0;   units.s_ej = '-';         label.s_ej = 'stress factor, F1 tox data'; 
par.P_EV = 24.0517;   free.P_EV  = 0;   units.P_EV = 'molE/ molV';label.P_EV = 'partition coeff between reserve and structure'; 

%% control parameters 299
par.f = 0.93;       free.f   = 0;   units.f = '-';        label.f    = 'sc. fun. res, F1 299'; 
% par.f_j = 2.434;  
par.f_j = 2.178;  free.f_j  = 1;   units.f_j = '-';      label.f_j  = 'sc. fun. res, F1 299'; 
par.k_R = 0.728;    free.k_R  = 0;   units.k_R = '1/d';    label.k_R  = 'rate of egg prod, at T, 299'; 
par.kap_X = 0.4651 ;free.kap_X = 0;   units.kap_X = '-';        label.kap_X = 'digestion efficiency of food to reserve'; 
par.s_m = 1.238;    free.s_m   = 0;   units.s_m = '-';      label.s_m  = 'sc fun res for upreg, 299'; %Marn et al. 2022: 0.987
par.E_s = 15424;    free.E_s = 0;   units.E_s = 'J';      label.E_s  = 'energy in sperm, 299'; %Marn et al. 2022: 1.667e4
par.kap_R = 0.95;     free.kap_R = 0;   units.kap_R = '-';        label.kap_R = 'reproduction efficiency'; 
par.E_Hb = 8228; free.E_Hb  = 0;   units.E_Hb = 'J';         label.E_Hb = 'maturity at birth'; %Marn et al. 2022: 0.925e4

%% control parameters 298
par.f_298  = 0.92;  free.f_298  = 0;   units.f_298  = '-';     label.f_298 = 'scaled fun. res. exp 298'; 
% par.f_j298 = 2.399;   
par.f_j298 = 1.978; free.f_j298 = 1;   units.f_j298 = '-';     label.f_j298 = 'sc. fun. res, F1 298'; 
par.k_R298 = 0.5162;  free.k_R298 = 0;   units.k_R298 = '1/d';   label.k_R298 = 'rate of egg prod, at T, 298'; 
par.kap_X298 = 0.5651 ;free.kap_X298 = 0;   units.kap_X298 = '-';        label.kap_X298 = 'digestion efficiency of food to reserve'; 
par.s_m298 = 2.118;  free.s_m298 = 0;   units.s_m298 = '-';     label.s_m298 = 'sc fun res for upreg, 298'; 
par.E_s298 = 8418;  free.E_s298 = 0;units.E_s298 = 'J';  label.E_s298 = 'energy in sperm, 298'; 
par.kap_R298 = 0.4133;     free.kap_R298 = 0;   units.kap_R298 = '-';        label.kap_R298 = 'reproduction efficiency'; 
par.E_Hb298 = 5499; free.E_Hb298  = 0;   units.E_Hb298 = 'J';         label.E_Hb298 = 'maturity at birth'; 

%% Temperature reference parameter (not to be changed) 
par.T_ref = 293.15;   free.T_ref = 0;   units.T_ref = 'K';        label.T_ref = 'Reference temperature'; 

%% core primary parameters - Marn et al 2022
par.T_A = 9000;       free.T_A   = 0;   units.T_A = 'K';          label.T_A = 'Arrhenius temperature'; 
par.z = 2.60;       free.z     = 0;   units.z = '-';            label.z = 'zoom factor for females'; 
par.F_m = 6.5;        free.F_m   = 0;   units.F_m = 'l/d.cm^2';   label.F_m = '{F_m}, max spec searching rate'; 
par.kap_P = 0.1;      free.kap_P = 0;   units.kap_P = '-';        label.kap_P = 'faecation efficiency of food to faeces'; 
par.v = 0.01903;      free.v     = 0;   units.v = 'cm/d';         label.v = 'energy conductance'; 
par.kap = 0.39507;    free.kap   = 0;   units.kap = '-';          label.kap = 'allocation fraction to soma'; 
par.p_M = 203.6526;   free.p_M   = 0;   units.p_M = 'J/d.cm^3';   label.p_M = '[p_M], vol-spec somatic maint'; 
par.p_T = 0;          free.p_T   = 0;   units.p_T = 'J/d.cm^2';   label.p_T = '{p_T}, surf-spec somatic maint'; 
par.k_J = 0.002;      free.k_J   = 0;   units.k_J = '1/d';        label.k_J = 'maturity maint rate coefficient'; 
par.E_G = 7332;  free.E_G   = 0;   units.E_G = 'J/cm^3';     label.E_G = '[E_G], spec cost for structure'; 
par.E_Hp = 1.279e6; free.E_Hp  = 0;   units.E_Hp = 'J';         label.E_Hp = 'maturity at puberty'; 
par.h_a = 1.821e-11;  free.h_a   = 0;   units.h_a = '1/d^2';      label.h_a = 'Weibull aging acceleration'; 
par.s_G = 0.05;       free.s_G   = 0;   units.s_G = '-';

%% Temperature reference parameter (not to be changed) 
par.T_ref = 293.15;   free.T_ref = 0;   units.T_ref = 'K';        label.T_ref = 'Reference temperature'; 

%% core primary parameters - Marn et al 2022
par.T_A = 9000;       free.T_A   = 0;   units.T_A = 'K';          label.T_A = 'Arrhenius temperature'; 
par.z = 2.60;       free.z     = 0;   units.z = '-';            label.z = 'zoom factor for females'; 
par.F_m = 6.5;        free.F_m   = 0;   units.F_m = 'l/d.cm^2';   label.F_m = '{F_m}, max spec searching rate'; 
par.kap_P = 0.1;      free.kap_P = 0;   units.kap_P = '-';        label.kap_P = 'faecation efficiency of food to faeces'; 
par.v = 0.01903;      free.v     = 0;   units.v = 'cm/d';         label.v = 'energy conductance'; 
par.kap = 0.39507;    free.kap   = 0;   units.kap = '-';          label.kap = 'allocation fraction to soma'; 
par.p_M = 203.6526;   free.p_M   = 0;   units.p_M = 'J/d.cm^3';   label.p_M = '[p_M], vol-spec somatic maint'; 
par.p_T = 0;          free.p_T   = 0;   units.p_T = 'J/d.cm^2';   label.p_T = '{p_T}, surf-spec somatic maint'; 
par.k_J = 0.002;      free.k_J   = 0;   units.k_J = '1/d';        label.k_J = 'maturity maint rate coefficient'; 
par.E_G = 7332;  free.E_G   = 0;   units.E_G = 'J/cm^3';     label.E_G = '[E_G], spec cost for structure'; 
par.E_Hp = 1.279e6; free.E_Hp  = 0;   units.E_Hp = 'J';         label.E_Hp = 'maturity at puberty'; 
par.h_a = 1.821e-11;  free.h_a   = 0;   units.h_a = '1/d^2';      label.h_a = 'Weibull aging acceleration'; 
par.s_G = 0.05;       free.s_G   = 0;   units.s_G = '-';          label.s_G = 'Gompertz stress coefficient'; 

%% literature parameters as surrogate for the history of the organisms
par.f_j_JH78 = 1.943;  free.f_j_JH78 = 0;   units.f_j_JH78 = '-';     label.f_j_JH78 = 'scaled func res, juveniles Jones et al 1978'; 

%% chemical parameters:
par.d_X  = 0.28;  free.d_X  = 0;    units.d_X = 'g/cm^3';     label.d_X = 'spec. density of food'; 
par.d_V  = 0.28;  free.d_V  = 0;    units.d_V = 'g/cm^3';     label.d_V = 'spec. density of structure'; 
par.d_E  = 0.28;  free.d_E  = 0;    units.d_E = 'g/cm^3';     label.d_E = 'spec. density of reserve'; 
par.mu_X = 525000;  free.mu_X  = 0;   units.mu_X = 'J/c-mol';   label.mu_X = 'chemical pot. of food'; 
par.mu_V = 500000;  free.mu_V  = 0;   units.mu_V = 'J/c-mol';   label.mu_V = 'chemical pot. of structure'; 
par.mu_E = 550000;  free.mu_E  = 0;   units.mu_E = 'J/c-mol';   label.mu_E = 'chemical pot. of reserve'; 
par.w_V  = 23.9;    free.w_V  = 0;    units.w_V = 'g/c-mol';    label.w_V = 'molecular weight of structure'; 
par.w_E  = 23.9;    free.w_E  = 0;    units.w_E = 'g/c-mol';    label.w_E = 'molecular weight of reserve'; 
par.w_X  = 23.9;    free.w_X  = 0;    units.w_X = 'g/c-mol';    label.w_X = 'molecular weight of food'; 


%% Pack output: 
txtPar.units = units; txtPar.label = label; par.free = free; 
