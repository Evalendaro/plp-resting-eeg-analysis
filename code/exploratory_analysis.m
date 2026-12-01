%% Exploratory comparison of EEG features AmpPLP, AmpNoPLP and IC

clear;

% Packages, toolboxes and supporting functions
restoredefaultpath
addpath('./Supporting functions/')
% Required supporting packages:
%   discover-eeg-master
%   eeglab2025.0.0 (or later, then adjust eeglab_path)
%   Fieldtrip toolbox
%   BCT/2019_03_03_BCT (or later, then just then adjust params.json)
discover_path = './Supporting functions/discover-eeg-master/';
eeglab_path = './Supporting functions/eeglab2025.0.0/';
ft_path = './Supporting functions/FieldTrip Toolbox/';
addpath(genpath(discover_path))
addpath(eeglab_path)
addpath(ft_path)
ft_defaults % initiate Fieldtrip
%%
% Path to params.json file
params_path = 'params.json';
params = define_params(params_path);
% Path to STUDY file
study_path = params.PreprocessedDataPath;
STUDY = pop_loadstudy('filename', 'Investigating Neuro-Ocillatory Correlates of Phantom Limb Pain with Resting State High-Density EEG-clean.study', 'filepath', study_path);
% Destination of figures and results
figures_path = append(study_path, '/analysis/figures');
results_path = append(study_path, '/analysis/results');
if ~isdir(figures_path)
    mkdir(figures_path)
end
if ~isdir(results_path)
    mkdir(results_path)
end

% Colors for plotting
colors = lines(4);
cAmpPLP = colors(3,:);
cAmpNoPLP = colors(1,:);
cIC = colors(2,:);
cPooled = colors(4,:);

%% Get features for each recording

% Whether to andomize subjects to the different categories 
% (done while preparing the data analysis)
randomizeSubjects = false;

% Task = {'EYESOPEN', 'EYESCLOSED'}
task = 'EYESCLOSED';

% Average feature over repeated measures
avgFeature = true;

% {'APF', 'Power', 'Connectivity', 'Graph'}
features = {'Power'};

bidsIDToSkip = {};

features_tbl = GetStudyFeatures(STUDY, task, randomizeSubjects,...
                                features, avgFeature, bidsIDToSkip);

%% CBPT over alpha band or full frequency spectrum
% ============== Specify which analysis to perform ================
% Contrast {'PLP', 'Amp', 'Pooled'} = {AmpPLP vs AmpNoPLP, AmpNoPLP vs IC, AmpPLP vs AmpNoPLP+IC}
contrast = 'PLP';
% fBand = {'Alpha', 'Full'}
fBand = 'Alpha';
% Weather to perform adjusted or unadjusted analysis
adjust = true;
% =================================================================

% Copy table of features
tbl = features_tbl;

% Set to alpha band or to [1,100]
if strcmp(fBand, 'Alpha')
    freqRange = params.FreqBand.alpha;
elseif strcmp (fBand, 'Full')
    freqRange = [1, 100];
end


% If PLP contrast -> remove ICs
if strcmp(contrast, 'PLP')
    toDelete = tbl.Amp == "0";
    tbl(toDelete,:) = [];
% If Amp contrast -> remove AmpPLPs
elseif strcmp(contrast, 'Amp')
    toDelete = tbl.Pain == "1";
    tbl(toDelete,:) = [];
end

% Iterate over table and create struct with average power per subject and covariates
uniqueSubjects = unique(tbl.Subject);
contrastData = struct();
for i = 1:length(uniqueSubjects)
    subjectRows = tbl.Subject == uniqueSubjects(i);
    rows = find(subjectRows);

    % Get grand average power across trials
    cfg = [];
    cfg.channel = 'all';
    cfg.parameter = 'powspctrm';
    cfg.keepindividual = 'no'; % here individual = trials
    pwrRows = tbl.Power(rows);
    grandavg = ft_freqgrandaverage(cfg,pwrRows{:});
    % log-transform power spectrum for more robust normailty assumption
    grandavg.powspctrm = log(grandavg.powspctrm);
    contrastData(i).Power = grandavg;

    contrastData(i).Age = tbl.Age(rows(1));

    if tbl.Sex(rows(1)) == 'F' % F
        contrastData(i).Sex = 1;
    else % M
        contrastData(i).Sex = 2;
    end

    if tbl.Amp(rows(1)) == '1' % Amp
        contrastData(i).Amp = 1;
    else % No amp
        contrastData(i).Amp = 2;
    end

    if tbl.Pain(rows(1)) == '1' % Pain
        contrastData(i).Pain = 1;
    else % No pain
        contrastData(i).Pain = 2;
    end
    
    subj = strsplit(string(uniqueSubjects(i)), '-');
    contrastData(i).Subject = str2num(subj(2));
