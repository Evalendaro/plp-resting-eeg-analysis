%% Comparison of EEG features AmpPLP, AmpNoPLP and IC

clear;

% Packages, toolboxes and supporting functions
restoredefaultpath
addpath('./Supporting functions/')
% Required supporting packages:
%   discover-eeg-master
%   eeglab2025.0.0 (or later, then adjust eeglab_path and params.json)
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

% Regression formulas
lmFormula = ' ~ Amp + Pain + Age + Sex';
lmeFormula = ' ~ Amp + Pain + Age + Sex + (1|Subject)';

%% Analysis settings

% Whether to randomize subjects (for blinding while preparing the data analysis)
randomizeSubjects = false;

% Task = {'EYESOPEN', 'EYESCLOSED'}
task = 'EYESCLOSED';

% Number of bootstraps
nBoot = 5000;
%% Get features for each recording

% Average feature over repeated measures
avgFeature = false;

% {'APF', 'Power', 'Connectivity', 'Graph'}
features = {'Power', 'APF'};

bidsIDToSkip = {};

features_tbl = GetStudyFeatures(STUDY, task, randomizeSubjects,...
                                features, avgFeature, bidsIDToSkip);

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
main_stats = GetStats(tbl, ['AvgThetaPow', lmeFormula], nBoot, true);
save(fullfile(results_path,'main_stats_theta'),'main_stats');

% Sensitivity analysis - Linear model of per-subject averages
% Iterate over table and create average power per subject
uniqueSubjects = unique(tbl.Subject);
tbl2 = tbl;
tbl2(:,:) = [];

for i = 1:length(uniqueSubjects)
    subjectRows = tbl.Subject == uniqueSubjects(i);
    rows = find(subjectRows);

    tbl2 = [tbl2; tbl(rows(1),:)];
    tbl2.AvgThetaPow(i) = mean(tbl.AvgThetaPow(rows));
end

% Fit model and get stats
fprintf('\n---- Sensitivity analysis ----')
sens_stats = GetStats(tbl2, ['AvgThetaPow', lmFormula], nBoot, true);
save(fullfile(results_path,'sens_stats_theta'),'sens_stats');

% Unadjusted t-test AmpPLP vs AmpNoPLP
iAmpPLP = find(tbl2.Pain == "1");
iAmpNoPLP = find(tbl2.Amp=="1" & tbl2.Pain=="0");
iIC = find(tbl2.Amp=="0");
[~,p1,ci1,~] = ttest2(tbl2.AvgThetaPow(iAmpPLP),tbl2.AvgThetaPow(iAmpNoPLP), 'Tail', 'right');
[~,p2,ci2,~] = ttest2(tbl2.AvgThetaPow(iAmpNoPLP),tbl2.AvgThetaPow(iIC), 'Tail', 'both');

fprintf('\nUnadjusted t-test AmpPLP   vs AmpNoPLP: p = %.4f, CI = [%.3f, %.3f] (right-tailed) \n', p1, ci1(1), ci1(2));
fprintf(  'Unadjusted t-test AmpNoPLP vs IC:       p = %.4f, CI = [%.3f, %.3f] (two-tailed) \n', p2, ci2(1), ci2(2));

% Raincloud plots per measurement
theta_PLP_meas = tbl.AvgThetaPow(tbl.Pain == "1");
theta_AmpNoPLP_meas = tbl.AvgThetaPow((tbl.Amp == "1") & (tbl.Pain == "0"));
theta_IC_meas = tbl.AvgThetaPow(tbl.Amp == "0");

f = figure('Units','centimeters','Position', [10 10 24 7]);
rm_raincloud({theta_PLP_meas,theta_AmpNoPLP_meas,theta_IC_meas},[cAmpPLP;cAmpNoPLP;cIC]);
xlabel('logPower');
xlim([-5.2, 1.6])
ylim([-0.4, 0.7])
title('Average theta power per trial')
yticks([])
ax = gca;
ax.FontSize = 12; 

