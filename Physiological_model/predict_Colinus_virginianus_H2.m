function [prdData, info] = predict_Colinus_virginianus_H2(par, data, auxData)
  % unpack par, data, auxData
  global ingestRate
  cPar = parscomp_st(par); vars_pull(par); 
  vars_pull(cPar);  vars_pull(data);  vars_pull(auxData);

  if E_Hx > E_Hp || f_j_B20 > 3 || f_j_B20 < 1  || f_j_JH78 >2 || f_j_JH78 < 0.6 || f_j_L62 >3 || kap_X + kap_P > 0.9999 || f_mf <0 || s_m <0
    info = 0; prdData = []; return
  end
  
  % compute temperature correction factors
 pars_T = T_A;
 TC_0b = tempcorr(temp.ab, T_ref, pars_T);
 TC_bi = tempcorr(temp.tp, T_ref, pars_T);
         
  % zero-variate data
  
  % birth 
  pars_tb = [g; k; v_Hb];
  [t_b, l_b, info] = get_tb(pars_tb, f);
 
  % start 
  pars_UE0 = [V_Hb; g; k_J; k_M; v];
  U_E0 = initial_scaled_reserve(f, pars_UE0);
  E_0  = U_E0 * p_Am; % J, energy in egg

  % birth
  L_b = L_m * l_b;                  % cm, structural length at birth at f
   Ww_b = L_b^3 * (1 + f * w);       % g, wet weight at birth at f 
%   tT_b = t_b/ k_M/ TC_jp_0b;        % d, age at birth at f and T
%   aT_b = t_0 + tT_b;                % d, time at birth at f and T
%     
  % ultimate
  l_i = f - l_T;                    % -, scaled ultimate length
  L_i = L_m * l_i;                  % cm, ultimate structural length at f
  Lw_i = L_m * l_i/ del_M;          % cm, ultimate physical length at f
  Ww_i = L_i^3 * (1 + f * ome);       % g, ultimate wet weight 

  pars_tR = [g; k; l_T; v_Hb; v_Hx; v_Hp; t_N * k_M * TC_bi];  % compose parameter vector
  [t_R, t_p, t_x, t_b, l_R, l_p, l_x, l_b, info] = get_tR(pars_tR, f); % -, scaled times & lengths at f

  % fledging
  L_x = l_x * L_m; % cm, structural length at fledging
  Ww_x = L_x^3 * (1 + f * w);       % g,  wet weight at fledging

  % puberty
  tT_p = (t_p - t_b)/ k_M/TC_bi;      % d, time since birth at puberty at f and T
  L_p = l_p * L_m; % cm, structural length at puberty
  Ww_p = L_p^3 * (1 + f * ome);  % g,  wet weight at puberty
  
  % time-weight at 14 days
%   tf = [0 14; f_j_B20 f_j_B20]';
%   [t, ELH] = ode45(@get_ELH, [0 14], [E_m, L_b, E_Hb], [], tf, v * TC_jp, g, E_m, L_m, p_Am * TC_jp, kap, k_J* TC_jp, E_Hx, E_Hp); % ELH: {J/cm^3, cm}, with {[E], L, H}
%   Ww_14 = ELH(:,2).^3 .* (1 + ELH(:,1) * w_E/ mu_E/ d_E); % g, wet weight
%   Ww_14 = Ww_14(end);
    
  % life span
  pars_tm = [g; l_T; h_a/ k_M^2; s_G];  % compose parameter vector at T_ref
  t_m = get_tm_s(pars_tm, f, l_b);      % -, scaled mean life span at T_ref
  aT_m = t_m/ k_M/TC_bi;                  % d, mean life span at T
  
  % pack to output
%   prdData.ab = aT_b;
%   prdData.tp = tT_p;
  prdData.am = aT_m;
  prdData.Li  = Lw_i;
%   prdData.Wwb = Ww_b;
%   prdData.Wwx = Ww_x;
%   prdData.Wwp = Ww_p;    
  prdData.Wwi = Ww_i;
%   prdData.Ww14 = Ww_14;

%% ============== UNI_VARIATE ==========

