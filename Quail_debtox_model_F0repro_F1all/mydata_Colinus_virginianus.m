function [data, auxData, metaData, txtData, weights] = mydata_Colinus_virginianus 

metaData.author = {'Starrlight Augustine'; 'Dina Lika'; 'Nina Marn'; 'Benoit Goussen'};
metaData.institution = {'Akvaplan-niva', 'University of Crete', 'Rudjer Boskovic Institute', 'Ibacon'};
metaData.email = 'sta@akvaplan.niva.no';
metaData.date = [2022 03 09];
metaData.mod1_author = {'Nina Marn'};
metaData.mod1_date = [2026 06 11];
metaData.toxTest = 'OECD206';
metaData.species = 'Colinus virginianus';
metaData.casno = '658066-35-4';
metaData.compound = 'Fluopyram';
metaData.molWeight = 396.71; % g/mol, of Cu only
metaData.endpoint = {'cumulative feeding', 'body weight', 'cumulative number of eggs', 'F1 hatch weight', 'F1 weight at 14d'};
metaData.target = {'F0: overheads of reproduction and rate of egg maturation', 'F1: energy conducance'};
metaData.DEBpars = 'MarnLika2022';
metaData.DEBmodel = 'std';
metaData.T_typical  = C2K(38.9); % K, body temp SwanWain1997

%% Import data 
[data, auxData, ~, txtData] = mydata_Colinus_virginianus_299245 ;
[data2, auxData2, ~, txtData2] = mydata_Colinus_virginianus_298723 ;

%combine data from 299245 and from 298723

for fn = fieldnames(data2)'
   data.(fn{1}) = data2.(fn{1});
end

for fn = fieldnames(txtData2.label)'
   txtData.label.(fn{1}) = txtData2.label.(fn{1});
end

for fn = fieldnames(txtData2.label)'
   txtData.units.(fn{1}) = txtData2.units.(fn{1});
end

for fn = fieldnames(txtData2.bibkey)'
   txtData.bibkey.(fn{1}) = txtData2.bibkey.(fn{1});
end

for fn = fieldnames(auxData2.mean_std)'
   auxData.mean_std.(fn{1}) = auxData2.mean_std.(fn{1});
end

for fn = fieldnames(auxData2.se)'
   auxData.se.(fn{1}) = auxData2.se.(fn{1});
end

for fn = fieldnames(auxData2.Wwh14_all)'
   auxData.Wwh14_all.(fn{1}) = auxData2.Wwh14_all.(fn{1});
end


% all treatments: labels and nominal exposure concentrations
auxData.trmtLabel = sort([auxData.trmtLabel; auxData2.trmtLabel]); % all treatment labels ascending order
auxData.c_X = sort([auxData.c_X; auxData2.c_X]); % mol a.i./g wet food, treatment concentration in ascending order
a0.exp299 = auxData.a0;
a0.exp298 = auxData2.a0;
auxData.a0 = a0;  % d, age of birds at start of experiment
% start of egg laying in both experiments:
auxData.t0eggLaying.exp299 = data.tNC0(1,1)-7 ; % start of egg laying exp 299 - but they report start of egg laying, not egg set
% auxData.t0eggLaying.exp298 = 21 + (data.tNC1(1,1) - 7); % start of egg laying exp 298 % ORIGINAL
auxData.t0eggLaying.exp298 = 14 + (data.tNC1(1,1) - 7); % start of egg laying exp 298 % MODIFIED

% relates to upregulation in consumption start/end: experiment 299245 - the
% prelaying period was 40d (6 weeks), and we assume the upregulation starts in the
% middle of the period.
% auxData.tspanUpreg.exp299 = [auxData.t0eggLaying.exp299 - 20, data.tNC0(end,1)]; %ORIGINAL
 auxData.tspanUpreg.exp299 = [auxData.t0eggLaying.exp299 - 21, data.tNC0(end,1)]; %MODIFIED