% fake legend
h(1) = scatter(nan,nan,10,cAmpPLP,'filled');
h(2) = scatter(nan,nan,10,cAmpNoPLP,'filled');
h(3) = scatter(nan,nan,10,cIC,'filled');
legend(h,'AmpPLP','AmpNoPLP', 'IC');

if randomizeSubjects
    ha = annotation('textbox',[.2 .5 .6 .1],'string','Dummy results');
    ha.HorizontalAlignment = 'center';
    ha.BackgroundColor = [0.9 0.5 1]; % make the box opaque with some color
    ha.FaceAlpha = 0.6;
end

figname = ['Theta_raincloud_meas_' task '.svg'];
saveas(f,fullfile(figures_path,figname));

% Raincloud plots per subject
theta_PLP_subj = tbl2.AvgThetaPow(tbl2.Pain == "1");
theta_AmpNoPLP_subj = tbl2.AvgThetaPow((tbl2.Amp == "1") & (tbl2.Pain == "0"));
theta_IC_subj = tbl2.AvgThetaPow(tbl2.Amp == "0");

f = figure('Units','centimeters','Position', [10 10 24 7]);
rm_raincloud({theta_PLP_subj,theta_AmpNoPLP_subj,theta_IC_subj},[cAmpPLP;cAmpNoPLP;cIC]);
xlabel('logPower');
xlim([-5.2, 1.6])
ylim([-0.4, 0.7])
title('Average theta power per subject')
yticks([])
ax = gca;
ax.FontSize = 12; 

if randomizeSubjects
    ha = annotation('textbox',[.2 .5 .6 .1],'string','Dummy results');
    ha.HorizontalAlignment = 'center';
    ha.BackgroundColor = [0.9 0.5 1]; % make the box opaque with some color
    ha.FaceAlpha = 0.6;
end

figname = ['Theta_raincloud_subj_' task '.svg'];
saveas(f,fullfile(figures_path,figname));

%%
close all
% To check model fits
figure; histogram(tbl.AvgThetaPow,10); title('AvgThetaPow per trial'); xlabel('logPower');
figure; histogram(tbl2.AvgThetaPow,10); title('AvgThetaPow per subject'); xlabel('logPower');
load(fullfile(results_path,'main_stats_theta'),'main_stats')
RunModelDiagnostics(main_stats, 'AvgThetaPow', true);
load(fullfile(results_path,'sens_stats_theta'),'sens_stats')
RunModelDiagnostics(sens_stats, 'AvgThetaPow', false);
%% CBPT over theta band
% ============== Specify which analysis to perform ================
% Contrast {'PLP', 'Amp', 'Pooled'} = {AmpPLP vs AmpNoPLP, AmpNoPLP vs IC, AmpPLP vs AmpNoPLP+IC}
contrast = 'Pooled';
% Weather to perform adjusted or unadjusted analysis
adjust = true;
% =================================================================

% Copy table of features
tbl = features_tbl;
fBand = params.FreqBand.theta;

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
cfg.frequency   = fBand;
cfg.correctm = 'cluster';
cfg.clusteralpha = 0.05;
cfg.clusterstatistic = 'maxsum';
cfg.alpha = 0.05;
cfg.tail = 1; % 0 = two-sided, 1 = positive/right tail, -1 = negative/left tail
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

power_fig = figure('Units','centimeters','Position', [10 10 18 6],'Visible','on');

cfg = [];
cfg.channel = 'all';
cfg.parameter = 'powspctrm';
cfg.avgoverchan = 'yes';
cfg.keepindividual = 'no'; % here individual = subjects
grandavgPain = ft_freqgrandaverage(cfg,contrastData(idx).Power);

l{1} = stdshade(squeeze(grandavgPain.powspctrm),0.1,c1,grandavgPain.freq);
hold on

grandavgNoPain = ft_freqgrandaverage(cfg,contrastData(~idx).Power);
l{2} = stdshade(squeeze(grandavgNoPain.powspctrm),0.1,c2,grandavgNoPain.freq);