end

cfg = [];
cfg.avgoverchan = 'yes';
cfg.method = 'montecarlo';
if adjust
    cfg.statistic = 'ft_statfun_indepsamplesregrT';
else
    cfg.statistic = 'ft_statfun_indepsamplesT';
end
cfg.parameter = 'powspctrm';
cfg.frequency   = freqRange;
cfg.correctm = 'cluster';
cfg.clusteralpha = 0.05;
cfg.clusterstatistic = 'maxsum';
cfg.alpha = 0.025;
cfg.tail = 0; % 0 = two-sided, 1 = positive/right tail, -1 = negative/left tail
cfg.clustertail = cfg.tail;
cfg.numrandomization = 5000;

% design matrix
if strcmp(contrast, 'Amp') % Amp as independent variable
    design = [contrastData.Amp];    ...
else % contrast PLP or Pooled --> Pain as independent variable
    design = [contrastData.Pain];   ... 
end

% Add covariates for adjusted test
if adjust
    design = [  design; ...
                [contrastData.Age]; ... % covariate 1
                [contrastData.Sex]];    % covariate 2
end   

cfg.design = design;
cfg.ivar   = 1;    % Independent variable, main effect to test
if adjust
    cfg.covariate = [2 3];  % Covariates
end
cfg.avgoverfreq = 'no';

if strcmp(contrast, 'Amp')
    idx = [contrastData.Amp] == 1;
    stat_contrast = ft_freqstatistics(cfg, contrastData(idx).Power, contrastData(~idx).Power);
else % contrast PLP or Pooled --> Pain
    idx = [contrastData.Pain] == 1;
    stat_contrast = ft_freqstatistics(cfg, contrastData(idx).Power, contrastData(~idx).Power);
end

% Set plot colors based on contrast
if strcmp(contrast, 'PLP')
    c1 = cAmpPLP;
    c2 = cAmpNoPLP;
elseif strcmp(contrast, 'Amp')
    c1 = cAmpNoPLP;
    c2 = cIC;
elseif strcmp(contrast, 'Pooled')
    c1 = cAmpPLP;
    c2 = cPooled;
end

power_fig = figure('Units','centimeters','Position', [10 10 18 8],'Visible','on');

cfg = [];
cfg.channel = 'all';
cfg.parameter = 'powspctrm';
cfg.avgoverchan = 'yes';
cfg.keepindividual = 'no'; % here individual = subjects
grandavgPain = ft_freqgrandaverage(cfg,contrastData(idx).Power);
l = {};
l{1} = stdshade(squeeze(grandavgPain.powspctrm),0.1,c1,grandavgPain.freq);
hold on

grandavgNoPain = ft_freqgrandaverage(cfg,contrastData(~idx).Power);
l{2} = stdshade(squeeze(grandavgNoPain.powspctrm),0.1,c2,grandavgNoPain.freq);

if strcmp(contrast, 'PLP')
    lgd = {'AmpPLP','AmpNoPLP'};
elseif strcmp(contrast, 'Pooled')
    lgd = {'AmpPLP','AmpNoPLP+IC'}
elseif strcmp(contrast, 'Amp')
    lgd = {'AmpNoPLP','IC'}; 
end
xlim(freqRange)
if strcmp(fBand, 'Alpha')
    ymin=-3.5;
else
    ymin = -7.5;
end
ylim([ymin, -1])

if adjust
    ttl = strcat(contrast, ' contrast, adjusted');
else
    ttl = strcat(contrast, ' contrast, unadjusted');
end
%title(ttl)
ylabel('logPower');
xlabel('Frequency (Hz)');
ax = gca;
ax.FontSize = 12; 

% Indicate significant clusters
siglvl = 0.05;
if isfield(stat_contrast, 'posclusters')
    pos_cluster_pvals = [stat_contrast.posclusters(:).prob];
    pos_clust = find(pos_cluster_pvals < siglvl);
    pos = ismember(stat_contrast.posclusterslabelmat, pos_clust);
    significant_freqs = stat_contrast.freq(pos);
    if ~isempty(significant_freqs)
        fprintf('Significant frequencies: %.3f–%.3f Hz, p = %.3f', ...
            significant_freqs(1), significant_freqs(end), stat_contrast.posclusters(:).prob)
        l{end+1} = plot(significant_freqs,(ymin+0.01)*ones(1,length(significant_freqs)),'k','LineWidth',3);
        lgd{end+1} = 'Significant cluster';
    end
