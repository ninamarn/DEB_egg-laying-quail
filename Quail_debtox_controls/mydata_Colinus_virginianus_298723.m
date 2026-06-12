function [data, auxData, metaData, txtData] = mydata_Colinus_virginianus_298723 

%% set metaData
metaData.T_typical  = C2K(38.9); % K, body temp SwanWain1997
metaData.mod1_author = {'Nina Marn'};
metaData.mod1_date = [2026 06 11];


% Control: cages 201 till 216
% 10 ppm: cages 217 till 232
% 50 ppm: cages 233 till 248
% 80 ppm: cages 249 till 264
% 180 ppm: cages 265 till 280

%% Experiment 298723 info:
cageNb         = 16; % 15 cages per treatment
% trmtLabel      = [1; 10; 50; 80; 180]; % treatment labels, ppm
trmtLabel      = 1; % treatment labels, ppm
% auxData.trmtLabel2 = trmtLabel; 
nbWeeks        = 22; % number of weeks of the experiment
a0             = 147; % day, age since hatch at first observation (experiment start 7 days before) 
c_X = [0; 10; 50; 80; 180]; % mg a.i./ kg feed = g a.i./ g food
c_X = c_X./ (396.7); % mol/ g feed
auxData.c_X = c_X; % mol/ g feed
auxData.trmtLabel = trmtLabel; 
auxData.a0 = a0;

% as per our conversation with Marcus we remove the first observation from
% the tN datasets in each treatment
% we should not consider start of egg laying if not more than 1/3 of cages
% of control lay eggs


%% set data

% unpack numbers from txt files
cd toxData % change to subfolder that contains txt files with the original data
% ingestion data
FID = fopen('298723_raw_food_data.txt');
datacell = textscan(FID, '%f%f%f%f%f%f', 'HeaderLines', 13, 'CollectOutput', 1);
fclose(FID);
A = datacell{1}; % 6-n matrix 
[row, col] = find(A(:,5) == 0 ); A(row,5) = 1;

%  cumulated eggs
FID = fopen('298723_raw_repro_data.txt');
datacell = textscan(FID, '%f%f%f%f%f%f%f', 'HeaderLines', 14, 'CollectOutput', 1);
fclose(FID);
B = datacell{1}; % 7-n matrix with  repro data 
[row, col] = find(B(:,6) == 0 ); B(row,6) = 1;

%  wet weight males and females
FID = fopen('298723_raw_weight_data.txt');
datacell = textscan(FID, '%f%f%f%f%f%f%f%f', 'HeaderLines', 15, 'CollectOutput', 1);
C = datacell{1}; % n-8 matrix with mean wet weight  Nb Time[w] Age[d] Condition[ppm] Sex Weight sd
[row, col] = find(C(:,7) == 0 ); C(row,7) = 1;
fclose(FID);

%  wet weight at hatch and 14 d
FID = fopen('298723_raw_offspringWeight_data.txt');
datacell = textscan(FID, '%f%f%f%f%f%f%f%f%f%f%f', 'HeaderLines', 15, 'CollectOutput', 1);
D = datacell{1}; % 
[row, col] = find(D(:,8) == 0 ); D(row,8) = 1;
fclose(FID);

cd ../ % back up one level





%% ingestion data
% passed as auxData for cage as well as mean and std values -
% assumptions on what males and females eat respectively are computed in
% the predict file
initiateCageNb = 200; % first cage number is 201, and there are 15 cages per treatment.
for i = 1 : length(trmtLabel) % scan through each treatment:
eval(['C',num2str(trmtLabel(i)),'data = A(find(A(:,5) == ', num2str(trmtLabel(i)),'),:);']) % extract data by condition
tJX       =  eval(['C',num2str(trmtLabel(i)),'data(:, [2, 4, 6])']); % g/d/ind, all cages.
trmtFldNm = num2str(trmtLabel(i)); % string, treatmentname for data fieldname for each cage;
    for j = 1 : cageNb % scan across the cages in order to obtain means and also exclude the dead birds from analysis
        initiateCageNb = initiateCageNb + 1; % looping through all cage numbers
        cageFldNm = num2str(initiateCageNb); % string - field name to indicate which cage.      
        eval(['cageData.tJXC',trmtFldNm,'.c',cageFldNm,' = tJX(find(tJX(:,1) == ', cageFldNm,'),2:end);']) % extract data by cageNb
    end