if strcmp(contrast, 'PLP')
    legend([l{:}],'AmpPLP','AmpNoPLP');
elseif strcmp(contrast, 'Pooled')
    legend([l{:}],'AmpPLP','AmpNoPLP+IC');
elseif strcmp(contrast, 'Amp')
    legend([l{:}],'AmpNoPLP','IC');    
end
xlim(fBand)
ylim([-3.1, -1])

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
    plot(significant_freqs,-3*ones(1,length(significant_freqs)),'k','LineWidth',3);
else
    disp("No significant positive clusters")
end

if isfield(stat_contrast, 'negclusters')
    neg_cluster_pvals = [stat_contrast.negclusters(:).prob];
    neg_clust = find(neg_cluster_pvals < siglvl);
    neg = ismember(stat_contrast.negclusterslabelmat, neg_clust);
    significant_freqs = stat_contrast.freq(neg);
    plot(significant_freqs,-3*ones(1,length(significant_freqs)),'k','LineWidth',3);
else
    disp("No significant negative clusters")
end

if randomizeSubjects
    ha = annotation('textbox',[.2 .6 .6 .1],'string','Dummy results');
    ha.HorizontalAlignment = 'center';
    ha.BackgroundColor = [0.9 0.5 1]; % make the box opaque with some color
    ha.FaceAlpha = 0.6;
end

if adjust
    figname = ['Theta_' contrast '_adjusted_' task '.svg'];
else
    figname = ['Theta_' contrast '_unadjusted_' task '.svg'];
end
saveas(power_fig,fullfile(figures_path,figname));


%% APF Max

maxTbl = features_tbl;
maxTbl.Power = []; maxTbl.Cog = []; % remove redundant rows
maxTbl(isnan(maxTbl.Max),:) = []; % remove NaN entries


% Fit model and get stats
fprintf('\n---- Main results - Max ----')
main_stats = GetStats(maxTbl, ['Max', lmeFormula], nBoot, true);
save(fullfile(results_path,'main_stats_APFMax'),'main_stats');

% Sensitivity analysis - Per-subject model
% Iterate over table and create average power per subject
uniqueSubjects = unique(maxTbl.Subject);
maxTbl2 = maxTbl;
maxTbl2(:,:) = [];

for i = 1:length(uniqueSubjects)
    subjectRows = maxTbl.Subject == uniqueSubjects(i);
    rows = find(subjectRows);

    maxTbl2 = [maxTbl2; maxTbl(rows(1),:)];
    maxTbl2.Max(i) = mean(maxTbl.Max(rows));
end

% Fit model and get stats
fprintf('\n---- Sensitivity analysis - Max ----')
sens_stats = GetStats(maxTbl2, ['Max', lmFormula], nBoot, true);
save(fullfile(results_path,'sens_stats_APFMax'),'sens_stats');

% Unadjusted t-test AmpPLP vs AmpNoPLP
iAmpPLP = find(maxTbl2.Pain == "1");
iAmpNoPLP = find(maxTbl2.Amp=="1" & maxTbl2.Pain=="0");
iIC = find(maxTbl2.Amp=="0");
[~,p1,ci1,~] = ttest2(maxTbl2.Max(iAmpPLP),maxTbl2.Max(iAmpNoPLP), 'Tail', 'right');
[~,p2,ci2,~] = ttest2(maxTbl2.Max(iAmpNoPLP),maxTbl2.Max(iIC), 'Tail', 'both');

fprintf('\nUnadjusted t-test AmpPLP   vs AmpNoPLP: p = %.4f, CI = [%.3f, %.3f] (right-tailed) \n', p1, ci1(1), ci1(2));
fprintf(  'Unadjusted t-test AmpNoPLP vs IC:       p = %.4f, CI = [%.3f, %.3f] (two-tailed) \n', p2, ci2(1), ci2(2));