% a-Wwe data for embryo
  a = [0; max(1e-3, aWe(:,1) - t_0)]; 
  [a, LUH] = ode45(@dget_LUH, a, [1e-10 U_E0/TC_bi 0], [], kap, v *TC_bi, k_J *TC_bi, g, L_m); 
  LUH(1,:) = [];
  L = LUH(:,1);  
  EWw_e = L.^3 * (1 + f * w);            % g, wet weight
  
   a = [0; max(1e-3, aWe2(:,1) - t_0)]; 
  [a, LUH] = ode45(@dget_LUH, a, [1e-10 U_E0/TC_bi 0], [], kap, v *TC_bi, k_J *TC_bi, g, L_m); 
  LUH(1,:) = [];
  L = LUH(:,1);  
  EWw_e2 = L.^3 * (1 + f * w);            % g, wet weight
  
  a = [0; max(1e-3, tLe(:,1) - t_0)]; 
  [a, LUH] = ode45(@dget_LUH, a, [1e-10 U_E0/TC_bi 0], [], kap, v *TC_bi, k_J *TC_bi, g, L_m); 
  LUH(1,:) = [];
  L = LUH(:,1);  
  ELw_e = 10 * L/ del_Me; % mm, embryo length 
  
    % JoneHugh1978
  % time-weight: varying food
  tf = [0 20 65 100; f_j_JH78 f_j_JH78 f f]';
  options = odeset('Events', @event_xp);
  [t, ELH, te, ye, ie] = ode45(@get_ELH, [tW(:,1); tW(end,1)+20], [E_m, L_b, E_Hb], options, tf, v * TC_bi, g, E_m, L_m, p_Am * TC_bi, kap, k_J* TC_bi, E_Hx, E_Hp); % ELH: {J/cm^3, cm}, with {[E], L, H}
  ELH(end,:) = [];
  EWw = ELH(:,2).^3 .* (1 + ELH(:,1) * w_E/ mu_E/ d_E); % g, wet weight
  Ww_x = ye(1,2).^3 .* (1 + ye(1,1) * w_E/ mu_E/ d_E); % g, wet weight at fledging
  tT_p = te(2);  % d, time since birth at puberty at f and T
  Ww_p = ye(2,2).^3 .* (1 + ye(2,1) * w_E/ mu_E/ d_E); % g, wet weight at puberty
 
  % customized filter 
  if tT_p > tWw0(1,1)
      info = 0; prdData = []; return
  end
  
  %% time-weight, time-reproduction, up-regulation for the females during
  % egg-laying  
  % Bayer:  
  LEHR_0 = [ye(2,2); ye(2,1)*ye(2,2)^3; ye(2,3); 0; 0]; % initial conditions from JoneHugh1978 simulation
  upreg_start = feed.tJX0(1); upreg_end =feed.tJX0(2);   % start/end of upregulation in feeding
  pars_LEHR = [kap, TC_bi * v, TC_bi * k_J, TC_bi * p_M, E_G, E_Hp, kap_R, kap_G, TC_bi * p_Am, kap_X];

  tspan = linspace(tT_p, egg.t0_egg_lay, 200);
  N_eggs = 0; icount = 1; 
  sex_index = 1; % female
  [time_1, LEHR_1] = ode45(@dget_LEHR_H2, tspan, LEHR_0, [], pars_LEHR, f_mf, s_m, sex_index, upreg_start, upreg_end); 
  sex_index = 0; % male
  [time_1m, LEHR_1m] = ode45(@dget_LEHR_H2, tspan, LEHR_0, [], pars_LEHR, f_mf, s_m, sex_index, upreg_start, upreg_end); 

  t0 = egg.t0_egg_lay;  % start of egg laying
  END_Exp = tWw0(end,1); % end of experiment
  %
  time_lay = []; time_lay_m = []; LEHR_lay = []; LEHR_lay_m = [];
  LEHR_i = LEHR_1(end,:); LEHR_im = LEHR_1m(end,:);
  while t0 < END_Exp 
      sex_index = 1; % female
      e_lay = LEHR_i(2)/LEHR_i(1)^3/E_m; % scaled reserve density of the mother at egg laying
      U_E0 = initial_scaled_reserve(e_lay, pars_UE0);
      E_0 = p_Am * U_E0;                 % J, initial reserve based on maternal effect
      
       % new filter to constrain E_0 values!
