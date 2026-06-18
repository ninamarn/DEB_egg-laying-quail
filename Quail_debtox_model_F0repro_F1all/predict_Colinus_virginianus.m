function [prdData, info] = predict_Colinus_virginianus(par, data, auxData) 
  % unpack par, data, auxData
  
  global  pMoA pMoA_F1 %ingestRate
  
  % unpack par, data, auxData
  vars_pull(par);  vars_pull(data); vars_pull(auxData);  
  validate = 0; % pack also the data for validation and save in .mat file --> do NOT use in estimation mode. This data is for 
  % wet weight of hatchlings and 14day chicks over time, as it's not used in parameter estimation but will showcase the behaviour of the model
  
  % customized filters
 if (s_ej < 0 || f_j < 1   || f_298 < 0 ||  P_EV < 0 || ...
      k_e < 1e-4 || k_e > 100 || c_0 < 0  || c_T < 0 )
    info = 0; prdData = [];  return
 end 
  
 % new block of code (Nina, NM, 2024/01/17 -- this way you see all study specific pars!)
 for i = 1:length(auxData.trmtLabel) % loop across treatments
    if auxData.trmtLabel(i) == 1 || auxData.trmtLabel(i) == 10 || auxData.trmtLabel(i) == 50 || auxData.trmtLabel(i) == 80  || auxData.trmtLabel(i) == 180  
        startEggLaying = auxData.t0eggLaying.exp298; 
        upreg_start = auxData.tspanUpreg.exp298(1); upreg_end = auxData.tspanUpreg.exp298(2); % start/end of upregulation in feeding 
        s_m = s_m298; kap_X = kap_X298; E_Hb = E_Hb298;
        k_R = k_R298; f_j = f_j298; E_s = E_s298; kap_R = kap_R298;
              f = par.f_298;
    else % experiment 299
         s_m = par.s_m; kap_X = par.kap_X; E_Hb = par.E_Hb;
        k_R = par.k_R; f_j = par.f_j; E_s = par.E_s; kap_R = par.kap_R;
          startEggLaying = auxData.t0eggLaying.exp299; 
        upreg_start    = auxData.tspanUpreg.exp299(1); upreg_end = auxData.tspanUpreg.exp299(2); % start/end of upregulation in feeding 
            f = par.f ;
    end 

 pars = [f; s_m; c_0; k_e; c_T; P_EV; kap; k_J; p_M; E_G; v; E_Hp; kap_X; kap_R; E_Hb; k_R; f_j; E_s; s_ej];  
%--------------------------
 
 
 % compound parameters (simple functions of primary parameters)
  k_M     = p_M/ E_G;            % 1/d, somatic maintenance rate coefficient
  k       = k_J/ k_M;            % -, maintenance ratio
  p_Am = z * p_M/ kap;
  E_m = p_Am/v; % J/cm^3, max reserve density
  M_V = d_V/ w_V;% mol/cm^3, [M_V], volume-specific mass of structure
  k_M = p_M/ E_G; % 1/d
  g    = E_G/ kap/ E_m ;      % -, energy investment ratio
  L_m  = v/ k_M/ g;           % cm, maximum length
  U_Hb = E_Hb/ p_Am;                   % cm^2 d, scaled maturity at b 
  V_Hb = U_Hb/ (1 - kap);         % cm^2 d, scaled maturity at b
  v_Hb = V_Hb * g^2 * k_M^3/ v^2; % -, scaled maturity density at b
  kap_G   = mu_V * M_V/ E_G;    % -, growth efficiency
  
  % tenperature correction
  TC     = tempcorr(C2K(38.9), T_ref, T_A); % compute temperature correction factors
  TC_0b  = tempcorr(C2K(37.3), T_ref, T_A); % compute temperature correction factors

  % JoneHugh1978 - time-weight: varying food (Marn et al 2002) 
  pars_tb = [g; k; v_Hb]; [~, l_b, info] = get_tb(pars_tb, 1);
  L_b = l_b * L_m; % cm, structural length at birth
  if info == 0; prdData = []; return;  end
  tf = [0 20 65 100; f_j_JH78 f_j_JH78 1 1]';
  options = odeset('Events', @event_p);
  [t, ELHR, te, ye, ie] = ode45(@get_ELHR, [tW(:,1); tW(end,1)+20], [E_m, L_b, E_Hb, 0], options, tf, v * TC, g, E_m, L_m, p_Am * TC, kap, k_J * TC, E_Hp); % ELH: {J/cm^3, cm}, with {[E], L, H}
  ELHR(end,:) = []; 