% experiment 298723: we assume that the upregulation starts also (eye-balled)
% 20 days before egg laying. 
% photostimulation experiment 298
% 28 august: photo stim
% 1st egg Set recoreded on 4th of october (5 weeks! later) but only few hens. 
% auxData.tspanUpreg.exp298 = [auxData.t0eggLaying.exp298 - 20, data.tNC1(end,1)]; % ORIGINAL
% Assume upregulation started 3 weeks (21 days) before the week in which first eggs were observed
auxData.tspanUpreg.exp298 = [auxData.t0eggLaying.exp298 - 21, data.tNC1(end,1)]; % MODIFIED


 
% % for predict: 
% s_t      = (t<=upreg_end) * s_m * (t - upreg_start)/ (upreg_end - upreg_start);
% 
%      s_t      = (t> upreg_end) * s_m;


% use only the mean values for birth and hatch for the different treatments
for i = 1:length(auxData.trmtLabel)
    fldNm1 = ['tWwhC',num2str(auxData.trmtLabel(i))]; % data fieldname to remove
    fldNm2 = ['tWw14C',num2str(auxData.trmtLabel(i))]; % data fieldname to remove
    newFldNm1 = ['WwbC',num2str(auxData.trmtLabel(i))]; % data fieldname to add
    newFldNm2 = ['Ww14C',num2str(auxData.trmtLabel(i))]; % data fieldname to add
%     data.(newFldNm1) = mean(data.(fldNm1)(:,2)); % g, mean wet weight at birth (hatch)--> takes means of mean values per week
%     data.(newFldNm2) = mean(data.(fldNm2)(:,2)); % g, mean wet weight at 14d--> takes means of all ind. values
    data.(newFldNm1) = auxData.mean_std.(fldNm1)(1,1); % g, mean wet weight at birth (hatch)
    data.(newFldNm2) = auxData.mean_std.(fldNm2)(1,1); % g, mean wet weight at 14d
    txtData.bibkey.(newFldNm1) = txtData.bibkey.(fldNm1); txtData.bibkey.(newFldNm2) = txtData.bibkey.(fldNm2);
    txtData.label.(newFldNm1)  =   'wet weight' ; txtData.label.(newFldNm2)  = 'wet weight' ;
    txtData.units.(newFldNm1) = 'g'; txtData.units.(newFldNm2) = 'g';
     % add code for standard deviation
    auxData.se.(newFldNm1) = mean(auxData.se.(fldNm1), 'omitnan'); % standard deviation, mean of weekly std
    auxData.se.(newFldNm2) = mean(auxData.se.(fldNm2), 'omitnan'); % standard deviation, mean of weekly std
    auxData.mean_std.(newFldNm1) = auxData.mean_std.(fldNm1); % mean and standard deviation, calculated from raw data
    auxData.mean_std.(newFldNm2) = auxData.mean_std.(fldNm2); % mean and standard deviation, calculated from raw data
%
    data = rmfield(data,{(fldNm1),(fldNm2)}); % remove fields from data
    txtData.label = rmfield(txtData.label,{(fldNm1), (fldNm2)}); % remove fields from txtData.label
    txtData.units = rmfield(txtData.units,{(fldNm1), (fldNm2)}); % remove fields from txtData.units
    txtData.bibkey = rmfield(txtData.bibkey,{(fldNm1), (fldNm2)}); % remove fields from txtData.bibkey
end
treatment =  [0; 1; 10;50;80;180;250;500;501;1000;1001];
% treatment =  [0; 250; 501; 500; 1001;1000];
% treatment =  [0; 1];
% % % 
d = data; tD = txtData; 
clear data txtData 
% fieldNames = {'tJXC', 'tNC', 'tWwC', 'tWwmC', 'tWwhC', 'tWw14C'};
% fieldNames = {'tJXC', 'tNC', 'tWwC', 'tWwmC', 'WwbC', 'Ww14C'};
fieldNames = {'tJXC','tcJXC', 'tNC','tWwC', 'tWwmC', 'WwbC', 'Ww14C'};

