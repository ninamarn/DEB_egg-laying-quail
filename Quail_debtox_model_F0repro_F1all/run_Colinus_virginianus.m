clear all; clc; close all; 
global pets 
global  ingestRate  pMoA_F1 pMoA
pets = {'Colinus_virginianus'}; 
%check_my_pet(pets); 

pMoA = ''; % options: 'p_Am', 'p_M', 'E_G', 'kap_X' ; k_R and kap_R affected always (in code) -- p_M and p_Am break the code for me
pMoA_F1 = 'pAm_v'; % options: 'pAm', 'v', 'pAm_v', 'pM', 'EG',  blank (or 'no')

switch  pMoA_F1
    case 'pAm'
        pets = {'Colinus_virginianus_pAm'};
    case 'v'
        pets = {'Colinus_virginianus_v'};
    case 'pAm_v'
        pets = {'Colinus_virginianus_pAm_v'};    
    case 'pM'
        pets = {'Colinus_virginianus_pM'};
    case 'EG'
        pets = {'Colinus_virginianus_EG'};    
end


estim_options('default'); 
estim_options('loss_function', 'su'); 
estim_options('max_step_number', 500); 
estim_options('max_fun_evals', 5e3); 
estim_options('pars_init_method', 2); 
estim_options('results_output', 2); 
estim_options('method', 'no'); 
estim_pars;

 close(13:21) %close most figs with legends

% estim_options('results_output', -2);
% estim_options('pars_init_method', 1);
% estim_options('method', 'nm');
% estim_options('loss_function', 'sb'); 
% estim_pars; 
% estim_pars; 
% estim_pars; 
% estim_pars; 
% estim_options('max_step_number', 5e3); 
% estim_options('results_output', -3); 
% estim_pars; 
% 
% 
% return  %<--- if running estimation, you do not necessarily need this part onwards
%%
switch  pMoA_F1
    case 'no'
        [data, auxData, metaData, txtData, weights] = mydata_Colinus_virginianus;
        load('results_Colinus_virginianus.mat')
        [prdData, info] = predict_Colinus_virginianus(par, data, auxData);              
    otherwise
        eval(['[data, auxData, metaData, txtData, weights] = mydata_Colinus_virginianus_', pMoA_F1] )  ;
        eval(['load(''results_Colinus_virginianus_',pMoA_F1 ,'.mat'')'])
        eval(['[prdData, info] = predict_Colinus_virginianus_',pMoA_F1, '(par, data, auxData);'])       
end
eval(['save resultsF0', pMoA, '_F1', pMoA_F1] )

rawData = 1;
if rawData
    dWwb = [auxData.mean_std.WwbC0(1,1), auxData.mean_std.WwbC250(1,1), auxData.mean_std.WwbC500(1,1), auxData.mean_std.WwbC501(1,1), auxData.mean_std.WwbC1000(1,1), auxData.mean_std.WwbC1001(1,1)]';
    sdWwb = [auxData.mean_std.WwbC0(1,2), auxData.mean_std.WwbC250(1,2), auxData.mean_std.WwbC500(1,2), auxData.mean_std.WwbC501(1,2), auxData.mean_std.WwbC1000(1,2), auxData.mean_std.WwbC1001(1,2)]';
    dWw14 = [auxData.mean_std.Ww14C0(1,1), auxData.mean_std.Ww14C250(1,1), auxData.mean_std.Ww14C500(1,1), auxData.mean_std.Ww14C501(1,1), auxData.mean_std.Ww14C1000(1,1), auxData.mean_std.Ww14C1001(1,1)]';
    sdWw14 = [auxData.mean_std.Ww14C0(1,2), auxData.mean_std.Ww14C250(1,2), auxData.mean_std.Ww14C500(1,2), auxData.mean_std.Ww14C501(1,2), auxData.mean_std.Ww14C1000(1,2), auxData.mean_std.Ww14C1001(1,2)]';
else % means of means
    dWwb = [data.WwbC0, data.WwbC250, data.WwbC500, data.WwbC501, data.WwbC1000, data.WwbC1001]';
    sdWwb = [auxData.se.WwbC0, auxData.se.WwbC250, auxData.se.WwbC500, auxData.se.WwbC501, auxData.se.WwbC1000, auxData.se.WwbC1001]';
    dWw14 = [data.Ww14C0, data.Ww14C250, data.Ww14C500, data.Ww14C501, data.Ww14C1000, data.Ww14C1001]';
    sdWw14 = [auxData.se.Ww14C0, auxData.se.Ww14C250, auxData.se.Ww14C500, auxData.se.Ww14C501, auxData.se.Ww14C1000, auxData.se.Ww14C1001]';