% Raincloud plots per measurement
max_PLP_meas = maxTbl.Max(maxTbl.Pain == "1");
max_AmpNoPLP_meas = maxTbl.Max((maxTbl.Amp == "1") & (maxTbl.Pain == "0"));
max_IC_meas = maxTbl.Max(maxTbl.Amp == "0");

% Raincloud plots per subject
max_PLP_subj = maxTbl2.Max(maxTbl2.Pain == "1");
max_AmpNoPLP_subj = maxTbl2.Max((maxTbl2.Amp == "1") & (maxTbl2.Pain == "0"));
max_IC_subj = maxTbl2.Max(maxTbl2.Amp == "0");

f = figure('Units','centimeters','Position', [10 10 16 16]);
tiledlayout(2,1,'Padding','compact');

nexttile
rm_raincloud({max_PLP_meas,max_AmpNoPLP_meas,max_IC_meas},[cAmpPLP;cAmpNoPLP;cIC]);
xlim(params.FreqBand.alpha + [-0.2, 0.2]);
ylim([-0.5, 1.2])
xticklabels([])
yticks([])
title('Per trial')
ax = gca;
ax.FontSize = 12; 

% fake legend
h(1) = scatter(nan,nan,10,cAmpPLP,'filled');
h(2) = scatter(nan,nan,10,cAmpNoPLP,'filled');
h(3) = scatter(nan,nan,10,cIC,'filled');
legend(h,'AmpPLP','AmpNoPLP', 'IC');

nexttile
rm_raincloud({max_PLP_subj,max_AmpNoPLP_subj,max_IC_subj},[cAmpPLP;cAmpNoPLP;cIC]);
xlim(params.FreqBand.alpha + [-0.2, 0.2]);
ylim([-0.5, 1.2])
yticks([])
xlabel('Frequency [Hz]')
title('Per subject')
ax = gca;
ax.FontSize = 12; 

sgtitle('Peak Alpha Frequency - Max')

if randomizeSubjects
    ha = annotation('textbox',[.2 .5 .6 .05],'string','Dummy results');
    ha.HorizontalAlignment = 'center';
    ha.BackgroundColor = [0.9 0.5 1]; % make the box opaque with some color
    ha.FaceAlpha = 0.6;
end

figname = ['Alpha_raincloud_max_' task '.svg'];
saveas(f,fullfile(figures_path,figname));
%%
close all
% To check model fits
figure; histogram(maxTbl.Max,10); title('PAF-Max per trial'); xlabel('Frequency [Hz]');
figure; histogram(maxTbl2.Max,10); title('PAF-Max per subject'); xlabel('Frequency [Hz]');
RunModelDiagnostics(main_stats, 'Max', true);
RunModelDiagnostics(sens_stats, 'Max', false);

%% Run model wihtout Amp to see if Age-effect pops out
% Note – only as diagnostics

lme = fitlme(maxTbl, ['Max', ' ~ Pain + Age + Sex + (1|Subject)']);
lm = fitlm(maxTbl2, ['Max', ' ~ Pain + Age + Sex']);

%% APF CoG

cogTbl = features_tbl;
cogTbl.Power = []; cogTbl.Max = []; % remove redundant rows


% Fit model and get stats
fprintf('\n---- Main results - CoG ----')
main_stats = GetStats(cogTbl, ['Cog', lmeFormula], nBoot, true);
save(fullfile(results_path,'main_stats_APFCog'),'main_stats');

% Sensitivity analysis - Per-subject model
% Iterate over table and create average power per subject
uniqueSubjects = unique(cogTbl.Subject);
cogTbl2 = cogTbl;
cogTbl2(:,:) = [];

for i = 1:length(uniqueSubjects)
    subjectRows = cogTbl.Subject == uniqueSubjects(i);
    rows = find(subjectRows);

    cogTbl2 = [cogTbl2; cogTbl(rows(1),:)];
    cogTbl2.Cog(i) = mean(cogTbl.Cog(rows));
end

% Fit model and get stats
fprintf('\n---- Sensitivity analysis - CoG ----')
sens_stats = GetStats(cogTbl2, ['Cog', lmFormula], nBoot, true);
save(fullfile(results_path,'sens_stats_APFCog'),'sens_stats');

