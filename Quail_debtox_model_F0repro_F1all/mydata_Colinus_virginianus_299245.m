function [data, auxData, metaData, txtData] = mydata_Colinus_virginianus_299245 

%% set metaData
metaData.T_typical  = C2K(38.9); % K, body temp SwanWain1997
metaData.mod1_author = {'Nina Marn'};
metaData.mod1_date = [2026 06 11];

% Control: cages 1 till 18
% 250 ppm: cages 401 till 418
% 500 ppm: cages 501 till 518 (recovery: 501-509; treated: 510-518)
% 1000 ppm: cages 601 till 618 (recovery: 601-609; treated: 610-618)!!
% --> initially cage 609 was marked as 'treated'

% Dead organisms:
% Cage	Sex	Date	Week
% 014	Female	10/02/07	16.3
% 406	Female	23/12/06	9.3
% 401	Female	16/03/07	21.1
% 517	Female	26/01/07	14.1
% 608	Female	19/01/07	13.1
% 612	Female	01/03/07	19
% Mates were sacrificed 

% There are 6 treatments
trmtLabel      = [0; 250; 501; 500;  1001; 1000]; % treatment labels, ppm
cageNb         = [18; 18; 9; 9; 9; 9]; % cages number in each treatment
c_X = [0; 237; 530; 530; 1082; 1082]; % mg a.i./ kg feed measured
% c_X = c_X * 1e-6; % g a.i./ g food --> not done to avoid loosing precision in calculations
% Chemical formula 	C16H11ClF6N2O  ; Molar mass 	396.72 g·mol?1 --> 16 C-mols of FLU in 1 mol!, 
c_X = c_X./ (396.72); % MICROmol/ g feed
auxData.c_X = c_X; % umol/ g feed

% note that 501 and 1001 are the 500 and 1000 treatments respectively that have a recovery phase from day
% 252 onwards
auxData.trmtLabel = trmtLabel; 
nbWeeks        = 23; % number of weeks of the experiment
a0             =  119;  % day, age since hatch at start of observation
auxData.a0 = a0;
%% set data

% unpack numbers from txt files
cd toxData % change to subfolder that contains txt files with the original data
%  ingestion data
FID = fopen('299245_raw_food_data.txt');
datacell = textscan(FID, '%f%f%f%f%f%f%f%f', 'HeaderLines', 17, 'CollectOutput', 1);
fclose(FID);
A = datacell{1}; % 8-n matrix 
[row, col] = find(A(:,8) == 2 & A(:,5) == 500); A(row,5) = 501;
[row, col] = find(A(:,8) == 2 & A(:,5) == 1000); A(row,5) = 1001;
%  cumulated eggs
FID = fopen('299245_raw_repro_data.txt');
datacell = textscan(FID, '%f%f%f%f%f%f%f%f%f', 'HeaderLines', 18, 'CollectOutput', 1);
fclose(FID);
B = datacell{1}; % 9-n matrix with mean repro data 
[row, col] = find(B(:,9) == 2 & B(:,6) == 500 ); B(row,6) = 501;
[row, col] = find(B(:,9) == 2 & B(:,6) == 1000 ); B(row,6) = 1001;
%  wet weight males and females
FID = fopen('299245_raw_weight_data.txt');
datacell = textscan(FID, '%f%f%f%f%f%f%f%f%f%f', 'HeaderLines', 19, 'CollectOutput', 1);
C = datacell{1}; % n-10 matrix
fclose(FID);
[row, col] = find(C(:,10)== 2 & C(:,7)== 500); C(row,7) = 501;
[row, col] = find(C(:,10)== 2 & C(:,7)== 1000); C(row,7) = 1001;
%  wet weight at 14 d
FID = fopen('299245_raw_offspringWeight_data.txt');
datacell = textscan(FID, '%f%f%f%f%f%f%f%f%f%f%f', 'HeaderLines', 20, 'CollectOutput', 1);
D = datacell{1}; % 
fclose(FID);
[row, col] = find(D(:,11)== 2 & D(:,9)== 500);
D(row,9) = 501;
[row, col] = find(D(:,11)== 2 & D(:,9)== 1000);
D(row,9) = 1001;

cd ../ % back up one level