for j = 1:length(treatment)
    aD.c_x = zeros(length(treatment),1);
    aD.trmtLabel = zeros(length(treatment),1);
    for i = 1:length(fieldNames)
        treatmentStr = num2str(treatment(j));
        data.([fieldNames{i}, treatmentStr]) = d.([fieldNames{i}, treatmentStr]);
        txtData.bibkey.([fieldNames{i}, treatmentStr]) = tD.bibkey.([fieldNames{i}, treatmentStr]);
        txtData.label.([fieldNames{i}, treatmentStr])  = tD.label.([fieldNames{i}, treatmentStr]) ;
        txtData.units.([fieldNames{i}, treatmentStr]) = tD.units.([fieldNames{i}, treatmentStr]);
    end
    aD.c_X(j,1) = auxData.c_X(find(auxData.trmtLabel == treatment(j)));
    aD.trmtLabel(j,1) = treatment(j) ;
end
%  0         0    0.0252    0.1260    0.2017    0.4537    0.5974    1.3360    1.3360    2.7275    2.7275
% auxData.c_X =  [0; 0]; 
% auxData.c_X =  [0;  0.5974;    1.3360;    1.3360;    2.7275;    2.7275]; %NM: I just commented this out now (2024/01/04) -- no idea why it's here!!
%auxData.c_X =  [0;0;0.0252;0.1260;0.2017;0.4537;0.5974;1.3360;1.3360;2.7275;2.7275]; 

auxData.trmtLabel = treatment ;
clear d tD 

% uni-variate data
% time - weight
data.tW = [ ... % time since birth (weeks), wet weight (g)
0.00	7.98
0.78	14.36
1.89	26.60
2.94	40.43
3.92	65.96
4.91	89.89
5.89	121.80
7.00	125.50
8.02	136.20
8.86	147.30
9.98	159.00
10.96	162.20
12.25	169.70
13.23	175.00
14.14	175.50
14.95	176.60
15.97	177.70];
data.tW(:,1)= data.tW(:,1) * 7; % convert weeks to d
txtData.units.tW   = {'d', 'g'};  txtData.label.tW = {'time since birth', 'wet weight','Jones&Hughes 1978'};  
auxData.temp.tW    = C2K(38.9);  txtData.units.temp.tW = 'K'; txtData.label.temp.tW = 'temperature';
txtData.bibkey.tW  = 'JoneHugh1978';
txtData.comment.tW = 'page1472, Figure 1, x-axis in the original article might be wrong labeled, the text in the article suggests it to be time in weeks';

%% set weights for all real data
weights = setweights(data, []);
weights.WwbC1000 = 0 * weights.WwbC1000; 
weights.WwbC1001 = 0 * weights.WwbC1001;
weights.Ww14C1000 = 0 * weights.Ww14C1000; 
weights.Ww14C1001 = 0 * weights.Ww14C1001;

%% Group plots

% numberOfTreaments = length(treatment);
% 
% switch numberOfTreaments
%     
% case 2
        
%         figTitle = {['C',num2str(treatment(1)),', ','C',num2str(treatment(2))]};    
%         set1 = {'tWwC',num2str(treatment(1)),', ','tWwC',num2str(treatment(2))}; 
%         set2 = {'tWwmC',num2str(treatment(1)),', ','tWwmC',num2str(treatment(2))}; 
%         set3 = {'tNC',num2str(treatment(1)),', ','tN',num2str(treatment(2))};
%         set4 = {'tJXC',num2str(treatment(1)),', ','tJXC',num2str(treatment(2))}; 
%         metaData.grp.sets = {set1, set2, set3, set4};
%         metaData.grp.comment = {figTitle, figTitle, figTitle, figTitle};