%   U_E0_min = initial_scaled_reserve(max(eb_min), pars_UE0);  % J, 'initial reserve';
%   E_0min = p_Am * U_E0_min;  
   E_0min = 7.3 * mu_E * d_E/w_E;    % 8.8g min egg size from SmitGrac1996 -> model crasha na E_0>7.3 *mu_E * d_E/w_E
  E_0max = 11.6 * mu_E * d_E/w_E; % 11.6g max egg size from SmitGrac1996
  if (E_0 < E_0min || E_0 > E_0max)
      prdData = []; info = 0; return
  end
      
      
      [time_2, LEHR_2] = ode45(@dget_LEHR_H2, [t0, t0+1/k_R] , LEHR_i, [], pars_LEHR, f_mf, s_m, sex_index, upreg_start, upreg_end);
      sex_index = 0; % male
      [time_2m, LEHR_2m] = ode45(@dget_LEHR_H2, [t0, t0+1/k_R] , LEHR_im, [], pars_LEHR, f_mf, s_m, sex_index, upreg_start, upreg_end);
      % check if egg laying is possible E_R should exceed E_0 to lay egg including overhead costs  
      % else wait another t_e=1/k_R days  
      E_egg = 0;  
      if kap_R * LEHR_2(end,4) >= E_0  
          t_lay_egg(icount) = time_2(end);   % d, time laying the egg   
          N_eggs = N_eggs+1;     
          E_egg = E_0;     
          E0_var(icount) = E_egg;    % J, vector with egg sizes
      
          % compute embryo dynamics         
          options = odeset('Events', @event_embryo); 
          a = [0; 50]; 
          [a, ELH_e, tevent, ye, ie] = ode23s(@get_ELH_embryo, a, [E_egg, 1e-10, 0], options, v *TC_bi, p_M *TC_bi, E_G, kap, k_J *TC_bi, E_Hb);      
%           EWw_ey(icount) = ye(2).^3 + ye(1)* w_E/d_E/mu_E;  % g, wet weight, embryo + yolk     
          EWw_ey(icount) =  ye(2).^3 * (1 + e_lay * w);     % g, embryo wet weight embryo (yolk not included)
          age_b(icount) = tevent;           % d, age at hatch
          % hatchling, integrate from hatch till 14 days after hatch
          ELH0_14 = ELH_e(end,:);
          tf = [0 14; f_j_B20 f_j_B20]';
          [t, ELH_14] = ode45(@get_ELH, [0, 14], ELH0_14, [], tf, v * TC_bi, g, E_m, L_m, p_Am * TC_bi, kap, k_J* TC_bi, E_Hx, E_Hp); % ELH: {J/cm^3, cm}, with {[E], L, H}
          EWw_14(icount) = ELH_14(end,2).^3*(1 + ELH_14(end,1)* w_E/d_E/mu_E);  % g,  wet weight 14d after hatch
          icount = icount+1;           
      end   
      % female
      LEHR_2(end,4) = LEHR_2(end,4) - E_egg/kap_R; % reduce reproductive buffer  
      % initialize variables for the next integration        
      LEHR_i = LEHR_2(end,:); LEHR_i(4) = LEHR_2(end,4); t0 = time_2(end);  
      time_lay = [time_lay; time_2(2:end)];  
      LEHR_lay = [LEHR_lay; LEHR_2(2:end,:)];  
      %
      % male
      LEHR_2m(end,4) = LEHR_2m(end,4) - E_sperm/kap_R; % reduce reproductive buffer  
      % initialize variables for the next integration        
      LEHR_im = LEHR_2m(end,:); LEHR_im(4) = LEHR_2m(end,4);
      time_lay_m = [time_lay_m; time_2m(2:end)];  
      LEHR_lay_m = [LEHR_lay_m; LEHR_2m(2:end,:)];  
  end
  % female
  time = [time_1(2:end,1); time_lay]; 
  LEHR = [LEHR_1; LEHR_lay];
  % male
  time_m = [time_1m(2:end,1); time_lay_m]; 
  LEHR_m = [LEHR_1m; LEHR_lay_m];

  % time-weight: females
  L = LEHR(2:end,1); % cm, struct. length
  E = LEHR(2:end,2); % J, energy in reserve
  E_R = LEHR(2:end,4); % J, energy in reprod reserve
  EWw0_aux = L.^3 + E * w_E/ mu_E/ d_E + E_R * w_E/ mu_E; % g, wet weight - assumes no water in the reproduction buffer 
  EWw0 = interp1(time, EWw0_aux, tWw0(:,1), 'spline'); % returns the values of weight at tWw0(:,1)
  
  % time-feeding: females    
  EJX0_f_aux = (w_X/(mu_X*d_X))*LEHR(2:end,5); % g, cumulated ingested food
  EJX0_f =interp1(time, EJX0_f_aux, tJX0(:,1), 'spline'); % cumulated ingestion at times tJX0(:,1)
  %
  tL = [time, LEHR(2:end,1)]; % d, cm, time, struct. length
  tf =[ tL(1,1), upreg_start, upreg_end; f_mf, f_mf, f_mf*(1 + s_m)]';
  f_L  = spline1(tL(:,1), tf);                    % -, scaled functional response at t 
  EJX0_f_rate_a = (w_X/(kap_X*mu_X*d_X))*TC_bi * p_Am * f_L .* tL(:,2).^2;  % g/d, food ingested by females per day
  EJX0_f_rate =interp1(time, EJX0_f_rate_a, tJX0(:,1), 'spline'); % ingestion at times tJX0(:,1)

  % cumulated number of eggs  
  t = [egg.t0_egg_lay t_lay_egg]'; % d, time
  cum_eggs = cumsum([0; ones(length(t_lay_egg),1)]); % cumulated number of eggs
  EN0 = interp1(t, cum_eggs, tN0(:,1), 'spline');
  
   % combine predictions per week 
  weeks = floor((t_lay_egg)/7);
  w1=weeks(1); w2 = weeks(length(weeks));
  for i= w1 : w2
      wWb_mean(i-w1+1) = mean(EWw_ey(weeks == i));
      wWb_std(i-w1+1) = std(EWw_ey(weeks == i));
      wW14_mean(i-w1+1) = mean(EWw_14(weeks == i));
      wW14_std(i-w1+1) = std(EWw_14(weeks == i));
  end