%%  ingestion data
for i = 1 : length(trmtLabel) % scan through each treatment:
    if trmtLabel(i) == 0
    initiateCageNb = 0; 
      elseif trmtLabel(i) == 250
    initiateCageNb = 400; % first cage number is 401
    % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 501 % recovery from day 252
    initiateCageNb = 500; % first cage number is 501, and there are 9 cages per treatment.
    % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 500
    initiateCageNb = 509; % first cage number is 510, and there are 9 cages per treatment.
   % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 1001
    initiateCageNb = 600; % first cage number is 601, and there are 9 cages per treatment
  % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 1000
    initiateCageNb = 609; % first cage number is 610, and there are 9 cages per treatment.
    end
eval(['C',num2str(trmtLabel(i)),'data = A(find(A(:,5) == ', num2str(trmtLabel(i)),'),:);']) % extract data by condition
tWwX       =  eval(['C',num2str(trmtLabel(i)),'data(:, [2, 4, 6])']); % cage nb (-), age since birth (d), ingestion (g Ww/ week/ cage)
trmtFldNm = num2str(trmtLabel(i)); % string, treatment name for data fieldname for each cage;
    for j = 1 : cageNb(i) % scan across the cages in order to obtain means
        initiateCageNb = initiateCageNb + 1; % looping through all cage numbers
        cageFldNm = num2str(initiateCageNb); % string - field name to indicate which cage.      
        eval(['cageData.tJXC',trmtFldNm,'.c',cageFldNm,' = tWwX(find(tWwX(:,1) == ', cageFldNm,'),2:end);']) % extract data by cageNb
    end
end
% manually remove the cages with dead birds in each treatment:
cageData.tJXC0    = rmfield(cageData.tJXC0, 'c14'); 
cageData.tJXC250  = rmfield(cageData.tJXC250, {'c401','c406'});
cageData.tJXC500  = rmfield(cageData.tJXC500, 'c517');
cageData.tJXC1000 = rmfield(cageData.tJXC1000, 'c612');
cageData.tJXC1001 = rmfield(cageData.tJXC1001, 'c608');

% create the data matrix for estimation using means: 
for i = 1:length(trmtLabel) % resume scan through each treatment:
    trmtFldNm = ['tJXC', num2str(trmtLabel(i))]; % string, treatment name for data fieldname for each cage;
    cageFieldNm   = fieldnames(cageData.(trmtFldNm)); % cell array with field names of each cage in the treatment
    allCages      = zeros(nbWeeks , length(cageFieldNm)); % empty matrix, to preallocate space for the ingestion trajectories of each cage
    allCagesRates = zeros(nbWeeks , length(cageFieldNm)); % empty matrix, to preallocate space for the ingestion trajectories of each cage
    for j = 1:length(cageFieldNm) % scan through all the cages where birds did not die
        allCages(:,j) =  cumsum(cageData.(trmtFldNm).(cageFieldNm{j})(:,2)); % g, wet weight cumulated food ingested in each cage
        allCagesRates(:,j) = cageData.(trmtFldNm).(cageFieldNm{j})(:,2)/7;  % g/d, daily ingestion of the cage % NM