end
% manually remove the cages with dead birds in each treatment:
cageData.tJXC1 = rmfield(cageData.tJXC1, 'c208'); 
% cageData.tJXC10 = rmfield(cageData.tJXC10, {'c224','c230'});
% cageData.tJXC180 = rmfield(cageData.tJXC180, {'c265','c274'});

% create the data matrix for estimation using means: 
for i = 1:length(trmtLabel) % resume scan through each treatment:
    trmtFldNm = ['tJXC', num2str(trmtLabel(i))]; % string, treatment name for data fieldname for each cage;
    cageFieldNm   = fieldnames(cageData.(trmtFldNm)); % cell array with field names of each cage in the treatment
    allCages      = zeros(nbWeeks , length(cageFieldNm)); % empty matrix, to preallocate space for the ingestion trajectories of each cage
    allCagesRates = zeros(nbWeeks , length(cageFieldNm)); % empty matrix, to preallocate space for the ingestion trajectories of each cage
    for j = 1:length(cageFieldNm) % scan through all the cages where birds did not die
        allCages(:,j) =  cumsum(cageData.(trmtFldNm).(cageFieldNm{j})(:,2)); % g, wet weight cumulated food ingested in each cage
        allCagesRates(:,j) = cageData.(trmtFldNm).(cageFieldNm{j})(:,2)/7;  % g/d, daily ingestion of the cage
    end
    % Below means and sd for INGESTION RATES are computed as data for fitting the model:
   se.(trmtFldNm) = std(allCagesRates, 0, 2) * 7 * 2; % g/week/cage, standard deviation
   data.(trmtFldNm) = mean(allCagesRates, 2) * 7 * 2 ; % convert g/d till g/ week/ cage, takes the mean value of each each cage at each time point
   units.se.(trmtFldNm)  = 'g'; label.temp.(trmtFldNm) = 'standard deviation';
   data.(trmtFldNm) = [cageData.(trmtFldNm).(cageFieldNm{1})(:,1), data.(trmtFldNm)]; % d, age ; g wet weight, cumulated food ingestion per cage
   units.(trmtFldNm)     = {'d', 'g/d'};  label.(trmtFldNm) = {'time since birth', 'ingestion rate of wet weight of food PER CAGE'};  
   temp.(trmtFldNm)      = metaData.T_typical;  units.temp.(trmtFldNm) = 'K'; label.temp.(trmtFldNm) = 'temperature';
   bibkey.(trmtFldNm)    = 'Bayer298723'; comment.(trmtFldNm) = 'mean data from all cages';
   auxData.ingestion.(trmtFldNm).allCagesRates = allCagesRates;
end
% CUMULATIVE:
for i = 1:length(trmtLabel) % resume scan through each treatment:
    trmtFldNm = ['tJXC', num2str(trmtLabel(i))]; % string, treatment name for data fieldname for each cage;
    cageFieldNm   = fieldnames(cageData.(trmtFldNm)); % cell array with field names of each cage in the treatment
    allCages      = zeros(nbWeeks , length(cageFieldNm)); % empty matrix, to preallocate space for the ingestion trajectories of each cage
    allCagesRates = zeros(nbWeeks , length(cageFieldNm)); % empty matrix, to preallocate space for the ingestion trajectories of each cage
    for j = 1:length(cageFieldNm) % scan through all the cages where birds did not die
        allCages(:,j) =  cumsum(cageData.(trmtFldNm).(cageFieldNm{j})(:,2)); % g, wet weight cumulated food ingested in each cage
        allCagesRates(:,j) = cageData.(trmtFldNm).(cageFieldNm{j})(:,2);  % g/d, daily ingestion of the cage
    end