else
    disp("No significant positive clusters")
end

if isfield(stat_contrast, 'negclusters')
    neg_cluster_pvals = [stat_contrast.negclusters(:).prob];
    neg_clust = find(neg_cluster_pvals < siglvl);
    neg = ismember(stat_contrast.negclusterslabelmat, neg_clust);
    significant_freqs = stat_contrast.freq(neg);
    if ~isempty(significant_freqs)
        l{end+1} = plot(significant_freqs,(ymin+0.01)*ones(1,length(significant_freqs)),'k','LineWidth',3);
        lgd{end+1} = 'Significant cluster';
    end
else
    disp("No significant negative clusters")
end

legend([l{:}],lgd{:})

if randomizeSubjects
    ha = annotation('textbox',[.2 .6 .6 .1],'string','Dummy results');
    ha.HorizontalAlignment = 'center';
    ha.BackgroundColor = [0.9 0.5 1]; % make the box opaque with some color
    ha.FaceAlpha = 0.6;
end

if adjust
    figname = [fBand 'CBPT_' contrast '_adjusted_' task '.svg'];
else
    figname = [fBand 'CBPT_' contrast '_unadjusted_' task '.svg'];
end
saveas(power_fig,fullfile(figures_path,figname));
%% Compare power across channels
% ============== Specify which analysis to perform ================
% Contrast {'PLP', 'Amp', 'Pooled'} = {AmpPLP vs AmpNoPLP, AmpNoPLP vs IC, AmpPLP vs AmpNoPLP+IC}
contrast = 'Amp';
% fBand = {'Alpha', 'Full'}
fBand = 'Alpha';
% Weather to perform adjusted or unadjusted analysis
adjust = true;
% =================================================================

% Copy table of features
tbl = features_tbl;

% Set to alpha band or to [1,100]
if strcmp(fBand, 'Alpha')
    freqRange = params.FreqBand.alpha;
elseif strcmp (fBand, 'Full')
    freqRange = [1, 100];
end

% If PLP contrast -> remove ICs
if strcmp(contrast, 'PLP')
    toDelete = tbl.Amp == "0";
    tbl(toDelete,:) = [];
% If Amp contrast -> remove AmpPLPs
elseif strcmp(contrast, 'Amp')
    toDelete = tbl.Pain == "1";
    tbl(toDelete,:) = [];
end



% Electrode montage
elec = ft_read_sens(strcat(ft_path,'template/electrode/standard_1005.elc'));

% Iterate over table and create struct with average power per subject and covariates
uniqueSubjects = unique(tbl.Subject);
contrastData = struct();

for i = 1:length(uniqueSubjects)
    subjectRows = tbl.Subject == uniqueSubjects(i);
    rows = find(subjectRows);

    % Get grand average power across trials
    cfg = [];
    cfg.channel = 'all';
    cfg.parameter = 'powspctrm';
    cfg.keepindividual = 'no'; % here individual = trials
    pwrRows = tbl.Power(rows);
    grandavg = ft_freqgrandaverage(cfg,pwrRows{:});
    contrastData(i).Power = grandavg;

    contrastData(i).Age = tbl.Age(rows(1));

    if tbl.Sex(rows(1)) == 'F' % F
        contrastData(i).Sex = 1;
    else % M
        contrastData(i).Sex = 2;
    end

    if tbl.Amp(rows(1)) == '1' % Amp
        contrastData(i).Amp = 1;
    else % No amp
        contrastData(i).Amp = 2;
    end

    if tbl.Pain(rows(1)) == '1' % Pain
        contrastData(i).Pain = 1;
    else % No pain
        contrastData(i).Pain = 2;
    end
    
    subj = strsplit(string(uniqueSubjects(i)), '-');
    contrastData(i).Subject = str2num(subj(2));
end

% Prepare neighbors using the standard 10-05 montage
cfg = [];
cfg.method = 'distance';
cfg.elec = elec;
cfg_neigh = ft_prepare_neighbours(cfg, contrastData(1).Power);

cfg = [];
cfg.avgoverchan = 'no'; % this time don't avg over chans
cfg.method = 'montecarlo';
if adjust
    cfg.statistic = 'ft_statfun_indepsamplesregrT';
else
    cfg.statistic = 'ft_statfun_indepsamplesT';