%         allCagesRates(:,j) = allCagesRates(:,j)/7; %TRM 
    end
    
    allCagesRates_mean = [cageData.(trmtFldNm).(cageFieldNm{1})(:,1),mean(allCagesRates, 2)];% d, age ; g wet weight/d , mean daily ingestion of all cages  TRM
    nn = length(cageFieldNm); % number of cages TRM;
    allCagesRates_se = [cageData.(trmtFldNm).(cageFieldNm{1})(:,1),std(allCagesRates, 0, 2)./ sqrt(nn)];% d, age ; g wet weight/d , standard_error daily ingestion of all cages  TRM
    %writematrix(allCagesRates_mean, strcat('ingestion_',trmtFldNm, '_299245.txt') ,'Delimiter','tab')%TRM 
    %writematrix(allCagesRates_se, strcat('se_ingestion_',trmtFldNm, '_299245.txt') ,'Delimiter','tab')%TRM 

   % INGESTION RATES  % Below means and sd are computed as data for fitting the model: [NM]
   se.(trmtFldNm) = std(allCagesRates, 0, 2); % g wet weight, standard deviation
   data.(trmtFldNm) = nanmean(allCagesRates, 2); % g wet weight, mean cumulated ingestion of all cages  
   units.se.(trmtFldNm)  = 'g'; label.temp.(trmtFldNm) = 'standard deviation';
   data.(trmtFldNm) = [cageData.(trmtFldNm).(cageFieldNm{1})(:,1), data.(trmtFldNm)]; % d, age ; g wet weight, cumulated food ingestion per cage
   units.(trmtFldNm)     = {'d', 'g'};  label.(trmtFldNm) = {'time since birth', 'ingestion rate per cage'};  
   temp.(trmtFldNm)      = metaData.T_typical;  units.temp.(trmtFldNm) = 'K'; label.temp.(trmtFldNm) = 'temperature';
   bibkey.(trmtFldNm)    = 'Bayer299245'; comment.(trmtFldNm) = 'mean data from all cages';
   auxData.ingestion.(trmtFldNm).allCagesRates = allCagesRates;
    
    % CUMMULATIVE INGESTION: Below means and sd are computed as data for fitting the model:
     trmtFldNm2 = ['tcJXC', num2str(trmtLabel(i))]; % string, treatment name for data fieldname for each cage;
   se.(trmtFldNm2) = std(allCages, 0, 2); % g wet weight, standard deviation
   data.(trmtFldNm2) = nanmean(allCages, 2); % g wet weight, mean cumulated ingestion of all cages  
   units.se.(trmtFldNm2)  = 'g'; label.temp.(trmtFldNm2) = 'standard deviation';
   data.(trmtFldNm2) = [cageData.(trmtFldNm).(cageFieldNm{1})(:,1), data.(trmtFldNm2)]; % d, age ; g wet weight, cumulated food ingestion per cage
   units.(trmtFldNm2)     = {'d', 'g'};  label.(trmtFldNm2) = {'time since birth', 'cumulated wet weight of food ingested'};  
   temp.(trmtFldNm2)      = metaData.T_typical;  units.temp.(trmtFldNm2) = 'K'; label.temp.(trmtFldNm2) = 'temperature';
   bibkey.(trmtFldNm2)    = 'Bayer299245'; comment.(trmtFldNm) = 'mean data from all cages';
   %    auxData.ingestion.(trmtFldNm2).allCages = allCages;
   auxData.ingestion.(trmtFldNm2).allCagesRates = allCagesRates;
end
 
%%  Reproduction data
for i = 1 : length(trmtLabel) % scan through each treatment:
    if trmtLabel(i) == 0
    initiateCageNb = 0; 
    elseif trmtLabel(i) == 250
    initiateCageNb = 400; % first cage number is 401
    % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 501 % recovery from day 252
    initiateCageNb = 500; % first cage number is 501, and there are 9 cages per treatment.
    % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 500
    initiateCageNb = 509; % first cage number is 510, and there are 9 cages per treatment.
   % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 1001
    initiateCageNb = 600; % first cage number is 601, and there are 9 cages per treatment
  % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 1000
    initiateCageNb = 609; % first cage number is 610, and there are 9 cages per treatment.
    end
eval(['C',num2str(trmtLabel(i)),'data = B(find(B(:,6) == ', num2str(trmtLabel(i)),'),:);']) % extract data by condition
tN       =  eval(['C',num2str(trmtLabel(i)),'data(:, [2, 4, 7])']); % cage nb (-), age since birth (d), ingestion (g Ww/ week/ cage)
trmtFldNm = num2str(trmtLabel(i)); % string, treatment name for data fieldname for each cage;
    for j = 1 : cageNb(i) % scan across the cages in order to obtain means
        initiateCageNb = initiateCageNb + 1; % looping through all cage numbers
        cageFldNm = num2str(initiateCageNb); % string - field name to indicate which cage.      
        eval(['cageData.tNC',trmtFldNm,'.c',cageFldNm,' = tN(find(tN(:,1) == ', cageFldNm,'),2:end);']) % extract data by cageNb
    end
end
% manually remove the cages with dead birds in each treatment:
cageData.tNC0 = rmfield(cageData.tNC0, 'c14'); 
cageData.tNC250 = rmfield(cageData.tNC250, {'c401','c406'});
cageData.tNC500 = rmfield(cageData.tNC500, 'c517');
cageData.tNC1001 = rmfield(cageData.tNC1001, 'c608');
cageData.tNC1000 = rmfield(cageData.tNC1000, 'c612');