% Below means and sd for CUMULATIVE INGESTION are computed as data for fitting the model:
trmtFldNm2 = ['tcJXC', num2str(trmtLabel(i))]; % string, treatment name for data fieldname for each cage;
   se.(trmtFldNm2) = std(allCages, 0, 2) * 7 * 2; % g/week/cage, standard deviation
   data.(trmtFldNm2) = mean(allCages, 2) * 7 * 2 ; % convert g/d till g/ week/ cage, takes the mean value of each each cage at each time point
   units.se.(trmtFldNm2)  = 'g'; label.temp.(trmtFldNm2) = 'standard deviation';
   data.(trmtFldNm2) = [cageData.(trmtFldNm).(cageFieldNm{1})(:,1), data.(trmtFldNm2)]; % d, age ; g wet weight, cumulated food ingestion per cage
   units.(trmtFldNm2)     = {'d', 'g'};  label.(trmtFldNm2) = {'time since birth', 'cumulated wet weight of food ingested'};  
   temp.(trmtFldNm2)      = metaData.T_typical;  units.temp.(trmtFldNm2) = 'K'; label.temp.(trmtFldNm2) = 'temperature';
   bibkey.(trmtFldNm2)    = 'Bayer298723'; comment.(trmtFldNm2) = 'mean data from all cages';
%    auxData.ingestion.(trmtFldNm).allCages = allCages;
   auxData.ingestion.(trmtFldNm2).allCagesRates = allCagesRates;
end

% reproduction data
initiateCageNb = 200; % first cage number is 201, and there are 15 cages per treatment.
for i = 1 : length(trmtLabel) % scan through each treatment:
eval(['C',num2str(trmtLabel(i)),'data = B(find(B(:,6) == ', num2str(trmtLabel(i)),'),:);']) % pull out data by condition
trmtFldNm = ['tNC', num2str(trmtLabel(i))];
tN       =  eval(['C',num2str(trmtLabel(i)),'data(:, [2, 4, 7])']); % g/d/ind, all cages.
    for j = 1 : cageNb % scan across the cages in order to obtain means and also exclude the dead birds from analysis
    initiateCageNb = initiateCageNb + 1;      % looping through all cage numbers
    cageFldNm      = num2str(initiateCageNb); % string - field name to indicate which cage.      
    eval(['cageData.',trmtFldNm,'.c',cageFldNm,' = tN(find(tN(:,1) == ', cageFldNm,'),2:end);']) % extract data by cageNb
%     cageData.(trmtFldNm).(['c',cageFldNm])(:,2) = cumsum(cageData.(trmtFldNm).(['c',cageFldNm])(:,2)); % cum # eggs per cage
    cageData.(trmtFldNm).(['c',cageFldNm])(:,2) = cageData.(trmtFldNm).(['c',cageFldNm])(:,2); % cum # eggs per cage
    end
end
% manually remove the cages with dead birds in each treatment:
cageData.tNC1 = rmfield(cageData.tNC1, 'c208'); 
% cageData.tN10 = rmfield(cageData.tNC10, {'c224','c230'});
% cageData.tN180 = rmfield(cageData.tNC180, {'c265','c274'});
% create the data matrix for estimation using means: 
for i = 1:length(trmtLabel) % resume scan through each treatment:
    trmtFldNm = ['tNC', num2str(trmtLabel(i))]; % string, treatmentname for data fieldname for each cage;
    cageFieldNm   = fieldnames(cageData.(trmtFldNm)); % cell array with field names of each cage in the treatment
    allCages   = zeros(11 , length(cageFieldNm)); % empty matrix, to preallocate space for the trajectories of each cage
    for j = 1:length(cageFieldNm) % scan through all the cages where birds did not die
        allCages(:,j) =  cumsum(cageData.(trmtFldNm).(cageFieldNm{j})(:,2)); % #, cumulated eggs produced in each cage
    end
    % Below means and sd are computed as data for fitting the model:
   se.(trmtFldNm) = [0; std(allCages, 0, 2)]; %  standard deviation
   nn = length(cageFieldNm); % number of cages;
   se.(trmtFldNm) = se.(trmtFldNm)./ sqrt(nn); %
   data.(trmtFldNm) = mean(allCages, 2); % #, mean eggs produced in each cage
   data.(trmtFldNm) =  data.(trmtFldNm); % #, mean cumulated # eggs in each treatment
   units.se.(trmtFldNm)  = 'g'; label.temp.(trmtFldNm) = 'standard deviation';