%    week_count = 1:w2-w1+1;
%   EWwb = interp1(week_count, wWb_mean, tWwb(:,1), 'spline'); % returns the values of weight at birth at weeks tWwb(:,1)
%   EWw14 = interp1(week_count, wW14_mean, tWw14(:,1), 'spline'); % returns the values of weight at 14-day at weeks tWw14(:,1)

 
  %%
  % time-weight: males     
  L = LEHR_m(2:end,1); % cm, struct. length
  E = LEHR_m(2:end,2); % J, energy in reserve
  E_R = LEHR_m(2:end,4); % J, energy in reprod reserve   
  EWw0_m_aux = L.^3 + E * w_E/ mu_E/ d_E + E_R * w_E/ mu_E; % g, wet weight - assumes no water in the reproduction buffer 
  EWw0_m = interp1(time_m, EWw0_m_aux, tWw0_m(:,1), 'spline'); % returns the values of weight at tWw0_m(:,1)

  % time-feeding: males
  EJX0_m_aux = (w_X/(mu_X*d_X))*LEHR_m(2:end,5);   % g, cumulated ingested food
  EJX0_m =interp1(time_m, EJX0_m_aux, tJX0(:,1), 'spline');    % cumulated ingestion at times tJX0(:,1)
  %
  EJX0_m_rate_a = (w_X/(kap_X*mu_X*d_X))*TC_bi * p_Am * f_mf * LEHR_m(2:end,1).^2;  % g/d, food ingested by males per day
  EJX0_m_rate =interp1(time_m, EJX0_m_rate_a, tJX0(:,1), 'spline'); % ingestion at times tJX0(:,1)
  %
  ingestRate = EJX0_f_rate + EJX0_m_rate; % g/d, ingestion rate per cage  
  EJX0 =EJX0_f+EJX0_m; % g, cumulated food consumption per cage