%         figTitle = {'controls: 299, 298'};    
%         set1 = {'tW', 'tWwC0', 'tWwC1'}; label1 = {'1978 control','299','298'} ;
%         set2 = {'tW', 'tWwmC0', 'tWwmC1'}; label2 = {'1978 control','299','298'} ;
%         set3 = {'tNC0', 'tNC1'}; label3 = {'299','298'} ;
%         set4 = {'tJXC0', 'tJXC1'};  label4 = {'299','298'} ;
%         metaData.grp.sets = {set1, set2, set3, set4};
%         metaData.grp.subtitle = {figTitle, figTitle, figTitle, figTitle};
%         metaData.grp.label = {label1, label2, label3, label4};
        
% figTitle = {'treatments 299: 0, 500, 500 recovery'};    
%         set1 = {'tWwC0', 'tWwC500', 'tWwC501'}; 
%         set2 = {'tWwmC0', 'tWwmC500', 'tWwmC501'}; 
%         set3 = {'tNC0', 'tNC500', 'tNC501'};
%         set4 = {'tJXC0', 'tJXC500', 'tJXC501'}; 
%         metaData.grp.sets = {set1, set2, set3, set4};
%         metaData.grp.comment = {figTitle, figTitle, figTitle, figTitle};
   
% figTitle = {'treatments 299: 0, 500 recov., 1000 recov.'};    
%         set1 = {'tWwC0', 'tWwC501', 'tWwC1001'}; 
%         set2 = {'tWwmC0', 'tWwmC501', 'tWwmC1001'}; 
%         set3 = {'tNC0', 'tNC501', 'tNC1001'};
%         set4 = {'tJXC0', 'tJXC501', 'tJXC1001'}; 
%         metaData.grp.sets = {set1, set2, set3, set4};
%         metaData.grp.comment = {figTitle, figTitle, figTitle, figTitle};

% figTitle = {'treatments 299: 0, 500 recov., 1000 recov., 1000 no recov.'};    
%         set1 = {'tWwC0', 'tWwC501', 'tWwC1001', 'tWwC1000'}; 
%         set2 = {'tWwmC0', 'tWwmC501', 'tWwmC1001', 'tWwmC1000'}; 
%         set3 = {'tNC0', 'tNC501', 'tNC1001', 'tNC1000'};
%         set4 = {'tJXC0', 'tJXC501', 'tJXC1001', 'tJXC1000'}; 
%         metaData.grp.sets = {set1, set2, set3, set4};
%         metaData.grp.comment = {figTitle, figTitle, figTitle, figTitle};

%         figTitle = {'exp 299: 1000rec,  control'};
%         set1 = {'tWwC1001','tWwC0'}; 
%         set2 = {'tWwmC1001','tWwmC0'}; 
%         set3 = {'tNC1001', 'tNC0'};
%         set4 = {'tJXC1001','tJXC0'}; 
%         metaData.grp.sets = {set1, set2, set3, set4};
%         metaData.grp.comment = {figTitle, figTitle, figTitle, figTitle};

        figTitle = {'exp 299: 1000, 1000rec, 500, 500rec, 250, control'};
        set1 = {'tWwC1000','tWwC1001','tWwC500','tWwC501','tWwC250','tWwC0'}; 
        set2 = {'tWwmC1000','tWwmC1001','tWwmC500','tWwmC501','tWwmC250','tWwmC0'}; 
        set3 = {'tNC1000','tNC1001','tNC500', 'tNC501', 'tNC250', 'tNC0'};
        set4 = {'tJXC1000','tJXC1001','tJXC500','tJXC501','tJXC250','tJXC0'}; 
        set5 = {'tcJXC1000','tcJXC1001','tcJXC500','tcJXC501','tcJXC250','tcJXC0'}; 