%    data.(trmtFldNm) = [cageData.(trmtFldNm).(cageFieldNm{1})(:,1), data.(trmtFldNm)]; % d, age ; g wet weight, cumulated food ingestion per cage
% IMPORTANT - I think the data collection had an error and this should be one week less
data.(trmtFldNm) = [cageData.(trmtFldNm).(cageFieldNm{1})(:,1)-7, data.(trmtFldNm)]; % d, age ; g wet weight, cumulated food ingestion per cage
data.(trmtFldNm) = data.(trmtFldNm);
   units.(trmtFldNm)     = {'d', '#'};  label.(trmtFldNm) = {'time since birth', 'cumulated reproduction'};  
   temp.(trmtFldNm)      = metaData.T_typical;  units.temp.(trmtFldNm) = 'K'; label.temp.(trmtFldNm) = 'temperature';
   bibkey.(trmtFldNm)    = 'Bayer298723'; comment.(trmtFldNm) = 'mean data from all cages';
end

% female mean weight data
femC = C(C(:,6) == 2,:); % extract female values
initiateCageNb = 200; % first cage number is 201, and there are 15 cages per treatment.
for i = 1 : length(trmtLabel) % scan through each treatment:
    eval(['C',num2str(trmtLabel(i)),'data = femC(femC(:,7) == ', num2str(trmtLabel(i)),',:);']) %
    trmtFldNm = ['tWwC', num2str(trmtLabel(i))];
    tWw       =  eval(['C',num2str(trmtLabel(i)),'data(:, [2, 5, 8])']); % g wet weight all cages and times
    for j = 1 : cageNb % scan across the cages in order to obtain means and also exclude the dead birds from analysis
        initiateCageNb = initiateCageNb + 1;      % looping through all cage numbers
        cageFldNm      = num2str(initiateCageNb); % string - field name to indicate which cage.      
        eval(['cageData.',trmtFldNm,'.c',cageFldNm,' = tWw(find(tWw(:,1) == ', cageFldNm,'),2:end);']) % extract data by cageNb
    end
end
% manually remove the cages with dead birds in each treatment:
cageData.tWwC1 = rmfield(cageData.tWwC1, 'c208'); 
% cageData.tWwC10 = rmfield(cageData.tWwC10, {'c224','c230'});
% cageData.tWwC180 = rmfield(cageData.tWwC180, {'c265','c274'});
% create the data matrix for estimation using means: 
for i = 1:length(trmtLabel) % resume scan through each treatment:
    trmtFldNm = ['tWwC', num2str(trmtLabel(i))]; % string, treatmentname for data fieldname for each cage;
    cageFieldNm   = fieldnames(cageData.(trmtFldNm)); % cell array with field names of each cage in the treatment
    allCages   = zeros(6 , length(cageFieldNm)); % empty matrix, to preallocate space for the trajectories of each cage
    for j = 1:length(cageFieldNm) % scan through all the cages where birds did not die
    allCages(:,j) =  cageData.(trmtFldNm).(cageFieldNm{j})(:,2); % g, wet weight
    end
    % Below means and sd are computed as data for fitting the model:
   se.(trmtFldNm) = std(allCages, 0, 2); % g wet weight, standard deviation
   data.(trmtFldNm) = mean(allCages, 2); % g wet weight, mean cumulated ingestion of all cages  
   units.se.(trmtFldNm)  = 'g'; label.temp.(trmtFldNm) = 'standard deviation';
   data.(trmtFldNm) = [cageData.(trmtFldNm).(cageFieldNm{1})(:,1), data.(trmtFldNm)]; % d, age ; g wet weight, cumulated food ingestion per cage
   units.(trmtFldNm)     = {'d', 'g'};  label.(trmtFldNm) = {'time since birth', 'wet weight (female)'};  
   temp.(trmtFldNm)      = metaData.T_typical;  units.temp.(trmtFldNm) = 'K'; label.temp.(trmtFldNm) = 'temperature';
   bibkey.(trmtFldNm)    = 'Bayer298723'; comment.(trmtFldNm) = 'mean data from all cages';