%   EWw = ELH(:,2).^3 .* (1 + ELH(:,1) * w_E/ mu_E/ d_E); % g, wet weight
  EWw = ELHR(:,2).^3 .* (1 + ELHR(:,1) * w_E/ mu_E/ d_E) + ELHR(:,4)* w_E/ mu_E; % g, wet weight INCLUDING REPRO (new to match controls file, NM, 2024/01)
  tT_p = te;  % d, time since birth at puberty at f and T
  
  prdData.tW = EWw; % pack output
%   EWw_ey_all = zeros(51,length(auxData.trmtLabel));
%   EWw_14_all= zeros(51,length(auxData.trmtLabel));

 cpars = [p_Am; L_m; k_M; mu_E; kap_G; M_V; V_Hb; g; E_m; w_E; d_E; w_X; mu_X; d_X];  
 tspan = linspace(tT_p, startEggLaying, 200); 
 LEHRXQ_0 =   [ye(2); ye(1)*ye(2)^3; E_Hp; 0; 0; 0]; % initial conditions   
 tN    = eval(['tNC',num2str(auxData.trmtLabel(i))]); % d, # eggs
 tWw   = eval(['tWwC',num2str(auxData.trmtLabel(i))]); % d, wet weight females
 tWw_m = eval(['tWwmC',num2str(auxData.trmtLabel(i))]); % d, wet weight males
 tJX   = eval(['tJXC',num2str(auxData.trmtLabel(i))]);  % g, wet weight food
 tcJX   = eval(['tcJXC',num2str(auxData.trmtLabel(i))]);  % g, wet weight food, cummulative

[EWw, EN, EWw_m, EcJX, ingestRate, Eab, EWwb, EWw14, tEWw_h ,tEWw_14, t0_all, cQ_all] = get_bayer_endpoints(LEHRXQ_0, ...
     upreg_start, upreg_end, startEggLaying, ...
     tspan, pars, cpars, tN, tWw, tWw_m, tcJX, TC, TC_0b, pMoA, pMoA_F1, auxData.c_X(i), auxData.trmtLabel(i)); 

 
%  [EWw, EN, EWw_m, EcJX, ingestRate, EWwb, EWw14, EWw_ey ,EWw_14, t0_all, cQ_all] = get_bayer_endpoints(LEHRXQ_0, ...
%      upreg_start, upreg_end, startEggLaying, ...
%      tspan, pars, cpars, tN, tWw, tWw_m, tJX, TC, TC_0b, pMoA, pMoA_F1, auxData.c_X(i), auxData.trmtLabel(i)); 

  if isnan(EWwb) || isnan(EWw14)
    info = 0; prdData = []; return
  end
    auxData.(['EabC',num2str(auxData.trmtLabel(i))])  = Eab; 
  prdData.(['tWwC',num2str(auxData.trmtLabel(i))])  = EWw; 
  prdData.(['tWwmC',num2str(auxData.trmtLabel(i))]) = EWw_m; 
  prdData.(['tcJXC',num2str(auxData.trmtLabel(i))])  = EcJX;
  prdData.(['tJXC',num2str(auxData.trmtLabel(i))]) = ingestRate;
  prdData.(['tNC',num2str(auxData.trmtLabel(i))])   = EN;
  prdData.(['WwbC',num2str(auxData.trmtLabel(i))])  = EWwb; 
  prdData.(['Ww14C',num2str(auxData.trmtLabel(i))]) = EWw14; 