%         set6 = {'tcWwmC1000','tcWwmC1001','tcWwmC500','tcWwmC501','tcWwmC250','tcWwmC0'}; 
%         set7 = {'tcWwC1000','tcWwC1001','tcWwC500','tcWwC501','tcWwC250','tcWwC0'}; 
      figTitle2 = {'exp 298: 180, 80, 50, 10, control'};
        set6 = {'tWwC180','tWwC80','tWwC50','tWwC10','tWwC1'}; 
        set7 = {'tWwmC180','tWwmC80','tWwmC50','tWwmC10','tWwmC1'}; 
        set8 = {'tNC180','tNC80','tNC50', 'tNC10', 'tNC1'};
        set9 = {'tJXC180','tJXC80','tJXC50','tJXC10','tJXC1'}; 
        set10 = {'tcJXC180','tcJXC80','tcJXC50','tcJXC10','tcJXC1'}; 

        metaData.grp.sets = {set1, set2, set3, set4, set5, set6, set7, set8, set9, set10};
        metaData.grp.comment = {figTitle, figTitle, figTitle, figTitle, figTitle, figTitle2, figTitle2, figTitle2, figTitle2, figTitle2};
% 
        % figTitle299 = {'exp 299: 1000, 1000rec, 500, 500rec, 250, control'};
        % set1 = {'tW', 'tWwC1000','tWwC1001','tWwC500','tWwC501','tWwC250','tWwC0'}; 
        % set2 = {'tW', 'tWwmC1000','tWwmC1001','tWwmC500','tWwmC501','tWwmC250','tWwmC0'}; 
        % set3 = {'tNC1000','tNC1001','tNC500', 'tNC501', 'tNC250', 'tNC0'};
        % set4 = {'tJXC1000','tJXC1001','tJXC500','tJXC501','tJXC250','tJXC0'}; 
% %        experiment 298:
%         figTitle298 = {'exp 298: 180, 80, 50, 10, 0'};
%         set5 = {'tW', 'tWwC180', 'tWwC80', 'tWwC50', 'tWwC10','tWwC1'};
%         set6 = {'tW', 'tWwmC180','tWwmC80', 'tWwmC50', 'tWwmC10','tWwmC1'}; 
%         set7 = {'tNC180', 'tNC80', 'tNC50', 'tNC10','tNC1'}; 
%         set8 = {'tJXC180','tJXC80', 'tJXC50', 'tJXC10','tJXC1'}; 
%        the plots:
        % metaData.grp.sets = {set1, set2, set3, set4, set5, set6, set7, set8};
        % metaData.grp.subtitle = {figTitle299, figTitle299, figTitle299, figTitle299,  ...
        % figTitle298, figTitle298, figTitle298, figTitle298};

  
%% model
TK1 = 'The temperature, food density and  concentration in food are constant except for females upregulating feeding';
TK2 = 'The uptake rate is proportional to the surface area of the individual and to concentration in food';
TK3 = 'The elimination rate k_e is proportional to the internal concentration';
TK4 = 'Once inside the body, the compound is instantaneously partitioned between reserve and structure';
TK5 = 'A single parameters quantified the partioning of compound between reserves and structure';
TK6 = 'Reserves are made up of body reserve and mass/energy invested into reprodution.';
TK7 = 'In this manner the compound is also eliminated via reproduction';
TD1 = 'Effects are linked to the internal concentration c, scaled such that it has the dimension of the concentration if food';
TD2 = 'The stress s is absent (s=0) for concentrations less than c_0, and for larger concentrations equal to s=(c-c_0)/c_T';
TD3 = 'For F0: the overhead of reproduction and the egg maturation rate are divided by (1-s_ej) * s ';
TD4 = 'For F1: the mobilisation rate is muliplied by (1-s_ej) * s ';
metaData.model = struct('TK1',TK1, 'TK2',TK2, 'TK3',TK3, 'TK4',TK4,'TK5',TK5, 'TK6',TK6, 'TK7',TK7,'TD1',TD1, 'TD2',TD2, 'TD3',TD3, 'TD4',TD4);

%% Discussion points
D1 = 'The analysis is discussed in GMP REPORT XXX';
D2 = 'notice the cumulated feeding in experiment 298 is not as well captured as for 299.';
D3 = 'Notice that a 1978 historical growth curve of age-weight is used to place the growth (real and predicted) of males and females in these experiments into context.';
metaData.discussion = struct('D1',D1, 'D2',D2, 'D3',D3);