% create the data matrix for estimation using means: 
for i = 1:length(trmtLabel) % resume scan through each treatment:
    trmtFldNm = ['tNC', num2str(trmtLabel(i))]; % string, treatmentname for data fieldname for each cage;
    cageFieldNm   = fieldnames(cageData.(trmtFldNm)); % cell array with field names of each cage in the treatment
    allCages   = zeros(10 , length(cageFieldNm)); % empty matrix, to preallocate space for the trajectories of each cage
    for j = 1:length(cageFieldNm) % scan through all the cages where birds did not die
        allCages(:,j) =  cumsum(cageData.(trmtFldNm).(cageFieldNm{j})(:,2)); % #, cumulated eggs produced in each cage
    end
    % Below means and sd are computed as data for fitting the model:
   %se.(trmtFldNm) = [0; std(allCages, 0, 2)]; %  standard deviation
   se.(trmtFldNm) =  std(allCages, 0, 2); %  standard deviation TRM
   nn = length(cageFieldNm); % number of cages;
   se.(trmtFldNm) = se.(trmtFldNm)./ sqrt(nn); %
   data.(trmtFldNm) = mean(allCages, 2); % g wet weight, mean cumulated reproduction of all cages  
   units.se.(trmtFldNm)  = 'g'; label.temp.(trmtFldNm) = 'standard deviation';
   data.(trmtFldNm) = [cageData.(trmtFldNm).(cageFieldNm{1})(:,1), data.(trmtFldNm)]; % d, age ; g wet weight, cumulated reproduction per cage
%    data.(trmtFldNm) = [data.(trmtFldNm)(1,1)-7, 0 ;data.(trmtFldNm)];
   units.(trmtFldNm)     = {'d', '#'};  label.(trmtFldNm) = {'time since birth', 'cumulated reproduction'};  
   temp.(trmtFldNm)      = metaData.T_typical;  units.temp.(trmtFldNm) = 'K'; label.temp.(trmtFldNm) = 'temperature';
   bibkey.(trmtFldNm)    = 'Bayer299245'; comment.(trmtFldNm) = 'mean data from all cages';
   
   se_allcages = [cageData.(trmtFldNm).(cageFieldNm{1})(:,1), se.(trmtFldNm)]; % d, age ; g wet weight, cumulated reproduction per cage; 
   %writematrix(  data.(trmtFldNm), strcat('cumRepro_',trmtFldNm, '_299245.txt') ,'Delimiter','tab')%TRM 
   %writematrix( se_allcages, strcat('se_cumRepro_',trmtFldNm, '_299245.txt') ,'Delimiter','tab')%TRM 

end


%%  Female weight data
for i = 1 : length(trmtLabel) % scan through each treatment:
    if trmtLabel(i) == 0
    initiateCageNb = 0; 
   elseif trmtLabel(i) == 250
    initiateCageNb = 400; % first cage number is 401
    % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 501 % recovery from day 252
    initiateCageNb = 500; % first cage number is 501, and there are 9 cages per treatment.
    % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 500
    initiateCageNb = 509; % first cage number is 510, and there are 9 cages per treatment.
   % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 1001
    initiateCageNb = 600; % first cage number is 601, and there are 9 cages per treatment
  % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 1000
    initiateCageNb = 609; % first cage number is 610, and there are 9 cages per treatment.
    end
    femC = C(C(:,6) == 2,:); % extract female values
eval(['C',num2str(trmtLabel(i)),'data = femC(find(femC(:,7) == ', num2str(trmtLabel(i)),'),:);']) % extract data by condition
tWw      =  eval(['C',num2str(trmtLabel(i)),'data(:, [2, 5, 8])']); % cage nb (-), age since birth (d), ingestion (g Ww/ week/ cage)
trmtFldNm = num2str(trmtLabel(i)); % string, treatment name for data fieldname for each cage;
    for j = 1 : cageNb(i) % scan across the cages in order to obtain means
        initiateCageNb = initiateCageNb + 1; % looping through all cage numbers
        cageFldNm = num2str(initiateCageNb); % string - field name to indicate which cage.      
        eval(['cageData.tWwC',trmtFldNm,'.c',cageFldNm,' = tWw(find(tWw(:,1) == ', cageFldNm,'),2:end);']) % extract data by cageNb
    end
end
% manually remove the cages with dead birds in each treatment:
cageData.tWwC0 = rmfield(cageData.tWwC0, 'c14'); 
cageData.tWwC250 = rmfield(cageData.tWwC250, {'c401','c406'});
cageData.tWwC500 = rmfield(cageData.tWwC500, 'c517');
cageData.tWwC1001 = rmfield(cageData.tWwC1001, 'c608');
cageData.tWwC1000 = rmfield(cageData.tWwC1000, 'c612');

