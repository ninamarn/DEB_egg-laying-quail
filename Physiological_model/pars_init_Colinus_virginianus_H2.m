function [par, metaPar, txtPar] = pars_init_Colinus_virginianus_H2(metaData)

metaPar.model = 'std'; 

%% reference parameter (not to be changed) 
par.T_ref = 293.15;   free.T_ref = 0;   units.T_ref = 'K';        label.T_ref = 'Reference temperature'; 

%% core primary parameters 
par.T_A = 9000;       free.T_A   = 0;   units.T_A = 'K';          label.T_A = 'Arrhenius temperature'; 
par.z = 2.5986;       free.z     = 1;   units.z = '-';            label.z = 'zoom factor for females'; 
par.F_m = 6.5;        free.F_m   = 0;   units.F_m = 'l/d.cm^2';   label.F_m = '{F_m}, max spec searching rate'; 
par.kap_X = 0.46509;  free.kap_X = 1;   units.kap_X = '-';        label.kap_X = 'digestion efficiency of food to reserve'; 
par.kap_P = 0.1;      free.kap_P = 0;   units.kap_P = '-';        label.kap_P = 'faecation efficiency of food to faeces'; 
par.v = 0.01903;      free.v     = 1;   units.v = 'cm/d';         label.v = 'energy conductance'; 
par.kap = 0.39507;    free.kap   = 1;   units.kap = '-';          label.kap = 'allocation fraction to soma'; 
par.kap_R = 0.95;     free.kap_R = 0;   units.kap_R = '-';        label.kap_R = 'reproduction efficiency'; 
par.p_M = 203.6526;   free.p_M   = 1;   units.p_M = 'J/d.cm^3';   label.p_M = '[p_M], vol-spec somatic maint'; 
par.p_T = 0;          free.p_T   = 0;   units.p_T = 'J/d.cm^2';   label.p_T = '{p_T}, surf-spec somatic maint'; 
par.k_J = 0.002;      free.k_J   = 0;   units.k_J = '1/d';        label.k_J = 'maturity maint rate coefficient'; 
par.E_G = 7331.8861;  free.E_G   = 1;   units.E_G = 'J/cm^3';     label.E_G = '[E_G], spec cost for structure'; 
par.E_Hb = 9.252e+03; free.E_Hb  = 1;   units.E_Hb = 'J';         label.E_Hb = 'maturity at birth'; 
par.E_Hp = 1.279e+06; free.E_Hp  = 1;   units.E_Hp = 'J';         label.E_Hp = 'maturity at puberty'; 
par.h_a = 1.821e-11;  free.h_a   = 0;   units.h_a = '1/d^2';      label.h_a = 'Weibull aging acceleration'; 
par.s_G = 0.05;       free.s_G   = 0;   units.s_G = '-';          label.s_G = 'Gompertz stress coefficient'; 

%% other parameters 
par.E_Hx = 1.258e+06; free.E_Hx  = 1;   units.E_Hx = 'J';         label.E_Hx = 'maturity at fledging'; 
par.E_sperm = 16674.9126;  free.E_sperm = 1;   units.E_sperm = 'J';      label.E_sperm = 'energy in spermy, males'; 
par.del_M = 0.10134;  free.del_M = 1;   units.del_M = '-';        label.del_M = 'shape coefficient'; 
par.del_Me = 0.28007;  free.del_Me = 1;   units.del_Me = '-';       label.del_Me = 'shape coefficient for emnbryo length'; 
par.del_Mt = 0.5445;  free.del_Mt = 1;   units.del_Mt = '-';       label.del_Mt = 'shape coefficient for tarsus length'; 
par.f = 1;            free.f     = 0;   units.f = '-';            label.f = 'scaled functional response for 0-var data'; 
par.f3 = 1.651;       free.f3    = 0;   units.f3 = '-';           label.f3 = 'scaled functional response for NewsBeak'; 
par.f_j_B20 = 2.4338;  free.f_j_B20 = 1;   units.f_j_B20 = '-';      label.f_j_B20 = 'scaled func res, chick weight at 14 d'; 
par.f_j_JH78 = 1.9426;  free.f_j_JH78 = 1;   units.f_j_JH78 = '-';     label.f_j_JH78 = 'scaled func res, juveniles JoneHugh1978'; 
par.f_j_L62 = 2.134;  free.f_j_L62 = 0;   units.f_j_L62 = '-';      label.f_j_L62 = 'scaled functional response for juv Lyon1962'; 
par.f_mf = 0.9315;    free.f_mf  = 1;   units.f_mf = '-';         label.f_mf = 'scaled functional response for males&females, Bayer'; 
par.k_R = 0.72849;    free.k_R   = 1;   units.k_R = '1/d';        label.k_R = 'rate of egg production, Bayer, at T'; 
par.s_m = 0.98712;    free.s_m   = 1;   units.s_m = '-';          label.s_m = 'scaled functional response for upregulation, Bayer'; 
par.t_0 = 0;          free.t_0   = 0;   units.t_0 = 'd';          label.t_0 = 'time at start development at T'; 
par.t_N = 182.5;      free.t_N   = 0;   units.t_N = 'd';          label.t_N = 'time between clutches at T'; 

%% set chemical parameters from Kooy2010 
[par, units, label, free] = addchem(par, units, label, free, metaData.phylum, metaData.class); 

%% Pack output: 
txtPar.units = units; txtPar.label = label; par.free = free; 
