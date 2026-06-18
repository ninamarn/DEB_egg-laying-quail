function  plot_FigDiff(Wwh14, plotting, prdData)

% plot a figure with relative difference from control
% "standard deviation of weight data for each treatment divided by the control mean" as in Martin et al , 2024 (STotEn paper)

% trmtLabel      = [1; 10; 50; 80; 180]; % treatment labels, ppm study 298
% trmtLabel      = [0; 250; 501; 500;  1001; 1000]; % treatment labels, ppm study 299

MSize = 6; LWidth = 1; LSty = ':';
lightGray = [0.8 0.8 0.8]; % 
gray = [0.6 0.6 0.6]; % 
black = [0 0 0]; % black
red = [1 0 0.2]; %red  
blue = [0 0.2 0.8]; % blue 

TCol = black ; pTCol = red; % treatment color
RCol = gray ; pRCol = blue; % recovery color

x = [10; 50; 80; 180; 250; 500; 1000];
x_r = [ 501;  1001]; % recovery

%% study 298 hatchlings
WwhC10_diff = 1 - Wwh14.tWwhC10/mean(Wwh14.tWwhC1(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
WwhC10_diffMean = mean(WwhC10_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
WwhC10_diffStd = std(WwhC10_diff(:), 'omitnan') * 100; % relative decrease from control, STD

WwhC50_diff = 1 - Wwh14.tWwhC50/mean(Wwh14.tWwhC1(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
WwhC50_diffMean = mean(WwhC50_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
WwhC50_diffStd = std(WwhC50_diff(:), 'omitnan') * 100; % relative decrease from control, STD

WwhC80_diff = 1 - Wwh14.tWwhC80/mean(Wwh14.tWwhC1(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
WwhC80_diffMean = mean(WwhC80_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
WwhC80_diffStd = std(WwhC80_diff(:), 'omitnan') * 100; % relative decrease from control, STD

WwhC180_diff = 1 - Wwh14.tWwhC180/mean(Wwh14.tWwhC1(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
WwhC180_diffMean = mean(WwhC180_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
WwhC180_diffStd = std(WwhC180_diff(:), 'omitnan') * 100; % relative decrease from control, STD

%% study 299 hatchlings
WwhC250_diff = 1 - Wwh14.tWwhC250/mean(Wwh14.tWwhC0(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
WwhC250_diffMean = mean(WwhC250_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
WwhC250_diffStd = std(WwhC250_diff(:), 'omitnan') * 100; % relative decrease from control, STD

WwhC500_diff = 1 - Wwh14.tWwhC500/mean(Wwh14.tWwhC0(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
WwhC500_diffMean = mean(WwhC500_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
WwhC500_diffStd = std(WwhC500_diff(:), 'omitnan') * 100; % relative decrease from control, STD

WwhC501_diff = 1 - Wwh14.tWwhC501/mean(Wwh14.tWwhC0(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
WwhC501_diffMean = mean(WwhC501_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
WwhC501_diffStd = std(WwhC501_diff(:), 'omitnan') * 100; % relative decrease from control, STD

WwhC1000_diff = 1 - Wwh14.tWwhC1000/mean(Wwh14.tWwhC0(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
WwhC1000_diffMean = mean(WwhC1000_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
WwhC1000_diffStd = std(WwhC1000_diff(:), 'omitnan') * 100; % relative decrease from control, STD

WwhC1001_diff = 1 - Wwh14.tWwhC1001/mean(Wwh14.tWwhC0(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
WwhC1001_diffMean = mean(WwhC1001_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
WwhC1001_diffStd = std(WwhC1001_diff(:), 'omitnan') * 100; % relative decrease from control, STD

% packing: 
y_Wwh = [WwhC10_diffMean; WwhC50_diffMean; WwhC80_diffMean; WwhC180_diffMean; WwhC250_diffMean; WwhC500_diffMean; WwhC1000_diffMean];
y_Wwh_r = [ WwhC501_diffMean; WwhC1001_diffMean;];
y_WwhStd = [WwhC10_diffStd; WwhC50_diffStd; WwhC80_diffStd; WwhC180_diffStd; WwhC250_diffStd; WwhC500_diffStd; WwhC1000_diffStd];
y_WwhStd_r = [WwhC501_diffStd; WwhC1001_diffStd;];
% -----------------
%% study 298 14.day
Ww14C10_diff = 1 - Wwh14.tWw14C10/mean(Wwh14.tWw14C1(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
Ww14C10_diffMean = mean(Ww14C10_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
Ww14C10_diffStd = std(Ww14C10_diff(:), 'omitnan') * 100; % relative decrease from control, STD

Ww14C50_diff = 1 - Wwh14.tWw14C50/mean(Wwh14.tWw14C1(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
Ww14C50_diffMean = mean(Ww14C50_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
Ww14C50_diffStd = std(Ww14C50_diff(:), 'omitnan') * 100; % relative decrease from control, STD

Ww14C80_diff = 1 - Wwh14.tWw14C80/mean(Wwh14.tWw14C1(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
Ww14C80_diffMean = mean(Ww14C80_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
Ww14C80_diffStd = std(Ww14C80_diff(:), 'omitnan') * 100; % relative decrease from control, STD

Ww14C180_diff = 1 - Wwh14.tWw14C180/mean(Wwh14.tWw14C1(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
Ww14C180_diffMean = mean(Ww14C180_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
Ww14C180_diffStd = std(Ww14C180_diff(:), 'omitnan') * 100; % relative decrease from control, STD

%% study 299 14.day
Ww14C250_diff = 1 - Wwh14.tWw14C250/mean(Wwh14.tWw14C0(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
Ww14C250_diffMean = mean(Ww14C250_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
Ww14C250_diffStd = std(Ww14C250_diff(:), 'omitnan') * 100; % relative decrease from control, STD

Ww14C500_diff = 1 - Wwh14.tWw14C500/mean(Wwh14.tWw14C0(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
Ww14C500_diffMean = mean(Ww14C500_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
Ww14C500_diffStd = std(Ww14C500_diff(:), 'omitnan') * 100; % relative decrease from control, STD

Ww14C501_diff = 1 - Wwh14.tWw14C501/mean(Wwh14.tWw14C0(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
Ww14C501_diffMean = mean(Ww14C501_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
Ww14C501_diffStd = std(Ww14C501_diff(:), 'omitnan') * 100; % relative decrease from control, STD

Ww14C1000_diff = 1 - Wwh14.tWw14C1000/mean(Wwh14.tWw14C0(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
Ww14C1000_diffMean = mean(Ww14C1000_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
Ww14C1000_diffStd = std(Ww14C1000_diff(:), 'omitnan') * 100; % relative decrease from control, STD

Ww14C1001_diff = 1 - Wwh14.tWw14C1001/mean(Wwh14.tWw14C0(:), 'omitnan'); % calculate relative change in each cage, relative to control mean
Ww14C1001_diffMean = mean(Ww14C1001_diff(:), 'omitnan') * 100; % relative decrease from control, MEAN
Ww14C1001_diffStd = std(Ww14C1001_diff(:), 'omitnan') * 100; % relative decrease from control, STD

% packing: 
y_Ww14 = [Ww14C10_diffMean; Ww14C50_diffMean; Ww14C80_diffMean; Ww14C180_diffMean; Ww14C250_diffMean; Ww14C500_diffMean; Ww14C1000_diffMean];
y_Ww14_r = [ Ww14C501_diffMean; Ww14C1001_diffMean;];
y_Ww14Std = [Ww14C10_diffStd; Ww14C50_diffStd; Ww14C80_diffStd; Ww14C180_diffStd; Ww14C250_diffStd; Ww14C500_diffStd; Ww14C1000_diffStd];
y_Ww14Std_r = [Ww14C501_diffStd; Ww14C1001_diffStd;];

%% predictions: study 298 hatchlings
pWwhC10_diff = (1 - prdData.WwbC10/prdData.WwbC1) * 100 ; % calculate relative change , relative to control mean
pWwhC50_diff = (1 - prdData.WwbC50/prdData.WwbC1) * 100 ; % calculate relative change , relative to control mean
pWwhC80_diff = (1 - prdData.WwbC80/prdData.WwbC1) * 100 ; % calculate relative change , relative to control mean
pWwhC180_diff = (1 - prdData.WwbC180/prdData.WwbC1) * 100 ; % calculate relative change , relative to control mean

%% predictions: study 299 hatchlings
pWwhC250_diff = (1 - prdData.WwbC250/prdData.WwbC0) * 100 ; % calculate relative change , relative to control mean
pWwhC500_diff = (1 - prdData.WwbC500/prdData.WwbC0) * 100 ; % calculate relative change , relative to control mean
pWwhC501_diff = (1 - prdData.WwbC501/prdData.WwbC0) * 100 ; % calculate relative change , relative to control mean
pWwhC1000_diff = (1 - prdData.WwbC1000/prdData.WwbC0) * 100 ; % calculate relative change , relative to control mean
pWwhC1001_diff = (1 - prdData.WwbC1001/prdData.WwbC0) * 100 ; % calculate relative change , relative to control mean

% packing: 
py_Wwh = [pWwhC10_diff; pWwhC50_diff; pWwhC80_diff; pWwhC180_diff; pWwhC250_diff; pWwhC500_diff; pWwhC1000_diff];
py_Wwh_r = [ pWwhC501_diff; pWwhC1001_diff;];

% -----------------
%% predictions:study 298 14.day
pWw14C10_diff = (1 - prdData.Ww14C10/prdData.Ww14C1) * 100 ; % calculate relative change , relative to control mean
pWw14C50_diff = (1 - prdData.Ww14C50/prdData.Ww14C1) * 100 ; % calculate relative change , relative to control mean
pWw14C80_diff = (1 - prdData.Ww14C80/prdData.Ww14C1) * 100 ; % calculate relative change , relative to control mean
pWw14C180_diff = (1 - prdData.Ww14C180/prdData.Ww14C1) * 100 ; % calculate relative change , relative to control mean

%% predictions: study 14.day
pWw14C250_diff = (1 - prdData.Ww14C250/prdData.Ww14C0) * 100 ; % calculate relative change , relative to control mean
pWw14C500_diff = (1 - prdData.Ww14C500/prdData.Ww14C0) * 100 ; % calculate relative change , relative to control mean
pWw14C501_diff = (1 - prdData.Ww14C501/prdData.Ww14C0) * 100 ; % calculate relative change , relative to control mean
pWw14C1000_diff = (1 - prdData.Ww14C1000/prdData.Ww14C0) * 100 ; % calculate relative change , relative to control mean
pWw14C1001_diff = (1 - prdData.Ww14C1001/prdData.Ww14C0) * 100 ; % calculate relative change , relative to control mean
% packing: 
py_Ww14 = [pWw14C10_diff; pWw14C50_diff; pWw14C80_diff; pWw14C180_diff; pWw14C250_diff; pWw14C500_diff; pWw14C1000_diff];
py_Ww14_r = [ pWw14C501_diff; pWw14C1001_diff;];

%%
if plotting %% plotting
    figure (200)
    subplot(1,2,1)
    % for ii = 1: length(dWwb) 
    hold on
errorbar(x, y_Wwh, y_WwhStd, 's','MarkerFaceColor', TCol, 'Color', TCol, 'MarkerSize', MSize+3, 'LineWidth', LWidth)
errorbar(x_r, y_Wwh_r, y_WwhStd_r, 's','MarkerFaceColor', RCol, 'Color', RCol, 'MarkerSize', MSize+3, 'LineWidth', LWidth)
plot(x,py_Wwh, 'ko', 'MarkerFaceColor', pTCol, 'MarkerSize', MSize, 'LineWidth', LWidth, 'LineStyle', LSty)
plot(x_r,py_Wwh_r, 'ko', 'MarkerFaceColor', 'w', 'MarkerSize', MSize, 'LineWidth', LWidth, 'LineStyle', LSty)
% end
xticks([10 50 80 180 250 500 1000])
% set(gcaF0, 'GridAlpha', 0.1)
% grid off
xtickangle(45)
title('Hatchlings')
xlabel('FLU (ppm)')
ylabel('% reduction relative to control')

subplot(1,2,2)
hold on
errorbar(x, y_Ww14, y_Ww14Std, 's','MarkerFaceColor', TCol, 'Color', TCol, 'MarkerSize', MSize+3, 'LineWidth', LWidth)
errorbar(x_r, y_Ww14_r, y_Ww14Std_r, 's','MarkerFaceColor', RCol, 'Color', RCol, 'MarkerSize', MSize+3, 'LineWidth', LWidth)
plot(x,py_Ww14, 'ko', 'MarkerFaceColor', pTCol, 'MarkerSize', MSize, 'LineWidth', LWidth, 'LineStyle', LSty)
plot(x_r,py_Ww14_r, 'ko', 'MarkerFaceColor', 'w', 'MarkerSize', MSize, 'LineWidth', LWidth, 'LineStyle', LSty)
title('14-day chicks')
xlabel('FLU (ppm)')
ylabel('% reduction relative to control')

xticks([10 50 80 180 250 500 1000])
% set(gcaF0, 'GridAlpha', 0.1)
% grid off
xtickangle(45)

end


end