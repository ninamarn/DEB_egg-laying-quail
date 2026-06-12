 close all; clearvars; fclose all;
 
global pets 
 pets = {'Colinus_virginianus_H1'}; 
% pets = {'Colinus_virginianus_H2'}; 
% check_my_pet(pets); 
% pets = {'OECD206_fluopyram'}; 
 
 
estim_options('default'); 
estim_options('max_step_number', 5e2); 
estim_options('max_fun_evals', 8e3); 
estim_options('loss_function', 'sb'); 

estim_options('pars_init_method', 2); 
estim_options('results_output', 2); 
estim_options('method', 'no'); 
estim_pars;
% prt_elas([],1)
% prt_report_AmPtox