% create the data matrix for estimation using means: 
for i = 1:length(trmtLabel) % resume scan through each treatment:
    trmtFldNm = ['tWwC', num2str(trmtLabel(i))]; % string, treatmentname for data fieldname for each cage;
    trmtFldNm2 = ['tcWwC', num2str(trmtLabel(i))]; % string, treatmentname for data fieldname for each cage;
    cageFieldNm   = fieldnames(cageData.(trmtFldNm)); % cell array with field names of each cage in the treatment
    allCages   = zeros(6 , length(cageFieldNm)); % empty matrix, to preallocate space for the  trajectories of each cage
    for j = 1:length(cageFieldNm) % scan through all the cages where birds did not die
        allCages(:,j) =  cageData.(trmtFldNm).(cageFieldNm{j})(:,2); % g, wet weight
    end
    
    % Below means and sd are computed as data for fitting the model:
   se.(trmtFldNm) = std(allCages, 0, 2); % g wet weight, standard deviation
   data.(trmtFldNm) = mean(allCages, 2); % g wet weight  
   units.se.(trmtFldNm)  = 'g'; label.se.(trmtFldNm) = 'standard deviation';
   data.(trmtFldNm) = [cageData.(trmtFldNm).(cageFieldNm{1})(:,1), data.(trmtFldNm)]; % d, age ; g wet weight
   %%%--> NEW: 2023/11 (NM)% see below: corrected age -- all except last point!!--weight measured at START and then after 7 days, last point at exp termination (?)
    data.(trmtFldNm)(1:end-1,1) = data.(trmtFldNm)(1:end-1,1)-7; % d, age ; g wet weight
	
 data.diff_F(i) =  data.(trmtFldNm)(end,2) - data.(trmtFldNm)(1,2);
       
   units.(trmtFldNm)     = {'d', 'g'};  label.(trmtFldNm) = {'time since birth', 'wet weight (female)'};  
   temp.(trmtFldNm)      = metaData.T_typical;  units.temp.(trmtFldNm) = 'K'; label.temp.(trmtFldNm) = 'temperature';
   bibkey.(trmtFldNm)    = 'Bayer299245'; comment.(trmtFldNm) = 'mean data from all cages';

   nn = length(cageFieldNm); % number of cages;
   se_allcages = [cageData.(trmtFldNm).(cageFieldNm{1})(:,1), se.(trmtFldNm)./ sqrt(nn)]; % d, age ;  wet weight per cage; 
     % add info on cumulative weight GAIN (NM)
   data.(trmtFldNm2) = data.(trmtFldNm)(:,2) - data.(trmtFldNm)(1,2); % g wet weight
   units.se.(trmtFldNm2)  = 'g'; label.se.(trmtFldNm2) = 'standard deviation';
   data.(trmtFldNm2) = [data.(trmtFldNm)(:,1), data.(trmtFldNm2)]; % d, age ; g wet weight
   units.(trmtFldNm2)     = {'d', 'g'};  label.(trmtFldNm2) = {'time since birth', 'cumulative wet weight gain (female)'};  
   temp.(trmtFldNm2)      = metaData.T_typical;  units.temp.(trmtFldNm2) = 'K'; label.temp.(trmtFldNm2) = 'temperature';
   bibkey.(trmtFldNm2)    = 'Bayer299245'; comment.(trmtFldNm2) = 'mean data from all cages';

end 
 
%%  Male weight data
for i = 1 : length(trmtLabel) % scan through each treatment:
    if trmtLabel(i) == 0
    initiateCageNb = 0; 
    elseif trmtLabel(i) == 250
    initiateCageNb = 400; % first cage number is 401
    % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 501 % recovery from day 252
    initiateCageNb = 500; % first cage number is 501, and there are 9 cages per treatment.
    % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 500
    initiateCageNb = 509; % first cage number is 510, and there are 9 cages per treatment.
   % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 1001
    initiateCageNb = 600; % first cage number is 601, and there are 9 cages per treatment
  % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 1000
    initiateCageNb = 609; % first cage number is 610, and there are 9 cages per treatment.
    end
maleC = C(C(:,6) == 1,:); % extract male values
eval(['C',num2str(trmtLabel(i)),'data = maleC(find(maleC(:,7) == ', num2str(trmtLabel(i)),'),:);']) % extract data by condition
tWw      =  eval(['C',num2str(trmtLabel(i)),'data(:, [2, 5, 8])']); % cage nb (-), age since birth (d), ingestion (g Ww/ week/ cage)
trmtFldNm = num2str(trmtLabel(i)); % string, treatment name for data fieldname for each cage;
    for j = 1 : cageNb(i) % scan across the cages in order to obtain means
        initiateCageNb = initiateCageNb + 1; % looping through all cage numbers
        cageFldNm = num2str(initiateCageNb); % string - field name to indicate which cage.      
        eval(['cageData.tWwmC',trmtFldNm,'.c',cageFldNm,' = tWw(find(tWw(:,1) == ', cageFldNm,'),2:end);']) % extract data by cageNb
    end