end
pWwb = [prdData.WwbC0, prdData.WwbC250, prdData.WwbC500, prdData.WwbC501, prdData.WwbC1000, prdData.WwbC1001]';
pWw14 = [prdData.Ww14C0, prdData.Ww14C250, prdData.Ww14C500, prdData.Ww14C501, prdData.Ww14C1000, prdData.Ww14C1001]';

figure(100) % F1 generation, 
% subplot(1,2,1) % Ww_b
  hold on
%  plot([data.WwbC0, data.Ww14C0], [prdData.WwbC0,prdData.Ww14C0], 'bo', 'MarkerFaceColor', 'b')
for ii = 1: length(dWwb) 
errorbar(dWwb(ii), pWwb(ii), sdWwb(ii), 'horizontal', 'o')
end
plot([4.5 7] ,[4.5 7], 'k-', 'LineWidth', 0.25 ) 
  grid on
legend({'299-0', '299-250', '299-500', '299-500r', '299-1000', '299-1000r'})
ylabel('Predicted value, weight (g)')


figure (101)
% subplot(1,2,2) % F1 generation, 14 days
  hold on
for ii = 1: length(dWw14) 
errorbar(dWw14(ii), pWw14(ii), sdWw14(ii), 'horizontal', 'o')
end
plot([25 45] ,[25 45], 'k-', 'LineWidth', 0.25 ) 
 grid on
legend({'299-0', '299-250', '299-500', '299-500r', '299-1000', '299-1000r'})
xlabel('Reported value, weight (g)')
ylabel('Predicted value, weight (g)')


% rawData = 1;
    dWwb = [auxData.mean_std.WwbC1(1,1), auxData.mean_std.WwbC10(1,1), auxData.mean_std.WwbC50(1,1), auxData.mean_std.WwbC80(1,1), auxData.mean_std.WwbC180(1,1)]';
    sdWwb = [auxData.mean_std.WwbC1(1,2), auxData.mean_std.WwbC10(1,2), auxData.mean_std.WwbC50(1,2), auxData.mean_std.WwbC80(1,2), auxData.mean_std.WwbC180(1,2)]';
    dWw14 = [auxData.mean_std.Ww14C1(1,1), auxData.mean_std.Ww14C10(1,1), auxData.mean_std.Ww14C50(1,1), auxData.mean_std.Ww14C80(1,1), auxData.mean_std.Ww14C180(1,1)]';
    sdWw14 = [auxData.mean_std.Ww14C1(1,2), auxData.mean_std.Ww14C10(1,2), auxData.mean_std.Ww14C50(1,2), auxData.mean_std.Ww14C80(1,2), auxData.mean_std.Ww14C180(1,2)]';
pWwb = [prdData.WwbC1, prdData.WwbC10, prdData.WwbC50, prdData.WwbC80, prdData.WwbC180]';
pWw14 = [prdData.Ww14C1, prdData.Ww14C10, prdData.Ww14C50, prdData.Ww14C80, prdData.Ww14C180]';

figure(102) % F1 generation, 
% subplot(1,2,1) % Ww_b
  hold on
%  plot([data.WwbC0, data.Ww14C0], [prdData.WwbC0,prdData.Ww14C0], 'bo', 'MarkerFaceColor', 'b')
for ii = 1: length(dWwb) 
errorbar(dWwb(ii), pWwb(ii), sdWwb(ii), 'horizontal', 'o')
end
plot([4.5 6.5] ,[4.5 6.5], 'k-', 'LineWidth', 0.25 ) 
  grid on
legend({'298-0', '298-10', '298-50', '298-80', '298-180'})
ylabel('Predicted value, weight (g)')

figure(103)
% subplot(1,2,2) % F1 generation, 14 days
  hold on
for ii = 1: length(dWw14) 
errorbar(dWw14(ii), pWw14(ii), sdWw14(ii), 'horizontal', 'o')
end
plot([25 30] ,[25 30], 'k-', 'LineWidth', 0.25 ) 
  grid on
legend({'298-0', '298-10', '298-50', '298-80', '298-180'})
xlabel('Reported value, weight (g)')
ylabel('Predicted value, weight (g)')


%%
% -------- individual data for calculations like Fig 4 in Martin et al
 Wwh14 = auxData.Wwh14_all;  
plotting = 1; 
plot_FigDiff(Wwh14, plotting, prdData)

eval(['cd results_', pMoA_F1 , ''])

% AmP figures
names = {'01_females299';'02_males299'; '03_eggs299'; '04_ingRates299'; '05_ingCum299'; ...
    '06_females298';'07_males298'; '08_eggs298'; '09_ingRates298'; '10_ingCum298'};
for figNo = 1:10
    eval(['saveas(figure(figNo),''fig', names{figNo}, '.fig'')'])