%% References
bibkey = 'Bayer299245'; type = 'Misc'; bib = ...
'howpublished = {Control data from Bayer Crop Science report M-299245-02-1 - contact bayer for accesing the report via their website}';
metaData.biblist.(bibkey) = ['''@', type, '{', bibkey, ', ' bib, '}'';'];
%
% bibkey = 'Bayer298723'; type = 'Misc'; bib = ...
% 'howpublished = {Data from Bayer Crop Science report M-298723-01-1 - contact bayer for accesing the report via their website}';
% metaData.biblist.(bibkey) = ['''@', type, '{', bibkey, ', ' bib, '}'';'];
%
bibkey = 'JoneHugh1978'; type = 'Article'; bib = [ ... 
'author = {Jones, J. E. and Hughes, B. L.}, ' ... 
'year = {1978}, ' ...
'title = {Comparison of Growth Rate, Body Weight, and Feed Conversion Between \emph{Coturnix} D1 Quail and Bobwhite Quail}, ' ...
'journal = {Poultry Science}, ' ...
'volume = {57}, ' ...
'number = {5}, '...
'doi = {10.3382/ps.0571471}, ' ...
'pages = {1471--1472}'];
metaData.biblist.(bibkey) = ['''@', type, '{', bibkey, ', ' bib, '}'';'];
%
bibkey = 'oecd2006'; type = 'techreport'; bib = [ ... 
'institution = {OECD Environment, Health and Safety Publications Series on Testing and Assessment}, ' ... 
'year = {2006}, ' ...
'author = {OECD}, '...
'title = {DETAILED REVIEW PAPER FOR AVIAN TWO-GENERATION TOXICITY TEST}']; % ...
metaData.biblist.(bibkey) = ['''@', type, '{', bibkey, ', ' bib, '}'';'];
%
bibkey = 'OECD206'; type = 'techreport'; bib = [ ...
'doi = {10.1787/9789264304741-16-en}, ' ... 
'author = {OECD}, ' ...
'year = {2018}, ' ...
'title  = {Avian Reproduction Test (OECD TG 206)}, ' ...
'institution = {OECD Publishing, Paris}, ' ...
'series = {OECD Guidelines for the Testing of Chemicals, Section 2}, ' ...
'howpublished = {https://www.oecd-ilibrary.org/content/component/9789264304741-16-en}'];
metaData.biblist.(bibkey) = ['''@', type, '{', bibkey, ', ' bib, '}'';'];
%
bibkey = 'MarnLika2022'; type = 'Article'; bib = [ ... 
'author = {Marn, N. and Lika, K. and Augustine, S. and Goussen, B. and Ebeling, M. and Heckmann, D. and Gergs, A.}, ' ... 
'year = {2022}, ' ...
'title = {Energetic basis for bird ontogeny and egg laying applied to the bobwhite quail}, ' ...
'journal = {DEB special issue, Journal of Concervation Physiology}, ' ...
'comment = {under revision}, ' ...
'volume = {}, ' ...
'number = {}, '...
'pages = {}'];
metaData.biblist.(bibkey) = ['''@', type, '{', bibkey, ', ' bib, '}'';'];
%
bibkey = 'CAS'; type = 'Misc'; bib = ...
'howpublished = {\url{https://commonchemistry.cas.org/detail?cas_rn=658066-35-4}}';
metaData.biblist.(bibkey) = ['''@', type, '{', bibkey, ', ' bib, '}'';'];
% 
bibkey = 'EPA'; type = 'Misc'; bib = ...
'howpublished = {\url{https://sor.epa.gov/sor_internet/registry/substreg/searchandretrieve/advancedsearch/externalSearch.do?p_type=CASNO&p_value=658066-35-4}}';
metaData.biblist.(bibkey) = ['''@', type, '{', bibkey, ', ' bib, '}'';'];
% 