%   prdData.(['tcWwC',num2str(auxData.trmtLabel(i))]) = EWw - EWw(1);
%   prdData.(['tcWwmC',num2str(auxData.trmtLabel(i))]) = EWw_m - EWw_m(1);
  
  % writematrix([tJX(:,1) ingestRate], strcat('Pred_ingesRate_',num2str(auxData.trmtLabel(i)), '_299245.txt') ,'Delimiter','tab')%TRM
  % writematrix([tWw(:,1) EWw], strcat('Pred_Ww_female_',num2str(auxData.trmtLabel(i)), '_299245.txt') ,'Delimiter','tab')%TRM 
  % writematrix([tN(:,1) EN] , strcat('Pred_repro_female_',num2str(auxData.trmtLabel(i)), '_299245.txt') ,'Delimiter','tab')%TRM 
  % writematrix([[tspan t0_all]' cQ_all] , strcat('Pred_cQ_',num2str(auxData.trmtLabel(i)), '_299245.txt') ,'Delimiter','tab')%TRM
  % 
  % writematrix([t0_all; EWw_ey]', strcat('WwbC_',num2str(auxData.trmtLabel(i)), '.txt') ,'Delimiter','tab')%TRM
  % writematrix([t0_all;EWw_14]', strcat('Ww14C_',num2str(auxData.trmtLabel(i)), '.txt') ,'Delimiter','tab')%TRM  
  
if validate
 vldt.(['tWwhC',num2str(auxData.trmtLabel(i))])  = tEWw_h; 
 vldt.(['tWw14C',num2str(auxData.trmtLabel(i))]) = tEWw_14; 
if i == 1
    eval(['save validateF0', pMoA, '_F1', pMoA_F1 ' vldt '] )
else
     eval(['save validateF0', pMoA, '_F1', pMoA_F1 ' vldt -append'] )
end
end
 
 end
  
end
 

 
% NM: the last 4 outputs of the following function were added by Marie so I keep them
function [EWw, EN, EWw_m, EcJX, ingestRate, Eab, EWwb, EWw14, tEWw_h ,tEWw_14, t0_all, cQ_all] = get_bayer_endpoints(LEHRXQ_0, upreg_start, upreg_end, startEggLaying,  ...
    tspan, par, cpar, tN, tWw, tWw_m, tJX, TC, TC_0b, pMoA, pMoA_F1, c_X, treatment)

    if treatment == 1  || treatment == 10 || treatment == 50 || treatment == 80  || treatment == 180  % experiment 298
         feeding_start = 140; 
         photo_start = 189; % NM: photo start is new (2024/01, from controls file) -- for potential application below in  dget_LEHRXQ
    else
        feeding_start = 112;
        photo_start = 168;
    end
    if treatment == 501 || treatment == 1001 
        recovery = 1;  
    else
        recovery = 0;  
    end
   
    % unpack parameters
%   pars = [f; s_m; c_0; k_e; c_T; P_EV; kap; k_J; p_M; E_G; v; E_Hp; kap_X; kap_R; E_Hb; k_R; f_j; E_s; s_ej];  
   f = par(1); s_m = par(2); c_0 = par(3); k_e = par(4); c_T = par(5); P_EV = par(6); kap = par(7); 
   k_J = par(8); p_M = par(9); E_G = par(10); v = par(11); E_Hp = par(12); kap_X = par(13);
   kap_R = par(14); E_Hb = par(15); k_R = par(16); f_j = par(17); E_s = par(18); s_ej = par(19);
%    cpars = [p_Am; L_m; k_M; mu_E; kap_G; M_V; V_Hb; g; E_m; w_E; d_E; w_X; mu_X; d_X];  
  p_Am = cpar(1); L_m = cpar(2); k_M = cpar(3); mu_E = cpar(4); kap_G = cpar(5); M_V = cpar(6);
  V_Hb =cpar(7); g = cpar(8); E_m = cpar(9); w_E = cpar(10); d_E = cpar(11); w_X = cpar(12); mu_X = cpar(13); d_X = cpar(14);
  
    % temperature correct
   vT = v * TC; kT_J = k_J * TC;  pT_M = p_M * TC; kT_M = k_M * TC; pT_Am = p_Am * TC; 
   par = [f; s_m; c_0; k_e; c_T; P_EV; kap; kT_J; pT_M; E_G; vT; E_Hp; kap_X];  
   cpar = [pT_Am; L_m; kT_M; mu_E; kap_G; M_V];  

    pars_UE0 = [V_Hb; g; k_J; k_M; v]; % parameters for initial scaled reserve
    
    N_eggs = 0; icount = 1; sex_index = 1; % female
      [time_1, LEHRXQ_1] = ode23s(@dget_LEHRXQ, tspan, LEHRXQ_0, [], par, cpar, sex_index, photo_start, upreg_start, upreg_end, pMoA, c_X, recovery, feeding_start); 
    sex_index = 0; % male
    [time_1m, LEHRXQ_1m] = ode23s(@dget_LEHRXQ, tspan, LEHRXQ_0, [], par, cpar, sex_index, photo_start, upreg_start, upreg_end, pMoA, c_X, recovery, feeding_start); 
  t0       = startEggLaying;    % d, start of egg laying
    END_Exp  = tN(end,1); % end of experiment
    time_lay = []; time_lay_m = []; LEHRXQ_lay = []; LEHRXQ_lay_m = [];  
    LEHRXQ_i   = LEHRXQ_1(end,:); LEHRXQ_im = LEHRXQ_1m(end,:);
    c_Q_i    = LEHRXQ_i(6); % mol/g, initial concentration of toxicant in female
    s_init   = (1/ c_T) * max(0, c_Q_i - c_0); % initial stress factor
    k_R_mod  = k_R./ (1 + s_init); % initialize new egg laying rate coefficient that is modified by the stress having built up

    t0_all = []; %NM : these next two lines are by marie (?)
    cQ_all=LEHRXQ_1(:,6);

    while t0 < END_Exp  
        t0_all=[t0_all, t0]; %NM  - marie?
        cQ_all(length(tspan)+icount)=LEHRXQ_i(6);
        
        sex_index = 1; % female  
        e_lay = LEHRXQ_i(2)/ LEHRXQ_i(1)^3/ E_m; % scaled reserve density of the mother at egg laying
        [time_2, LEHRXQ_2] = ode23s(@dget_LEHRXQ, [t0, t0 + 1/k_R_mod] , LEHRXQ_i, [], par, cpar, sex_index, photo_start, upreg_start, upreg_end, pMoA, c_X, recovery, feeding_start);
        s  = (1/ c_T) * max(0, LEHRXQ_2(end,6) - c_0); %  stress factor at end of period
        k_R_mod   = k_R./ (1 + s); % 1/d, update value of egg laying rate coeffient
        kap_R_mod = kap_R./ (1 + s); % 1/d, update value of repro efficiency   
        sex_index = 0; % male
        [time_2m, LEHRXQ_2m] = ode23s(@dget_LEHRXQ, [t0, t0 + 1/ k_R_mod] , LEHRXQ_im, [], par, cpar, sex_index, photo_start, upreg_start, upreg_end, pMoA, c_X, recovery, feeding_start);
        U_E0  = initial_scaled_reserve(e_lay, pars_UE0); % cm.d, scaled initial reserve
        E_0   = p_Am * U_E0; % J, initial reserve based on maternal effect
        E_egg = 0;  
        if LEHRXQ_2(end,4) >= E_0/ kap_R_mod  % && kap_R * LEHRXQ_2m(end,4) >= E_s
            t_lay_egg(icount) = time_2(end) ;  % d, time laying the egg  
            N_eggs = N_eggs+1;     
            E_egg = E_0;     
            % compute embryo dynamics         
            options = odeset('Events', @evenk_Rmbryo); a = [0; 50]; 
            ome = p_Am * w_E/ v/ mu_E/ d_E; % ome of EMBRYO : standard equation , will be replaced on special cases
            switch  pMoA_F1
                case 'pM'
                    [a, ELH_e, tevent, ye, ie] = ode23s(@get_ELH_embryo, a, [E_egg, 1e-10, 0], options, v * TC_0b, (1 + s_ej * s) * p_M * TC_0b, E_G, kap, k_J * TC_0b, E_Hb);
                    ELH0_14 = ELH_e(end,:);             % hatchling, integrate from hatch till 14 days after birth
                    ELH0_14(1) = ELH0_14(1)/ ELH0_14(2) ^3; % correct from reserve to reserve density!!! (NEW, 2024-2-27)
                    [t, ELH_14] = ode45(@get_ELH, [0, 14], ELH0_14, [], f_j, vT, g, E_m, L_m/ (1 + s_ej * s), pT_Am, kap, kT_J, E_Hp); % ELH: {J/cm^3, cm}, with {[E], L, H}
                case 'EG'
                    [a, ELH_e, tevent, ye, ie] = ode23s(@get_ELH_embryo, a, [E_egg, 1e-10, 0], options, v * TC_0b, p_M * TC_0b, (1 + s_ej * s) * E_G, kap, k_J * TC_0b, E_Hb);
                    ELH0_14 = ELH_e(end,:);             % hatchling, integrate from hatch till 14 days after birth
                    ELH0_14(1) = ELH0_14(1)/ ELH0_14(2) ^3; % correct from reserve to reserve density!!! (NEW, 2024-2-27)
                    [t, ELH_14] = ode45(@get_ELH, [0, 14], ELH0_14, [], f_j, vT, g * (1 + s_ej * s), E_m, L_m, pT_Am, kap, kT_J, E_Hp); % ELH: {J/cm^3, cm}, with {[E], L, H}                
                case 'v'
                    tox =   1/(1 + s_ej * s) ;
                    [a, ELH_e, tevent, ye, ie] = ode23s(@get_ELH_embryo, a, [E_egg, 1e-10, 0], options, v * tox * TC_0b, ...
                        p_M * TC_0b, E_G, kap, k_J * TC_0b, E_Hb);
                    ELH0_14 = ELH_e(end,:);             % hatchling, integrate from hatch till 14 days after birth
                    ELH0_14(1) = ELH0_14(1)/ ELH0_14(2) ^3; % correct from reserve to reserve density!!! (NEW, 2024-2-27)
%                     ome = p_Am * w_E/ (v*tox)/ mu_E/ d_E;
                    [t, ELH_14] = ode45(@get_ELH, [0, 14], ELH0_14, [], f_j, vT * tox, g * tox, E_m / tox, L_m, pT_Am, kap,...
                        kT_J, E_Hp); % ELH: {J/cm^3, cm}, with {[E], L, H}
                case 'pAm'
                    tox =   1/(1 + s_ej * s) ;
                    [a, ELH_e, tevent, ye, ie] = ode23s(@get_ELH_embryo, a, [E_egg, 1e-10, 0], options, v * TC_0b, p_M * TC_0b, E_G, kap, k_J * TC_0b, E_Hb);
                    ELH0_14 = ELH_e(end,:);             % hatchling, integrate from hatch till 14 days after birth                    
                    ELH0_14(1) = ELH0_14(1)/ ELH0_14(2) ^3; % correct from reserve to reserve density!!! (NEW, 2024-2-27)
                    [t, ELH_14] = ode45(@get_ELH, [0, 14], ELH0_14, [], f_j, vT, g / tox, E_m * tox, L_m * tox, pT_Am * tox, kap, kT_J, E_Hp); % ELH: {J/cm^3, cm}, with {[E], L, H}
                case 'pAm_v'
                    tox =   1/(1 + s_ej * s) ;
                    [a, ELH_e, tevent, ye, ie] = ode23s(@get_ELH_embryo, a, [E_egg, 1e-10, 0], options, tox *v * TC_0b, p_M * TC_0b, E_G, kap, k_J * TC_0b, E_Hb);
                    ELH0_14 = ELH_e(end,:);             % hatchling, integrate from hatch till 14 days after birth
                    ELH0_14(1) = ELH0_14(1)/ ELH0_14(2) ^3; % correct from reserve to reserve density!!! (NEW, 2024-2-27)
%                     ome = p_Am * w_E/ (tox * v)/ mu_E/ d_E; % for embryo, only v applicable!!
                    [t, ELH_14] = ode45(@get_ELH, [0, 14], ELH0_14, [], f_j, tox * vT, g, E_m , L_m * tox, pT_Am * tox, kap, kT_J, E_Hp); % ELH: {J/cm^3, cm}, with {[E], L, H}
                otherwise
                    [a, ELH_e, tevent, ye, ie] = ode23s(@get_ELH_embryo, a, [E_egg, 1e-10, 0], options, v * TC_0b, p_M * TC_0b, E_G, kap, k_J * TC_0b, E_Hb);
                    ELH0_14 = ELH_e(end,:);             % hatchling, integrate from hatch till 14 days after birth
                    ELH0_14(1) = ELH0_14(1)/ ELH0_14(2) ^3; % correct from reserve to reserve density!!! (NEW, 2024-2-27)
                    [t, ELH_14] = ode45(@get_ELH, [0, 14], ELH0_14, [], f_j, vT, g, E_m, L_m, pT_Am, kap, kT_J, E_Hp); % ELH: {J/cm^3, cm}, with {[E], L, H}
            end
            EWw_ey(icount) =  ye(2).^3 * (1 + ome * e_lay);     % g, embryo wet weight yolk-free embryo
            EWw_ey2(icount) = ye(2).^3 * (1 + (ye(1)/ye(2).^3)* w_E/ d_E/ mu_E);
            EWw_ey3(icount) = ELH0_14(2).^3 * (1 + ELH0_14(1)* w_E/ d_E/ mu_E);
            
            age_b(icount)  = tevent;           % d, age at hatch
            EWw_14(icount) = ELH_14(end,2).^3 * (1 + ELH_14(end,1) * w_E/ d_E/ mu_E);  % g,  wet weight 14d after hatch
            icount = icount + 1;      
        else
            EWw_ey(icount) = NaN; age_b(icount) = NaN; EWw_14(icount) = NaN; 
            EWw_ey2(icount) = NaN; EWw_ey3(icount) = NaN;
            icount = icount+1;
        end  
        [EWw_ey ; EWw_ey2; EWw_ey3];
        EWwb  = mean(EWw_ey,'omitnan'); % g, mean wet weight at hatch
        Eab  = mean(age_b,'omitnan'); % g, mean age at hatch
        EWw14 = mean(EWw_14, 'omitnan'); % g, mean wet weight at 14d    
        L = LEHRXQ_2(end,1); E = LEHRXQ_2(end,2); E_R = LEHRXQ_2(end,4); c_Q = LEHRXQ_2(end,6); % female
        M_ER = (E + E_R)/ mu_E; % mol, weight of total reserves in body
        P_WV = 1 + P_EV * M_ER/ M_V/ L^3; P_VW = 1/ P_WV; % -, partition coeff between total body and structure 
        c_QV = c_Q * P_VW; %  mol Q in structure per g 
        LEHRXQ_i = LEHRXQ_2(end,:); LEHRXQ_i(4) = E_R - E_egg/ kap_R_mod; % reduce reproductive buffer
        LEHRXQ_i(6) = c_Q - E_0 * (c_Q - c_QV)/ mu_E/ M_ER ; % reduce internal concentration
        t0 = time_2(end); time_lay = [time_lay; time_2(2:end)];  LEHRXQ_lay = [LEHRXQ_lay; LEHRXQ_2(2:end,:)];  
        if kap_R_mod * LEHRXQ_2m(end,4) >= E_s
        LEHRXQ_2m(end,4) = LEHRXQ_2m(end,4) - E_s/ kap_R_mod; % reduce reproductive buffer  
        end
        LEHRXQ_im = LEHRXQ_2m(end,:); LEHRXQ_im(4) = LEHRXQ_2m(end,4); % males
        time_lay_m = [time_lay_m; time_2m(2:end)];  LEHRXQ_lay_m = [LEHRXQ_lay_m; LEHRXQ_2m(2:end,:)];            
    end % while 
    
    time = [time_1(2:end,1); time_lay]; LEHRXQ = [LEHRXQ_1; LEHRXQ_lay]; % female
    time_m = [time_1m(2:end,1); time_lay_m]; LEHRXQ_m = [LEHRXQ_1m; LEHRXQ_lay_m]; % female
    % time-weight: females
    L = LEHRXQ(2:end,1); E = LEHRXQ(2:end,2); E_R = LEHRXQ(2:end,4); % cm, J, J, stuct, length, energy in reserve, energy in reprod reserve
    EWw_aux = L.^3 + E * w_E/ mu_E/ d_E + E_R * w_E/ mu_E; % g, wet weight - assumes no water in the reproduction buffer 
    EWw = interp1(time, EWw_aux, tWw(:,1), 'spline'); % returns the values of weight at tWw(:,1)
     % time-feeding: females    
    EcJX_f_aux = (w_X/ (mu_X * d_X)) * LEHRXQ(2:end,5); % g, cumulated ingested food
    EcJX_f = interp1(time, EcJX_f_aux, tJX(:,1), 'spline'); % cumulated ingestion at times tJX0(:,1)
    tL = [time, LEHRXQ(2:end,1)]; % d, cm, time, struct. length
    tf = [tL(1,1), upreg_start, upreg_end; f, f, f * (1 + s_m)]';
    f_L  = spline1(tL(:,1), tf);                    % -, scaled functional response at t 
    EJX_f_rate_a = (w_X/ (kap_X * mu_X * d_X)) * pT_Am * f_L .* tL(:,2).^2;  % g/d, food ingested by females per day
    EJX_f_rate = interp1(time, EJX_f_rate_a, tJX(:,1), 'spline'); % ingestion at times tJX0(:,1)
      if ~exist('t_lay_egg','var')
        EN =  0 .* tN(:,1);
      else 
        indices = find(t_lay_egg == 0); % detect moments no eggs are laid
        t_lay_egg(indices) = []; t = [startEggLaying; t_lay_egg']; % d, time
        cum_eggs = cumsum([0; ones(length(t_lay_egg),1)]); % cumulated number of eggs
        if t(end) <= tN(end,1)
            tN1 = tN(tN(:,1) <= t(end), 1);
            EN1 = spline1(tN1(:,1), [t, cum_eggs]); 
            tN2 = tN(tN(:,1) > t(end), 1);
            EN2 = ones(length(tN2),1) * cum_eggs(end);
            EN = [EN1; EN2];
        else
            EN = spline1(tN(:,1), [t, cum_eggs]);
        end
        EWw_ey(isnan(EWw_ey)) = []; EWw_14(isnan(EWw_14)) = []; %remove NaNs
        tEWw_h = [t_lay_egg' , EWw_ey'];
        tEWw_14 = [t_lay_egg' , EWw_14'];
      end  
     % time-weight: males      
    L = LEHRXQ_m(2:end,1); E = LEHRXQ_m(2:end,2); E_R = LEHRXQ_m(2:end,4); % cm, J, J, stuct, length, energy in reserve, energy in reprod reserve
    EWw_m_aux = L.^3 + E * w_E/ mu_E/ d_E + E_R * w_E/ mu_E; % g, wet weight - assumes no water in the reproduction buffer 
    EWw_m = interp1(time_m, EWw_m_aux, tWw_m(:,1), 'spline'); % returns the values of weight at tWw_m(:,1)
    % time-feeding: males
    EcJX_m_aux = (w_X/ (mu_X * d_X)) * LEHRXQ_m(2:end,5);   % g, cumulated ingested food
    EcJX_m = interp1(time_m, EcJX_m_aux, tJX(:,1), 'spline');    % cumulated ingestion at times tJX0(:,1)
    EJX_m_rate_a = (w_X/ (kap_X * mu_X * d_X)) * pT_Am * f * LEHRXQ_m(2:end,1).^2;  % g/d, food ingested by males per day
    EJX_m_rate = interp1(time_m, EJX_m_rate_a, tJX(:,1), 'spline'); % ingestion at times tJX0(:,1)
    % total cage:
    ingestRate = EJX_f_rate + EJX_m_rate; % g/d, ingestion rate per cage  
    EcJX = EcJX_f + EcJX_m; % g, cumulated food consumption per cage
end

function dELHR = get_ELHR(t, ELHR, tf, v, g, E_m, L_m, p_Am, kap, k_J, E_Hp)
  if length(tf)>1
  f  = spline1(t, tf);  % -, scaled functional response at t
  else
     f = tf;
  end
  E   = ELHR(1); % J/cm^3, reserve density [E]
  L   = ELHR(2); % cm, structural length
  E_H = ELHR(3); % J, cumulated energy invested in maturation
  E_R = ELHR(4); % J, cumulated energy invested in repro buffer
  
  dE  = (f *  p_Am - E * v)/ L;            % J/d.cm^3, change in reserve density d/dt [E]
  e   = E/ E_m;                            % -, scaled reserve density
  r   = v * (e/ L - 1/ L_m)/ (e + g);      % 1/d, specific growth rate
  dL  = L * r/ 3;                          % cm/d, change in structural length d/dt L
  pC  = E * L^3 * (v/ L - r);
  dE_H   = max(0, ((1 - kap) * pC - k_J * E_H) * (E_H < E_Hp));     % J, change in cumulated energy invested in maturation
  dE_R   = max(0, ((1 - kap) * pC - k_J * E_H) * (E_H >= E_Hp));     % J, change in cumulated energy invested in maturation
  dELHR = [dE; dL; dE_H; dE_R]; % catenate for output
end


function dELH = get_ELH(t, ELH, tf, v, g, E_m, L_m, p_Am, kap, k_J, E_Hp)
  if length(tf)>1
  f  = spline1(t, tf);  % -, scaled functional response at t
  else
     f = tf;
  end
  E   = ELH(1); % J/cm^3, reserve density [E]
  L   = ELH(2); % cm, structural length
  E_H = ELH(3); % J, cumulated energy invested in maturation
  dE  = (f *  p_Am - E * v)/ L;            % J/d.cm^3, change in reserve density d/dt [E]
  e   = E/ E_m;                            % -, scaled reserve density
  r   = v * (e/ L - 1/ L_m)/ (e + g);      % 1/d, specific growth rate
  dL  = L * r/ 3;                          % cm/d, change in structural length d/dt L
  pC  = E * L^3 * (v/ L - r);
  dE_H   = max(0, ((1 - kap) * pC - k_J * E_H) * (E_H < E_Hp));     % J, change in cumulated energy invested in maturation
  dELH = [dE; dL; dE_H]; % catenate for output
end

function dELH = get_ELH_embryo(t, ELH, v, p_M, E_G, kap, k_J, E_Hb)
  E   = ELH(1); % J, reserve E
  L   = ELH(2); % cm, structural length
  E_H = ELH(3); % J, cumulated energy invested in maturation
  L2  = L * L; L3 = L2 * L; L4 = L3 * L;      
  r   = (E * v/ L4 - p_M/ kap)/ (E/ L3 + E_G/ kap);
  pC  = E * (v/ L - r);
  % generate derivatives
  dE     = - pC;  % J/d, change in energy in reserve
  dL     = r/ 3 * L;   % cm/d, change in structural length
  dE_H   = max(0, ((1 - kap) * pC - k_J * E_H));  % J, change in cumulated energy invested in maturation
  dELH   = [dE; dL; dE_H]; % catenate for output
end

function [value,isterminal,direction] = event_p(t, ELH, tf, v, g, ~, L_m, p_Am, kap, k_J, E_Hp)
  % ELH: 3-vector with state variables [E], L, E_H
  % function to find events at fledging and puberty
  value = E_Hp - ELH(3);
  isterminal = 0; %
  direction =  0;  
end

function [value,isterminal,direction] = evenk_Rmbryo(t, ELH, v , p_M, E_G, kap, k_J, E_Hb)
  % EVHR: 4-vector with state variables E, V, E_H, E_R
  % event function to detect hatching
  value      = E_Hb - ELH(3);
  isterminal = 1; % stop at hatch
  direction  = 0; 
end

function dLEHRXQ = dget_LEHRXQ(t, LEHRXQ, par, cpar, sex_index, photo_start, upreg_start, upreg_end, pMoA, c_X, recovery, feeding_start)
  % t: scalar with time since birth
  % LEHRXQ: 6-vector with (L, E, E_H, E_R, X, Q) of juvenile and adult
  % dLEHRXQ: 6-vector with (dL/dt, dE/dt, dH/dt, dER/dt, dJX/dt, dcQ/dt)
  % recovery = 0 - no recovery, 1 - recovery; recovery after age 252 when treament 501 and 1001 
  c_X = (t > feeding_start)* (recovery == 1) * (t < 252) * c_X + (t > feeding_start) * (recovery == 0) * c_X; % mol/g, conc Q in food
  L = LEHRXQ(1);     % cm, structural length
  E = LEHRXQ(2);     % J, reserve E
  E_H = LEHRXQ(3);   % J, maturity E_H
  E_R = LEHRXQ(4);    % J, cum reproductive output
  X = LEHRXQ(5);        % J, cumulated food ingested 
  c_Q = LEHRXQ(6);    % g/ mol, scaled internal concentration
  f = par(1); s_m = par(2); c_0 = par(3); k_e = par(4); c_T = par(5); P_EV = par(6); kap = par(7); 
  k_J = par(8); p_M = par(9); E_G = par(10); v = par(11); E_Hp = par(12); kap_X = par(13);
  
  p_Am = cpar(1); L_m = cpar(2); k_M = cpar(3); mu_E = cpar(4); kap_G = cpar(5); M_V = cpar(6);
  
  L2  = L * L; L3 = L2 * L; 
  l    = L/ L_m; % -, scaled length
  M_ER = (E + E_R)/ mu_E; % mol E, mass of reserves in body
  P_WV = 1 +  P_EV * M_ER/ M_V/ L3; P_VW = 1/ P_WV; % -, partition coeff between total body and structure 
  s  = (1/ c_T) * max(0, c_Q - c_0); % stress factor
  switch pMoA % stress effect according to selected mechanism (k_R and kap_R always present!)
    case 'p_Am' % effect on assimilation/feeding
%         p_Am = p_Am * max(0, (1-s)); % original formulation --> breaks the code for me (NM)
        p_Am = p_Am ./(1+ 0.005*s); % NM (2024-01-04) -- too strong effect if not modifies!!
    case 'p_M' % effect on somatic maintenance costs
        p_M =  p_M * (1 + 0.01*s);
    case 'E_G' % effect on growth costs
        E_G  = E_G * (1 + s);
    case 'kap_X' % effect on assimilation efficiency! % NM (2024-01-04) 
%          kap_Xmod = kap_X ./(1 + 0.01*s); % NM (2024-01-04) --> we actually do NOT see a change in food consumption, but in perceived food (f)
%          f = f * (kap_Xmod/kap_X); kap_X = kap_Xmod;
         f=f./(1 + 0.05*s);
  end
  pA_extra = 0; 
  if t >= upreg_start && sex_index > 0 
     s_t      = s_m * (t - upreg_start)/ (upreg_end - upreg_start);
     f_upreg  = f * s_t; % linear increase in f from 0 to s_m ("Hypothesis 2" Marn et al 2022) 
     pA_extra = f_upreg * p_Am * L2;  % J/d; assimilation rate up-regulation; added in reproduction buffer
     p_M    = (1 + f_upreg) * p_M; % J/cm^3/d, volume linked somatic maintenance 
  end
  pA = f * p_Am * L2 + pA_extra;
  dX = (t > feeding_start) * pA/ kap_X; % J/d, ingestion rate per bird
   if  kap * E * v >= p_M * L^4 % section 4.1.5 comments to Kooy2010 
    r  = (E *  v/ L -  p_M * L^3/  kap)/ (E +  E_G  * L^3/  kap); % d^-1, specific growth rate  
   else 
     r  =  (E *  v/ L -  p_M * L^3/  kap)/ (E +  kap_G *  E_G  * L^3/  kap); % d^-1, specific growth rate                                      
   end
  pC = E * (v/ L - r); % J/d mobilisation flux
  
  if t > photo_start % NM -- this currently does nothing, but if we want to have a switch before which energy is dissipated
      dE_R = ((1 - kap) * pC - k_J * E_Hp) * (E_H >= E_Hp);  % J, change in cumulated energy invested in the reproduction buffer
  else
      dE_R = ((1 - kap) * pC - k_J * E_Hp) * (E_H >= E_Hp);  % J, DISSIPATED MOSTLY; change in cumulated energy invested in the reproduction buffer
  end
  
   dL   = r/ 3 * L;   % cm/d, change in structural length
  dE   = pA - pC;  % J/d, change in energy in reserve
  dE_H = max(0, ((1 - kap) * pC - k_J * E_H) * (E_H < E_Hp)); % J, change in cumulated energy invested in maturation  
  f      = pA/ (p_Am * L^2); % - scaled func resp 
  dc_Q    = k_e/ l * (f * c_X - P_VW * c_Q)  - c_Q * r; % mol/ g/d, c_Q, scaled internal concentration of contaminant per liter
  dLEHRXQ = [dL; dE; dE_H; dE_R; dX; dc_Q]; % pack output 
end