end
% extra figures
figure(100)
print('Fig_F1_obs_pred_WWb_299', '-dpng')
saveas(gcf, 'fig12_F1_Wwb_299.fig')
figure(101)
print('Fig_F1_obs_pred_WW14_299', '-dpng')
saveas(gcf, 'fig13_F1_Ww14_299.fig')
figure(102)
print('Fig_F1_obs_pred_WWb_298', '-dpng')
saveas(gcf, 'fig14_F1_Wwb_298.fig')
figure(103)
print('Fig_F1_obs_pred_WW14_298', '-dpng')
saveas(gcf, 'fig15_F1_Ww14_298.fig')
figure (200)
print('Fig_F1_Fig4', '-dpng')
saveas(gcf, 'fig20_F1_Fig4.fig')

cd ../


%%%%%

%%
return
 labels = categorical({'299-0', '299-250', '299-500', '299-500r', '299-1000', '299-1000r'});
labels = reordercats(labels, {'299-0', '299-250', '299-500', '299-500r', '299-1000', '299-1000r'});
figure(50)
b = bar(labels, dpWwb, 'FaceColor','flat');
b(1).CData = [1 0 0];
b(2).CData = [0 0 1];
xlabel('treatments')
ylabel('wet weight at hatch, g')
legend('data', 'predictions')
title('effect on costs for growth')
hold on;
              set(gca,'Fontsize',10); 
              set(gcf,'PaperPositionMode','manual');
              set(gcf,'PaperUnits','points'); 
              set(gcf,'PaperPosition',[0 0 350 250]); % left bottom width height
 print('results_Colinus_virginianus_09.png', '-dpng')


figure(51)
b = bar(labels, dpWw14, 'FaceColor','flat');
b(1).CData = [1 0 0];
b(2).CData = [0 0 1];
xlabel('treatments')
ylabel('wet weight at 14 day after hatch, g')
legend('data', 'predictions')
title('effect on costs for growth')
hold on;
              set(gca,'Fontsize',10); 
              set(gcf,'PaperPositionMode','manual');
              set(gcf,'PaperUnits','points'); 
              set(gcf,'PaperPosition',[0 0 350 250]); % left bottom width height
 print('results_Colinus_virginianus_10.png', '-dpng')



