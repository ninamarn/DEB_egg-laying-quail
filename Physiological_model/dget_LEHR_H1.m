function dLEHR = dget_LEHR_H1(t, LEHR, p, f_mf, s_m, sex_index, upreg_start, upreg_end)
  %% H1 : energy assimilated during feeding upregulation (pA_extra) allocated directly into the repro buffer   

  % t: scalar with time since birth
  % LEHR: 4-vector with (L, E, E_H, E_R) of juvenile and adult
  % dLEHR: 4-vector with (dL/dt, dE/dt, dH/dt, dER/dt)
  
  
  % unpack
  L = LEHR(1);     % cm, structural length
  E = LEHR(2);     % J, reserve E
  E_H = LEHR(3);   % J, maturity E_H
  E_R = LEHR(4);    % #/d, cum reproductive output
  X = LEHR(5);
  kap = p(1); v = p(2); k_J = p(3); p_M = p(4); E_G = p(5); 
  E_Hp = p(6); kap_R = p(7); kap_G = p(8); p_Am = p(9); kap_X = p(10);
  pA_extra = 0; 
  if t >= upreg_start && sex_index > 0    % up-regulation of females during ovulation
     s_t = s_m*(t-upreg_start)/(upreg_end-upreg_start);
     f_upreg = f_mf * s_t; % linear increase in f from 0 to s_m  Hypothesis 1
     pA_extra = f_upreg * p_Am * L^2;  % J/d; assimilation rate up-regulation; added in reproduction buffer
  end  
  pA = f_mf * p_Am * L^2; %J/d, energy assimiled
  dX = (t > 112) * (pA + pA_extra)/kap_X; % g/d, ingestion rate per bird  

  % --- starvation module! ----
  if  kap * E * v >= p_M * L^4 % section 4.1.5 comments to Kooy2010
    r  = (E *  v/ L -  p_M * L^3/  kap)/ (E +  E_G  * L^3/  kap); % d^-1, specific growth rate  
  else 
    r  =  (E *  v/ L -  p_M * L^3/  kap)/ (E +  kap_G *  E_G  * L^3/  kap); % d^-1, specific growth rate                                      
  end
% --- end starvation module! ----
  
pC  = E * (v/ L - r);
  % generate derivatives
  dE    = pA - pC;  % J/d, change in energy in reserve                          
  dL    = r/ 3 * L; % cm/d, change in structural length
  dE_R  = ((1 - kap) * pC - k_J * E_Hp + pA_extra) * (E_H >= E_Hp); % J/d, change in energy invested in repro 
  dE_H  = ((1 - kap) * pC - k_J * E_H) * (E_H < E_Hp); % J/d, change in cumulated energy invested in maturation
  dLEHR = [dL; dE; dE_H; dE_R; dX]; % pack output 
end