end
% manually remove the cages with dead birds in each treatment:
cageData.tWwmC0 = rmfield(cageData.tWwmC0, 'c14'); 
cageData.tWwmC250 = rmfield(cageData.tWwmC250, {'c401','c406'});
cageData.tWwmC500 = rmfield(cageData.tWwmC500, 'c517');
cageData.tWwmC1001 = rmfield(cageData.tWwmC1001, 'c608');
cageData.tWwmC1000 = rmfield(cageData.tWwmC1000, 'c612');

% create the data matrix for estimation using means: 
for i = 1:length(trmtLabel) % resume scan through each treatment:
    trmtFldNm = ['tWwmC', num2str(trmtLabel(i))]; % string, treatmentname for data fieldname for each cage;
    trmtFldNm2 = ['tcWwmC', num2str(trmtLabel(i))]; % string, treatmentname for data fieldname for each cage;
    cageFieldNm   = fieldnames(cageData.(trmtFldNm)); % cell array with field names of each cage in the treatment
    allCages   = zeros(6 , length(cageFieldNm)); % empty matrix, to preallocate space for the trajectories of each cage
    for j = 1:length(cageFieldNm) % scan through all the cages where birds did not die
        allCages(:,j) =  cageData.(trmtFldNm).(cageFieldNm{j})(:,2); % g, wet weight
    end
    % Below means and sd are computed as data for fitting the model:
   se.(trmtFldNm) = std(allCages, 0, 2); % g wet weight, standard deviation
   data.(trmtFldNm) = mean(allCages, 2); % g wet weight, mean male wet weight of all cages  
   units.se.(trmtFldNm)  = 'g'; label.se.(trmtFldNm) = 'standard deviation';
   data.(trmtFldNm) = [cageData.(trmtFldNm).(cageFieldNm{1})(:,1), data.(trmtFldNm)]; % d, age ; g wet weight
   %%%--> NEW: 2023/11 % see below: corrected age -- all except last point!!--weight measured at START and then after 7 days, last point at exp termination (?)
   data.(trmtFldNm)(1:end-1,1) = data.(trmtFldNm)(1:end-1,1)-7; % d, age ; g wet weight
data.diff_M(i) =  data.(trmtFldNm)(end,2) - data.(trmtFldNm)(1,2);
   units.(trmtFldNm)     = {'d', 'g'};  label.(trmtFldNm) = {'time since birth', 'wet weight (male)'};  
   temp.(trmtFldNm)      = metaData.T_typical;  units.temp.(trmtFldNm) = 'K'; label.temp.(trmtFldNm) = 'temperature';
   bibkey.(trmtFldNm)    = 'Bayer299245'; comment.(trmtFldNm) = 'mean data from all cages';
   % add info on cumulative weight GAIN
   data.(trmtFldNm2) = data.(trmtFldNm)(:,2) - data.(trmtFldNm)(1,2); % g wet weight
   units.se.(trmtFldNm2)  = 'g'; label.se.(trmtFldNm2) = 'standard deviation';
   data.(trmtFldNm2) = [data.(trmtFldNm)(:,1), data.(trmtFldNm2)]; % d, age ; g wet weight
   units.(trmtFldNm2)     = {'d', 'g'};  label.(trmtFldNm2) = {'time since birth', 'cumulative wet weight gain (male)'};  
   temp.(trmtFldNm2)      = metaData.T_typical;  units.temp.(trmtFldNm2) = 'K'; label.temp.(trmtFldNm2) = 'temperature';
   bibkey.(trmtFldNm2)    = 'Bayer299245'; comment.(trmtFldNm2) = 'mean data from all cages';
end


%%  wet weight at hatch and at 14 d

tWw14_all=[];
tWwh_all=[];

for i = 1 : length(trmtLabel) % scan through each treatment:
    if trmtLabel(i) == 0
    initiateCageNb = 0; 
    elseif trmtLabel(i) == 250
    initiateCageNb = 400; % first cage number is 401
    % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 501 % recovery from day 252
    initiateCageNb = 500; % first cage number is 501, and there are 9 cages per treatment.
    % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 500
    initiateCageNb = 509; % first cage number is 510, and there are 9 cages per treatment.
   % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 1001
    initiateCageNb = 600; % first cage number is 601, and there are 9 cages per treatment
  % ---------------------------------------------------------------------
    elseif trmtLabel(i) == 1000
    initiateCageNb = 609; % first cage number is 610, and there are 9 cages per treatment.