[data, auxData, metaData, txtData, weights] = mydata_Colinus_virginianus ;
load('results_Colinus_virginianus.mat')
  % get predictions
  data2plot = data;              % copy data to Prd_data
  
  
  data2plot.tWwC0= data.tWwC0(:,1); 
  data2plot.tWwC250= data.tWwC250(:,1);  
  data2plot.tWwC500= data.tWwC500(:,1); 
   data2plot.tWwC501= data.tWwC501(:,1); 
  data2plot.tWwC1000= data.tWwC1000(:,1);  
  data2plot.tWwC1001= data.tWwC1001(:,1);  
 
  data2plot.tNC0 = data.tNC0(:,1);
  data2plot.tNC250 = data.tNC250(:,1); 
  data2plot.tNC500 = data.tNC500(:,1);
  data2plot.tNC501 = data.tNC501(:,1);
  data2plot.tNC1000 = data.tNC1000(:,1);
  data2plot.tNC1001 = data.tNC1001(:,1);

  [prdData, info] = predict_Colinus_virginianus(par, data2plot, auxData);

  EWwC0_NRMSE = prdData.tWwC0; % predictions (dependent variable) second set
  EWwC250_NRMSE = prdData.tWwC250; 
  EWwC500_NRMSE = prdData.tWwC500; 
  EWwC501_NRMSE = prdData.tWwC501;
  EWwC1000_NRMSE = prdData.tWwC1000; 
  EWwC1001_NRMSE = prdData.tWwC1001;

  ENC0_NRMSE = prdData.tNC0; % predictions (dependent variable) second set
  ENC250_NRMSE = prdData.tNC250; 
  ENC500_NRMSE = prdData.tNC500; 
  ENC501_NRMSE = prdData.tNC501;
  ENC1000_NRMSE = prdData.tNC1000;
  ENC1001_NRMSE = prdData.tNC1001;

  NRMSE_tWwC0 = sqrt(sum((data.tWwC0(:,2)- EWwC0_NRMSE).^2)/size(data.tWwC0(:,2),1))/mean(data.tWwC0(:,2))*100;
  NRMSE_tWwC250 = sqrt(sum((data.tWwC250(:,2)- EWwC250_NRMSE).^2)/size(data.tWwC250(:,2),1))/mean(data.tWwC250(:,2))*100;
  NRMSE_tWwC500 = sqrt(sum((data.tWwC500(:,2)- EWwC500_NRMSE).^2)/size(data.tWwC500(:,2),1))/mean(data.tWwC500(:,2))*100;
  NRMSE_tWwC501 = sqrt(sum((data.tWwC501(:,2)- EWwC501_NRMSE).^2)/size(data.tWwC501(:,2),1))/mean(data.tWwC501(:,2))*100;
  NRMSE_tWwC1000 = sqrt(sum((data.tWwC1000(:,2)- EWwC1000_NRMSE).^2)/size(data.tWwC1000(:,2),1))/mean(data.tWwC1000(:,2))*100;
  NRMSE_tWwC1001 = sqrt(sum((data.tWwC1001(:,2)- EWwC1001_NRMSE).^2)/size(data.tWwC1001(:,2),1))/mean(data.tWwC1001(:,2))*100;
  
  NRMSE_growth = sqrt(sum([(data.tWwC0(:,2)- EWwC0_NRMSE);...
      (data.tWwC250(:,2)- EWwC250_NRMSE);...
      (data.tWwC500(:,2)- EWwC500_NRMSE);...
      (data.tWwC501(:,2)- EWwC501_NRMSE); ...
      (data.tWwC1000(:,2)- EWwC1000_NRMSE); ...
      (data.tWwC1001(:,2)- EWwC1001_NRMSE)].^2)/...
      size([data.tWwC0(:,2);...
      data.tWwC250(:,2);...
      data.tWwC500(:,2);...
      data.tWwC501(:,2); ...
      data.tWwC1000(:,2); ...
      data.tWwC1001(:,2)],1))/...
      mean([ data.tWwC0(:,2); data.tWwC250(:,2); data.tWwC500(:,2); data.tWwC501(:,2) ;data.tWwC1000(:,2); data.tWwC1001(:,2)]);
      %(max([ data.tWwC0(:,2); data.tWwC250(:,2); data.tWwC500(:,2); data.tWwC501(:,2)])- min([ data.tWwC0(:,2); data.tWwC250(:,2); data.tWwC500(:,2); data.tWwC501(:,2)]));
 NRMSE_growth

 NRMSE_growth = [0,NRMSE_tWwC0,NRMSE_tWwC250, NRMSE_tWwC500, NRMSE_tWwC501, NRMSE_tWwC1000, NRMSE_tWwC1001];
  save('NRMSE_growth.txt','NRMSE_growth','-ascii', '-double', '-tabs');

  NRMSE_tNC0 = sqrt(sum((data.tNC0(:,2)- ENC0_NRMSE).^2)/size(data.tNC0(:,2),1))/mean(data.tNC0(:,2))*100;
  NRMSE_tNC250 = sqrt(sum((data.tNC250(:,2)- ENC250_NRMSE).^2)/size(data.tNC250(:,2),1))/mean(data.tNC250(:,2))*100;
  NRMSE_tNC500 = sqrt(sum((data.tNC500(:,2)- ENC500_NRMSE).^2)/size(data.tNC500(:,2),1))/mean(data.tNC500(:,2))*100;
  NRMSE_tNC501 = sqrt(sum((data.tNC501(:,2)- ENC501_NRMSE).^2)/size(data.tNC501(:,2),1))/mean(data.tNC501(:,2))*100;
  NRMSE_tNC1000 = sqrt(sum((data.tNC1000(:,2)- ENC1000_NRMSE).^2)/size(data.tNC1000(:,2),1))/mean(data.tNC1000(:,2))*100;
  NRMSE_tNC1001 = sqrt(sum((data.tNC1001(:,2)- ENC1001_NRMSE).^2)/size(data.tNC1001(:,2),1))/mean(data.tNC1001(:,2))*100;
  
   NRMSE_repro = sqrt(sum([(data.tNC0(:,2)- ENC0_NRMSE);...
      (data.tNC250(:,2)- ENC250_NRMSE);...
      (data.tNC500(:,2)- ENC500_NRMSE);...
      (data.tNC501(:,2)- ENC501_NRMSE); ...
      (data.tNC1000(:,2)- ENC1000_NRMSE); ...
      (data.tNC1001(:,2)- ENC1001_NRMSE)].^2)/...
      size([data.tNC0(:,2);...
      data.tNC250(:,2);...
      data.tNC500(:,2);...
      data.tNC501(:,2); ...
      data.tNC1000(:,2); ...
      data.tNC1001(:,2)],1))/...
      mean([ data.tNC0(:,2); data.tNC250(:,2); data.tNC500(:,2); data.tNC501(:,2); data.tNC1000(:,2); data.tNC1001(:,2)]);
  
  NRMSE_repro

   NRMSE_repro = [0,NRMSE_tNC0,NRMSE_tNC250, NRMSE_tNC500, NRMSE_tNC501, NRMSE_tNC1000, NRMSE_tNC1001];
    save('NRMSE_repro.txt','NRMSE_repro','-ascii', '-double', '-tabs');