end
cfg.parameter = 'powspctrm';
cfg.frequency   = freqRange;
cfg.correctm = 'cluster';
cfg.clusteralpha = 0.05;
cfg.clusterstatistic = 'maxsum';
cfg.alpha = 0.025;
cfg.tail = 0; % two-tailed
cfg.clustertail = cfg.tail;
cfg.numrandomization = 5000;
cfg.neighbours = cfg_neigh;  % add neighbours to cluster over channels    
cfg.minnbchan = 2; % minimum number of neighbouring channels that is required

% design matrix
if strcmp(contrast, 'Amp') % Amp as independent variable
    design = [contrastData.Amp];    ...
else % contrast PLP or Pooled --> Pain as independent variable
    design = [contrastData.Pain];   ... 
end

% Add covariates for adjusted test
if adjust
    design = [  design; ...
                [contrastData.Age]; ... % covariate 1
                [contrastData.Sex]];    % covariate 2
end   

cfg.design = design;
cfg.ivar   = 1;    % Independent variable, main effect to test
if adjust
    cfg.covariate = [2 3];  % Covariates
end
cfg.avgoverfreq = 'no';

if strcmp(contrast, 'Amp')
    idx = [contrastData.Amp] == 1;
    stat_contrast = ft_freqstatistics(cfg, contrastData(idx).Power, contrastData(~idx).Power);
else % contrast PLP or Pooled --> Pain
    idx = [contrastData.Pain] == 1;
    stat_contrast = ft_freqstatistics(cfg, contrastData(idx).Power, contrastData(~idx).Power);
end

%%
% Plot clusters
cfg= [];
cfg.alpha      = .05; % don't set this higher than 0.3...
cfg.parameter  = 'stat';
cfg.zlim       = [-3 3];
cfg.elec       = elec;
cfg.subplotsize = [2,3];
cfg.highlightseries = {'labels', 'labels', 'labels', 'labels', 'labels'};
cfg.style = 'straight';
try
    ft_clusterplot(cfg, stat_contrast);
catch
    disp('no clusters present with a p-value lower than the specified alpha, nothing to plot')
end

% Format figure labels
lbls = findall(gcf,'-property','FontSize');
for i = 1:length(lbls)
    try
        if contains(lbls(i).String, 'freq')
            lbls(i).String = erase(lbls(i).String, 'freq:');
            lbls(i).FontSize = 12;
        end
    end
end


%% Pain intensity

% Whether to andomize subjects to the different categories 
% (done while preparing the data analysis)
randomizeSubjects = false;

% Task = {'EYESOPEN', 'EYESCLOSED'}
task = 'EYESCLOSED';

% Average feature over repeated measures
avgFeature = false;

% {'APF', 'Power', 'Connectivity', 'Graph'}
features = {'Power', 'APF', 'Intensity'};

bidsIDToSkip = {};

features_tbl = GetStudyFeatures(STUDY, task, randomizeSubjects,...
                                features, avgFeature, bidsIDToSkip);

features_tbl(isnan(features_tbl.PainIntensity),:) = [];
features_tbl

% Regression formulas
lmeFormula = ' ~ PainIntensity + Age + Sex + (1|Subject)';

%% Theta power

% Compute average theta power across channels and theta band frequencies
allPow = features_tbl.Power;
cfg.channel = 'all';
cfg.parameter = 'powspctrm';
cfg.foilim = params.FreqBand.theta;
cfg.keepindividual = 'yes'; % here individual = trial
grandavg = ft_freqgrandaverage(cfg,allPow{:}); % extract the theta band
avgThetaPow = squeeze(mean(mean(grandavg.powspctrm,3),2)); % avg across channels and freqs

% Create new table with log(AvgThetaPow) as variable
tbl = features_tbl;
tbl.Max = []; tbl.Cog = []; tbl.Power = []; % remove redundant rows
for i = 1:height(tbl)
    tbl.AvgThetaPow(i) = log(avgThetaPow(i));
end

% Fit model and get stats
fprintf('\n---- Main results ----')
mdl = fitlme(tbl, ['AvgThetaPow', lmeFormula])

%% APF Max

maxTbl = features_tbl;
maxTbl.Power = []; maxTbl.Cog = []; % remove redundant rows
maxTbl(isnan(maxTbl.Max),:) = []; % remove NaN entries

% Fit model and get stats
fprintf('\n---- Main results - Max ----')
mdl = fitlme(maxTbl, ['Max', lmeFormula])

%% APF CoG

cogTbl = features_tbl;
cogTbl.Power = []; cogTbl.Max = []; % remove redundant rows

% Fit model and get stats
fprintf('\n---- Main results - CoG ----')
mdl = fitlme(cogTbl, ['Cog', lmeFormula])