end

% male mean weight data
maleC = C(C(:,6) == 1,:); % extract male values
initiateCageNb = 200; % first cage number is 201, and there are 15 cages per treatment.
for i = 1 : length(trmtLabel) % scan through each treatment:
    eval(['C',num2str(trmtLabel(i)),'data = maleC(maleC(:,7) == ', num2str(trmtLabel(i)),',:);']) %
    trmtFldNm = ['tWwmC', num2str(trmtLabel(i))];
    tWw       =  eval(['C',num2str(trmtLabel(i)),'data(:, [2, 5, 8])']); % g wet weight all cages and times
    for j = 1 : cageNb % scan across the cages in order to obtain means and also exclude the dead birds from analysis
        initiateCageNb = initiateCageNb + 1;      % looping through all cage numbers
        cageFldNm      = num2str(initiateCageNb); % string - field name to indicate which cage.      
        eval(['cageData.',trmtFldNm,'.c',cageFldNm,' = tWw(find(tWw(:,1) == ', cageFldNm,'),2:end);']) % extract data by cageNb
    end
end
% manually remove the cages with dead birds in each treatment:
cageData.tWwmC1 = rmfield(cageData.tWwmC1, 'c208'); 
% cageData.tWwmC10 = rmfield(cageData.tWwmC10, {'c224','c230'});
% cageData.tWwmC180 = rmfield(cageData.tWwmC180, {'c265','c274'});
% create the data matrix for estimation using means: 
for i = 1:length(trmtLabel) % resume scan through each treatment:
    trmtFldNm = ['tWwmC', num2str(trmtLabel(i))]; % string, treatmentname for data fieldname for each cage;
    cageFieldNm   = fieldnames(cageData.(trmtFldNm)); % cell array with field names of each cage in the treatment
    allCages   = zeros(6 , length(cageFieldNm)); % empty matrix, to preallocate space for the trajectories of each cage
    for j = 1:length(cageFieldNm) % scan through all the cages where birds did not die
    allCages(:,j) =  cageData.(trmtFldNm).(cageFieldNm{j})(:,2); % g, wet weight
    end
    % Below means and sd are computed as data for fitting the model:
   se.(trmtFldNm) = std(allCages, 0, 2); % g wet weight, standard deviation
   data.(trmtFldNm) = mean(allCages, 2); % g wet weight, mean cumulated ingestion of all cages  
   units.se.(trmtFldNm)  = 'g'; label.temp.(trmtFldNm) = 'standard deviation';
   data.(trmtFldNm) = [cageData.(trmtFldNm).(cageFieldNm{1})(:,1), data.(trmtFldNm)]; % d, age ; g wet weight, cumulated food ingestion per cage
   units.(trmtFldNm)     = {'d', 'g'};  label.(trmtFldNm) = {'time since birth', 'wet weight (male)'};  
   temp.(trmtFldNm)      = metaData.T_typical;  units.temp.(trmtFldNm) = 'K'; label.temp.(trmtFldNm) = 'temperature';
   bibkey.(trmtFldNm)    = 'Bayer298723'; comment.(trmtFldNm) = 'mean data from all cages';
end

%%  wet weight at hatch and at 14 d
initiateCageNb = 200; % first cage number is 201, and there are 15 cages per treatment.
for i = 1 : length(trmtLabel) % scan through each treatment:
eval(['C',num2str(trmtLabel(i)),'data = D(find(D(:,8) == ', num2str(trmtLabel(i)),'),:);']) % pull out data by condition
tWw14     = eval(['C',num2str(trmtLabel(i)),'data(:, [2, 7, 4])']); % cage nb (-), weeks, wet weight at 14d
tWwh      = eval(['C',num2str(trmtLabel(i)),'data(:, [2, 7, 3])']); % cage nb (-), weeks, wet weight at hatch
trmtFldNm = num2str(trmtLabel(i)); % string, treatment name for data fieldname for each cage;
   for j = 1 : cageNb % scan across the cages in order to obtain means and also exclude the dead birds from analysis
    initiateCageNb = initiateCageNb + 1;      % looping through all cage numbers
    cageFldNm      = num2str(initiateCageNb); % string - field name to indicate which cage.      
    eval(['cageData.tWw14C',trmtFldNm,'.c',cageFldNm,' = tWw14(find(tWw14(:,1) == ', cageFldNm,'),2:end);']) % extract data by cageNb
    eval(['cageData.tWwhC',trmtFldNm,'.c',cageFldNm,' = tWwh(find(tWwh(:,1) == ', cageFldNm,'),2:end);']) % extract data by cageNb
    end
