clear all; %clc; close all; 
global pets 
global  ingestRate  pMoA_F1 pMoA
pets = {'Colinus_virginianus'}; 
% check_my_pet(pets); 

pMoA = 'k_R';
pMoA_F1 = 'E_G';
estim_options('default'); 
estim_options('loss_function', 'sb'); 
estim_options('max_step_number', 200); 
estim_options('max_fun_evals', 1e3); 
estim_options('pars_init_method', 2); 
estim_options('results_output', 3); 
estim_options('method', 'no'); 
estim_pars; 

% estim_options('pars_init_method', 1); 
% estim_pars; 
% estim_pars; 

%  return
[data, auxData, metaData, txtData, weights] = mydata_Colinus_virginianus ;
load('results_Colinus_virginianus.mat')
[prdData, info, auxData] = predict_Colinus_virginianus(par, data, auxData);

  close(7:11)

  figure % F1 generation
  hold on
  inc = 23; %eggs placed in a hatchery at day 21 and hatchlings/unhatched eggs removed on day 25
  day14 = inc+14; % total age at 14 days
  
  plot(inc,data.WwbC0, 'bo') % 299 
  plot(auxData.EabC0,prdData.WwbC0, 'bx') % 299 
  plot(inc,data.WwbC1, 'ro') % 298
  plot(auxData.EabC1,prdData.WwbC1, 'rx') % 299 
%   plot(inc,data.WwbC10, 'mo') % 298
%   plot(auxData.EabC10,prdData.WwbC10, 'mx') % 299 
  
  plot(day14,data.Ww14C0, 'bo') % 299 
  plot(auxData.EabC0+14,prdData.Ww14C0, 'bx') % 299 
  plot(day14,data.Ww14C1, 'ro') % 298
  plot(auxData.EabC1+14,prdData.Ww14C1, 'rx') % 299 
%   plot(day14,data.Ww14C10, 'mo') % 298
%   plot(auxData.EabC10+14,prdData.Ww14C10, 'mx') % 299 
print('results_F1_t-Ww', '-dpng')
  
  figure % F1 generation, different version
  hold on
%  plot([data.WwbC0, data.Ww14C0], [prdData.WwbC0,prdData.Ww14C0], 'bo', 'MarkerFaceColor', 'b')
 errorbar([auxData.mean_std.tWwhC0(1,1), auxData.mean_std.tWw14C0(1,1)], [prdData.WwbC0,prdData.Ww14C0], [auxData.mean_std.tWwhC0(1,2), auxData.mean_std.tWw14C0(1,2)], 'horizontal', 'bo', 'MarkerFaceColor', 'b')
%  errorbar([data.WwbC0, data.Ww14C0], [prdData.WwbC0,prdData.Ww14C0], [mean(auxData.se.tWwhC0), mean(auxData.se.tWw14C0)], 'horizontal', 'go', 'MarkerFaceColor', 'g')
%   plot([data.WwbC1, data.Ww14C1], [prdData.WwbC1,prdData.Ww14C1], 'ro', 'MarkerFaceColor', 'r')
errorbar([auxData.mean_std.tWwhC1(1,1), auxData.mean_std.tWw14C1(1,1)], [prdData.WwbC1,prdData.Ww14C1], [auxData.mean_std.tWwhC1(1,2), auxData.mean_std.tWw14C1(1,2)], 'horizontal', 'ro', 'MarkerFaceColor', 'r')
%  errorbar([data.WwbC1, data.Ww14C1], [prdData.WwbC1,prdData.Ww14C1], [mean(auxData.se.tWwhC1), mean(auxData.se.tWw14C1, 'omitnan')], 'horizontal', 'mo', 'MarkerFaceColor', 'm')
 plot([0 35] ,[0 35], 'k-', 'LineWidth', 0.25 ) 
 grid on
  legend({'299', '298'})
xlabel('Reported value, weight (g)')
ylabel('Predicted value, weight (g)')
print('results_F1_obs_pred', '-dpng')

  