%% 
  % Lyon1962  
  tf = [0 15 50 100; f_j_L62 f_j_L62 f f]'; 
  [t, ELH] = ode45(@get_ELH, tW2(:,1), [E_m, L_b, E_Hb], [], tf, v * TC_bi, g, E_m, L_m, p_Am * TC_bi, kap, k_J* TC_bi, E_Hx, E_Hp); % ELH: {J/cm^3, cm}, with {[E], L, H}
  ELw = ELH(:,2)/del_Mt; % cm, tarsus length
  EWw2 = ELH(:,2).^3 .* (1 + ELH(:,1) * w_E/ mu_E/ d_E); % g, wet weight

  % NewsBeak2008
  f = f3; 
  pars_lb = [g; k; v_Hb];                               % compose parameters
  ir_B = 3/ k_M + 3 * f * L_m/ v; rT_B =TC_bi/ ir_B;    % d, 1/von Bert growth rate
  L_i = f * L_m - L_T; L_b = get_lb(pars_lb, f) * L_m;  % cm, length at birth, ultimate
  L = L_i - (L_i - L_b) * exp( - rT_B * tW3(:,1));      % cm, structural length at time
  EWw3 = L.^3 * (1 + f * w);                            % g, wet weight

  
 % pack to output
 prdData.ab = mean(age_b);
 prdData.Wwb = mean(EWw_ey);
 prdData.Ww14 = mean(EWw_14);
 prdData.tp = tT_p;
 prdData.Wwx = Ww_x;
 prdData.Wwp = Ww_p;    
%  
%  prdData.tWwb = EWwb;
%  prdData.tWw14 = EWw14;

 prdData.tWw0 = EWw0; 
 prdData.tWw0_m = EWw0_m; 
 prdData.tJX0 = EJX0; 
 prdData.tN0  = EN0;
 prdData.tW   = EWw;
 prdData.tW2  = EWw2;
 prdData.tL  = ELw;
 prdData.tW3  = EWw3;
 prdData.tLe  = ELw_e;
 prdData.aWe  = EWw_e;
 prdData.aWe2 = EWw_e2;
 
 prdData.W0_var = w_E/ mu_E/ d_E * E0_var;
 prdData.Ww_ey = EWw_ey;
 prdData.Ww_14 = EWw_14;

 prdData.wWb_mean = wWb_mean;
 prdData.wWb_std = wWb_std;
 prdData.wW14_mean = wW14_mean;
 prdData.wW14_std = wW14_std;
end

function dELH = get_ELH(t, ELH, tf, v, g, E_m, L_m, p_Am, kap, k_J, E_Hx, E_Hp)
  E = ELH(1); % J/cm^3, reserve density [E]
  L = ELH(2); % cm, structural length
  E_H = ELH(3); % J, cumulated energy invested in maturation
  
  f  = spline1(t, tf);                    % -, scaled functional response at t
  dE = (f * p_Am - E * v)/ L;            % J/d.cm^3, change in reserve density d/dt [E]
  e  = E/ E_m;                            % -, scaled reserve density
  r  = v * (e/ L - 1/ L_m)/ (e + g);      % 1/d, specific growth rate
  dL = L * r/ 3;                         % cm/d, change in structural length d/dt L
  pC  = E * L^3 * (v/ L - r);
  dE_H   = max(0, ((1 - kap) * pC - k_J * E_H) * (E_H<E_Hp));     % J, change in cumulated energy invested in maturation

  dELH = [dE; dL; dE_H]; % catenate for output
end

function dELH = get_ELH_embryo(t, ELH, v, p_M, E_G, kap, k_J, E_Hb)
  E = ELH(1); % J, reserve E
  L = ELH(2); % cm, structural length
  E_H = ELH(3); % J, cumulated energy invested in maturation
  
  L2  = L * L; L3 = L2 * L; L4 = L3 * L;      
  r   = (E * v/ L4 - p_M/ kap)/ (E/ L3 + E_G/ kap);
  pC  = E * (v/ L - r);
  % generate derivatives
  dE     = - pC;  % J/d, change in energy in reserve
  dL   = r/ 3 * L;   % cm/d, change in structural length
  dE_H   = max(0, ((1 - kap) * pC - k_J * E_H));  % J, change in cumulated energy invested in maturation

  dELH = [dE; dL; dE_H]; % catenate for output
end
%
function [value,isterminal,direction] = event_xp(t, ELH, tf, v, g, ~, L_m, p_Am, kap, k_J, E_Hx, E_Hp)
  % ELH: 3-vector with state variables [E], L, E_H
  % function to find events at fledging and puberty
  value = [E_Hx; E_Hp] - ELH(3);
  isterminal = [0; 0]; % NO stop at fledging
  direction = [0; 0];  
end
%
function [value,isterminal,direction] = event_embryo(t, ELH, v , p_M, E_G, kap, k_J, E_Hb)
  % EVHR: 4-vector with state variables E, V, E_H, E_R
  % event function to detect hatching

  value = E_Hb - ELH(3);
  isterminal = 1; % stop at hatch
  direction = 0; 
end