end
% manually remove the cages with dead birds in each treatment:
cageData.tWw14C1 = rmfield(cageData.tWw14C1, 'c208'); 
% cageData.tWw14C10 = rmfield(cageData.tWw14C10, {'c224','c230'});
% cageData.tWw14C180 = rmfield(cageData.tWw14C180, {'c265','c274'});
cageData.tWwhC1 = rmfield(cageData.tWwhC1, 'c208'); 
% cageData.tWwhC10 = rmfield(cageData.tWwhC10, {'c224','c230'});
% cageData.tWwhC180 = rmfield(cageData.tWwhC180, {'c265','c274'});

% create the data matrix for estimation using means: 
for i = 1:length(trmtLabel) % resume scan through each treatment: 
    weeks = (13:22)';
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
            WwhallCages(k,j) =  mean(valWwh(meanWwh,2)); % g, wet weight at hatch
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
            Ww14allCages(k,j) =  mean(valWw14(meanWw14,2)); % g, wet weight at 14d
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
    units.se.(trmtFldNmHatch)  = 'g'; label.se.(trmtFldNmHatch) = 'standard deviation';
   units.(trmtFldNmHatch)     = {'d', 'g'};  label.(trmtFldNmHatch) = {'time since birth of mother', 'wet weight at hatch'};  
   temp.(trmtFldNmHatch)      = metaData.T_typical;  units.temp.(trmtFldNmHatch) = 'K'; label.temp.(trmtFldNmHatch) = 'temperature';
   bibkey.(trmtFldNmHatch)    = 'Bayer298723'; comment.(trmtFldNmHatch) = 'mean data from all cages';
   mean_std.(trmtFldNmHatch) = [ mean(WwhallCages(:),'omitnan'), std(WwhallCages(:),'omitnan')];
   % ------------------------ 14 days ------------------------------------
    se.(trmtFldNm)   = std(Ww14allCages, 0, 2,'omitnan'); % g wet weight, standard deviation
   data.(trmtFldNm) = [weeks, mean(Ww14allCages, 2, 'omitnan')]; % g wet weight, mean cumulated ingestion of all cages  
   row = find(isnan(mean(Ww14allCages, 2,'omitnan'))); % find rows (weeks of experiment) where no offpring reached 14d at all
    data.(trmtFldNm)(row,:) = []; % se.(trmtFldNm)(row,:) = []; % remove the weeks of not surviving offspring from the data 
   data.(trmtFldNm)(:,1) = (data.(trmtFldNm)(:,1) - 1) * 7 + a0; % convert week to age of the mother
    units.se.(trmtFldNm)  = 'g'; label.se.(trmtFldNm) = 'standard deviation'; % convert week to age of the mother
   units.(trmtFldNm)     = {'d', 'g'};  label.(trmtFldNm) = {'time since birth of mother', 'wet weight at 14d'};  
   temp.(trmtFldNm)      = metaData.T_typical;  units.temp.(trmtFldNm) = 'K'; label.temp.(trmtFldNm) = 'temperature';
   bibkey.(trmtFldNm)    = 'Bayer298723'; comment.(trmtFldNm) = 'mean data from all cages'; 
   mean_std.(trmtFldNm) = [ mean(Ww14allCages(:),'omitnan'), std(Ww14allCages(:),'omitnan')];