end
eval(['C',num2str(trmtLabel(i)),'data = D(find(D(:,9) == ', num2str(trmtLabel(i)),'),:);']) % extract data by condition
tWw14     = eval(['C',num2str(trmtLabel(i)),'data(:, [2, 8, 5])']); % cage nb (-), weeks, wet weight at 14d
tWwh      = eval(['C',num2str(trmtLabel(i)),'data(:, [2, 8, 4])']); % cage nb (-), weeks, wet weight at hatch

tWw14_all = [tWw14_all;[[ones(1,size(tWw14,1))*trmtLabel(i)]' tWw14]];%TRM
tWwh_all  =[tWwh_all;[[ones(1,size(tWwh,1))*trmtLabel(i)]' tWwh]];%TRM

trmtFldNm = num2str(trmtLabel(i)); % string, treatment name for data fieldname for each cage;
    for j = 1 : cageNb(i) % scan across the cages in order to obtain means
        initiateCageNb = initiateCageNb + 1; % looping through all cage numbers
        cageFldNm = num2str(initiateCageNb); % string - field name to indicate which cage.
        if ~isempty(find(D(:,2) == initiateCageNb)) 
        eval(['cageData.tWw14C',trmtFldNm,'.c',cageFldNm,' = tWw14(find(tWw14(:,1) == ', cageFldNm,'),2:end);']) % extract data by cageNb
        eval(['cageData.tWwhC',trmtFldNm,'.c',cageFldNm,' = tWwh(find(tWwh(:,1) == ', cageFldNm,'),2:end);']) % extract data by cageNb
        end
    end
end
tWw14_all(:,3)= tWw14_all(:,3)*7+119;%TRM
tWwh_all(:,3)= tWwh_all(:,3)*7+119;%TRM
%writematrix(tWw14_all, strcat('data_tWw14_all_299.txt') ,'Delimiter','tab')%TRM 
%writematrix(tWwh_all, strcat('data_tWwh_all_299.txt') ,'Delimiter','tab')%TRM 


% manually remove the cages with dead birds in each treatment (some of the
% dead bird cages were already removed in the previous
% ---------------------------------------------------
cageData.tWw14C0   = rmfield(cageData.tWw14C0, 'c14'); 
cageData.tWw14C500  = rmfield(cageData.tWw14C500, {'c511', 'c512'});
cageData.tWw14C501  = rmfield(cageData.tWw14C501, 'c506');
% ---------------------------------------------------
cageData.tWwhC0    = rmfield(cageData.tWwhC0, 'c14'); 
% ---------------------------------------------------
% create the data matrix for estimation using means: 
for i = 1:length(trmtLabel) % resume scan through each treatment: 
    weeks = (14:23)';
    trmtFldNmHatch = ['tWwhC', num2str(trmtLabel(i))]; % string, treatmentname for data fieldname for each cage; 
    cageFieldNmHatch   = fieldnames(cageData.(trmtFldNmHatch)); % cell array with field names of each cage in the treatment
    WwhallCages   = zeros(length(weeks), length(cageFieldNmHatch)); % empty matrix, to preallocate space for the trajectories of each cage (= 1 column)
     for j = 1:length(cageFieldNmHatch) % scan through all the cages where birds did not die
        valWwh = cageData.(trmtFldNmHatch).(cageFieldNmHatch{j});
        for k = 1:length(weeks) % going through all the weeks of the egg laying 
            meanWwh = find(valWwh(:,1) == weeks(k));  % find row indices
            if isempty(meanWwh)
                 WwhallCages(k,j) = NaN;
            else
            WwhallCages(k,j) =  nanmean(valWwh(meanWwh,2)); % g, wet weight at hatch
            end
        end   
     end

    trmtFldNm = ['tWw14C', num2str(trmtLabel(i))]; % string, treatmentname for data fieldname for each cage;
    cageFieldNm   = fieldnames(cageData.(trmtFldNm)); % cell array with field names of each cage in the treatment - notice some were removed above
    Ww14allCages   = zeros(length(weeks), length(cageFieldNm)); % empty matrix, to preallocate space for the trajectories of each cage
   for j = 1:length(cageFieldNm) % scan through all the cages where birds did not die
        valWw14 = cageData.(trmtFldNm).(cageFieldNm{j}); % time (weeks), wet weight (at 14d)
        for k = 1:length(weeks) % going through all the weeks of the egg laying 
            meanWw14 = find(valWw14(:,1) == weeks(k)); % find row indices
            if isempty(meanWw14) 
                Ww14allCages(k,j) = NaN;
            else
            Ww14allCages(k,j) =  nanmean(valWw14(meanWw14,2)); % g, wet weight at 14d
            end  
        end
   end   
   % Below means and standard deviation are computed as data for fitting the model
   % ------------------------ hatch --------------------------------------
   se.(trmtFldNmHatch) = std(WwhallCages, 0, 2,'omitnan'); % g wet weight, standard deviation
   data.(trmtFldNmHatch) = [weeks, mean(WwhallCages, 2,'omitnan')]; % g wet weight, mean cumulated ingestion of all cages  
   row = find(isnan(mean(WwhallCages, 2,'omitnan'))); % find rows (weeks of experiment) where no offpring hatched at all
   data.(trmtFldNmHatch)(row,:) = []; se.(trmtFldNmHatch)(row,:) = []; % remove the weeks of not surviving offspring from the data 
   data.(trmtFldNmHatch)(:,1) = (data.(trmtFldNmHatch)(:,1) - 1) * 7 + a0; % convert weeks to days since hatch of the mother
   units.se.(trmtFldNmHatch)  = 'g'; label.temp.(trmtFldNmHatch) = 'standard deviation';
   units.(trmtFldNmHatch)     = {'d', 'g'};  label.(trmtFldNmHatch) = {'time since birth of mother', 'wet weight at hatch'};  
   temp.(trmtFldNmHatch)      = metaData.T_typical;  units.temp.(trmtFldNmHatch) = 'K'; label.temp.(trmtFldNmHatch) = 'temperature';
   bibkey.(trmtFldNmHatch)    = 'Bayer299245'; comment.(trmtFldNmHatch) = 'mean data from all cages';
   mean_std.(trmtFldNmHatch) = [ mean(WwhallCages(:),'omitnan'), std(WwhallCages(:),'omitnan')];
   Wwh14_all.(trmtFldNmHatch) = WwhallCages;
   % ------------------------ 14 days ------------------------------------
    se.(trmtFldNm)   = std(Ww14allCages, 0, 2,'omitnan'); % g wet weight, standard deviation
   data.(trmtFldNm) = [weeks, mean(Ww14allCages, 2, 'omitnan')]; % g wet weight, mean cumulated ingestion of all cages  
   row = find(isnan(mean(Ww14allCages, 2,'omitnan'))); % find rows (weeks of experiment) where no offpring reached 14d at all
    data.(trmtFldNm)(row,:) = []; se.(trmtFldNm)(row,:) = []; % remove the weeks of not surviving offspring from the data 
   data.(trmtFldNm)(:,1) = (data.(trmtFldNm)(:,1) - 1) * 7 + a0; % convert week to age of the mother
    units.se.(trmtFldNm)  = 'g'; label.temp.(trmtFldNm) = 'standard deviation'; % convert week to age of the mother
   units.(trmtFldNm)     = {'d', 'g'};  label.(trmtFldNm) = {'time since birth of mother', 'wet weight at 14d'};  
   temp.(trmtFldNm)      = metaData.T_typical;  units.temp.(trmtFldNm) = 'K'; label.temp.(trmtFldNm) = 'temperature';
   bibkey.(trmtFldNm)    = 'Bayer299245'; comment.(trmtFldNm) = 'mean data from all cages'; 
   mean_std.(trmtFldNm) = [ mean(Ww14allCages(:),'omitnan'), std(Ww14allCages(:),'omitnan')];
   Wwh14_all.(trmtFldNm) = Ww14allCages; 
end
 data.tWw14C1000 = data.tWw14C1001(1,:); % need to duplicate this datapoint (before recovery starts) for fitting because no survivors in this group! (problems with predict file)
 mean_std.tWw14C1000 = [ data.tWw14C1000(1,2), 0];



%% pack auxData and txtData for output
auxData.se = se; auxData.mean_std = mean_std; % standard error for each data set
auxData.Wwh14_all = Wwh14_all;  % individual data for calculations like Fig 4 in Martin et al (NM 2024/02/23)
auxData.cageData = cageData; % data for each individual cage
txtData.units = units;
txtData.label = label;
txtData.bibkey = bibkey;
txtData.comment = comment;


%% References
bibkey = 'Bayer299245'; type = 'Misc'; bib = ...
'howpublished = {Data from Bayer Crop Science report M-299245-02-1 - contact bayer for accesing the report via their website}';
metaData.biblist.(bibkey) = ['''@', type, '{', bibkey, ', ' bib, '}'';'];
 
save data_299245.mat data auxData txtData