% Unadjusted t-test AmpPLP vs AmpNoPLP
iAmpPLP = find(cogTbl2.Pain == "1");
iAmpNoPLP = find(cogTbl2.Amp=="1" & cogTbl2.Pain=="0");
iIC = find(cogTbl2.Amp=="0");
[~,p1,ci1,~] = ttest2(cogTbl2.Cog(iAmpPLP),cogTbl2.Cog(iAmpNoPLP), 'Tail', 'right');
[~,p2,ci2,~] = ttest2(cogTbl2.Cog(iAmpNoPLP),cogTbl2.Cog(iIC), 'Tail', 'both');

fprintf('\nUnadjusted t-test AmpPLP   vs AmpNoPLP: p = %.4f, CI = [%.3f, %.3f] (right-tailed) \n', p1, ci1(1), ci1(2));
fprintf(  'Unadjusted t-test AmpNoPLP vs IC:       p = %.4f, CI = [%.3f, %.3f] (two-tailed) \n', p2, ci2(1), ci2(2));

% Raincloudplots per measurement
cog_PLP_meas = cogTbl.Cog(cogTbl.Pain == "1");
cog_AmpNoPLP_meas = cogTbl.Cog((cogTbl.Amp == "1") & (cogTbl.Pain == "0"));
cog_IC_meas = cogTbl.Cog(cogTbl.Amp == "0");

% Raincloudplots per subject
cog_PLP_subj = cogTbl2.Cog(cogTbl2.Pain == "1");
cog_AmpNoPLP_subj = cogTbl2.Cog((cogTbl2.Amp == "1") & (cogTbl2.Pain == "0"));
cog_IC_subj = cogTbl2.Cog(cogTbl2.Amp == "0");

f = figure('Units','centimeters','Position', [10 10 16 16]);
tiledlayout(2,1,'Padding','compact');

nexttile
rm_raincloud({cog_PLP_meas,cog_AmpNoPLP_meas,cog_IC_meas},[cAmpPLP;cAmpNoPLP;cIC]);
xlim(params.FreqBand.alpha + [-0.2, 0.2]);
ylim([-0.5, 1.2])
yticks([])
xticklabels([])
%xlabel('Frequency [Hz]')
title('Per trial')
ax = gca;
ax.FontSize = 12; 

% fake legend
%h(1) = scatter(nan,nan,10,cAmpPLP,'filled');
%h(2) = scatter(nan,nan,10,cAmpNoPLP,'filled');
%h(3) = scatter(nan,nan,10,cIC,'filled');
%legend(h,'AmpPLP','AmpNoPLP', 'IC');

nexttile
rm_raincloud({cog_PLP_subj,cog_AmpNoPLP_subj,cog_IC_subj},[cAmpPLP;cAmpNoPLP;cIC]);
xlim(params.FreqBand.alpha + [-0.2, 0.2]);
ylim([-0.5, 1.2])
yticks([])
xlabel('Frequency [Hz]')
title('Per subject')
ax = gca;
ax.FontSize = 12; 

sgtitle('Peak Alpha Frequency - CoG')

if randomizeSubjects
    ha = annotation('textbox',[.2 .5 .6 .05],'string','Dummy results');
    ha.HorizontalAlignment = 'center';
    ha.BackgroundColor = [0.9 0.5 1]; % make the box opaque with some color
    ha.FaceAlpha = 0.6;
end

figname = ['Alpha_raincloud_cog_' task '.svg'];
saveas(f,fullfile(figures_path,figname));

%%
close all
% To check model fits
figure; histogram(cogTbl.Cog,8); title('PAF-CoG per trial'); xlabel('Frequency [Hz]');
figure; histogram(cogTbl2.Cog,8); title('PAF-CoG per subject'); xlabel('Frequency [Hz]');
RunModelDiagnostics(main_stats, 'Cog', true); 
RunModelDiagnostics(sens_stats, 'Cog', false);