end
%   
% 
% %%  wet weight at 14 d
% for i = 1 : length(trmtLabel) % scan through each treatment:
%    eval(['C',num2str(trmtLabel(i)),'data = D(find(D(:,3) == ', num2str(trmtLabel(i)),'),:);']) % extract data by condition
%     tWw14      =  eval(['C',num2str(trmtLabel(i)),'data(:, [2, 4, 5])']); %  experiment time (weeks), mean wet weight (g), sd (g)
%     trmtFldNm = ['tWw14C', num2str(trmtLabel(i))]; % string, treatmentname for data fieldname for each cage;
%     data.(trmtFldNm)      = tWw14(:,[1, 2]); % wk, g experiment time, weight at 14d
% %        row = find(isnan(tWw14(:,[1, 2]))); % find rows (weeks of experiment) where no offpring reached 14d at all
% %    data.(trmtFldNm)(row,:) = [];  % remove the weeks of not surviving offspring from the data 
% 
%     data.(trmtFldNm)(:,1) = (data.(trmtFldNm)(:,1) - 1) * 7 + a0; % d, g age since birth, weight at 14d
%     units.(trmtFldNm)     = {'d', 'g'};  label.(trmtFldNm) = {'time since birth (mother)', 'wet weight at 14d'};  
%     temp.(trmtFldNm)      = metaData.T_typical;  units.temp.(trmtFldNm) = 'K'; label.temp.(trmtFldNm) = 'temperature';
%     bibkey.(trmtFldNm)    = 'Bayer299245'; comment.(trmtFldNm) = 'mean data from all cages';
%     
% 
% end
% 
% % data.tWw14C180 = data.tWw14C180(2:end,:);
% % data.stdWw14C180 = data.stdWw14C180(2:end,:);
% 
% %%  wet weight at hatch
% for i = 1 : length(trmtLabel) % scan through each treatment:
%    eval(['C',num2str(trmtLabel(i)),'data = E(find(E(:,3) == ', num2str(trmtLabel(i)),'),:);']) % extract data by condition
%    tWwh       =  eval(['C',num2str(trmtLabel(i)),'data(:, [2, 4, 5])']); %  experiment time (weeks), mean wet weight (g), sd (g)
%     trmtFldNm = ['tWwhC', num2str(trmtLabel(i))]; % string, treatmentname for data fieldname for each cage;
%     data.(trmtFldNm)      = tWwh(:,[1, 2]); % wk, g experiment time, weight at 14d
%     data.(trmtFldNm)(:,1) = (data.(trmtFldNm)(:,1) - 1) * 7 + a0; % d, g age since birth, weight at 14d
%     units.(trmtFldNm)     = {'d', 'g'};  label.(trmtFldNm) = {'time since birth (mother)', 'wet weight at hatch'};  
%     temp.(trmtFldNm)      = metaData.T_typical;  units.temp.(trmtFldNm) = 'K'; label.temp.(trmtFldNm) = 'temperature';
%     bibkey.(trmtFldNm)    = 'Bayer299245'; comment.(trmtFldNm) = 'mean data from all cages';
% %     trmtFldNm = ['stdWwhC', num2str(trmtLabel(i))]; % string, treatmentname for data fieldname for each cage;
%     data.(trmtFldNm)      = tWwh(:,[1, 3]); % wk, g experiment time, weight at 14d
%     data.(trmtFldNm)(:,1) = (data.(trmtFldNm)(:,1) - 1) * 7 + a0; % d, g age since birth, std of weight at 14d
%     units.(trmtFldNm)     = {'d', 'g'}; label.(trmtFldNm) = {'time since birth (mother)', 'Wwh standard deviation'};
%     bibkey.(trmtFldNm)    = 'Bayer299245'; comment.(trmtFldNm) = 'mean data from all cages';
   

%% pack auxData and txtData for output
% auxData.temp = temp; % temp, K
auxData.se = se;  auxData.mean_std = mean_std;% standard error for each data set
auxData.cageData = cageData; % data for each individual cage
txtData.units = units;
txtData.label = label;
txtData.bibkey = bibkey;
txtData.comment = comment;


%% References
bibkey = 'Bayer298723'; type = 'Misc'; bib = ...
'howpublished = {Data from Bayer Crop Science report M-298723-01-1 - contact bayer for accesing the report via their website}';
metaData.biblist.(bibkey) = ['''@', type, '{', bibkey, ', ' bib, '}'';'];
 
save data_298723.mat data auxData txtData
