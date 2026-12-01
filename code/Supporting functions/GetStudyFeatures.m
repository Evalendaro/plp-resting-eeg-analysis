function features_tbl = GetStudyFeatures(STUDY, task, randomizeSubjects, ...
    featureLbls, toAverage, bidsIDToSkip)


% Index of recordings
recIdx = 1:length(STUDY.datasetinfo);

% Sort participants by group
amp_group = categorical([STUDY.datasetinfo.Amputee]);
pain_group = categorical([STUDY.datasetinfo.Pain]);

% Amp
mask_amp = ismember(amp_group,'1');
amp_idx = recIdx(mask_amp);
amp_subjs = unique({STUDY.datasetinfo(amp_idx).subject});
n_amp = length(amp_subjs);

% IC
mask_IC = ismember(amp_group,'0');
IC_idx = recIdx(mask_IC);
IC_subjs = unique({STUDY.datasetinfo(IC_idx).subject});

% PP
mask_PP = ismember(pain_group,'1');
PP_idx = recIdx(mask_PP);
PP_subjs = unique({STUDY.datasetinfo(PP_idx).subject});
n_PP = length(PP_subjs);

% NoPP = Amp but not PP
mask_NoPP = mask_amp & ~mask_PP;
NoPP_idx = recIdx(mask_NoPP);
NoPP_subjs = unique({STUDY.datasetinfo(NoPP_idx).subject});

if randomizeSubjects

    % For reproducability
    rng(12);

    % Reassign subject IDs
    all_subjs = [amp_subjs IC_subjs];
    n_subj = length(all_subjs);
    all_subjs = all_subjs(randperm(n_subj));
    amp_subjs = all_subjs(1:n_amp);
    IC_subjs = all_subjs(n_amp+1:end);
    PP_subjs = amp_subjs(1:n_PP);
    NoPP_subjs = amp_subjs(n_PP+1:end);
end

% Paths etc
apf_path = fullfile(STUDY.filepath, 'EEG_features','power');
power_path = fullfile(STUDY.filepath, 'EEG_features','power');
connectivity_path = fullfile(STUDY.filepath, 'EEG_features','connectivity');
graph_path = fullfile(STUDY.filepath, 'EEG_features','graph_measures');
freqBands = {'theta','alpha','beta','gamma'};
connMeas = {'dwpli','aec'};
if contains('Intensity', featureLbls)
    % Load pain intensity data
    piPath = append(STUDY.filepath, '/pain-questionnaire_sessions.tsv');
    pi = readtable(piPath, 'FileType', 'text', 'Delimiter', '\t');
end

% One struct that allows for comparison PP vs NoPP
features = struct();

for i=1:length(STUDY.datasetinfo)
    if strcmp(STUDY.datasetinfo(i).task, task)
        x = strsplit(STUDY.datasetinfo(i).filename,'_eeg.set');
        bidsID = x{1,1};

        toSkip = any(contains(bidsIDToSkip, bidsID));
        if isempty(bidsIDToSkip) || ~toSkip
            % Get subject ID and create new entry of struct
            subj = STUDY.datasetinfo(i).subject;
            features(end+1).Subject = subj;
    
            if contains('Power', featureLbls)
                load(fullfile(power_path,[bidsID '_power.mat']), 'power');
                features(end).Power = power;
            end
    
            if contains('APF', featureLbls)
                load(fullfile(apf_path,[bidsID '_peakfrequency.mat']), 'peakfrequency');
    
                % Get peak frecuency measures
                if ~isempty(peakfrequency.localmax)
                    features(end).Max = peakfrequency.localmax;
                else
                    %apf(end) = [];
                    %continue
                    features(end).Max = NaN;
                end
                if ~isempty(peakfrequency.cog)
                    features(end).Cog = peakfrequency.cog;
                else
                    features(end).Cog = NaN;
                end
            end
    
            Connectivity = struct();
            if contains('Connectivity', featureLbls)            
                for iConnMeas = 1: length(connMeas)
                    meas = connMeas{iConnMeas};
                    for iBand=1:length(freqBands)
                        fBand = freqBands{iBand};
                        
                        % Load connectivity matrices from the pain group
                        try
                            load(fullfile(connectivity_path,[bidsID '_' meas '_' fBand '.mat']), 'connMatrix');
                        catch
                            warning(['cannot load data from ' fullfile(connectivity_path,[bidsID '_' meas '_' fBand '.mat'])])
                            continue
                        end
                        Connectivity.(meas).(fBand) = connMatrix;
                    end
                end
            end
            if isempty(fieldnames(Connectivity))
                features(end).Connectivity = NaN;
            else
                features(end).Connectivity = Connectivity;
            end
    
            Graph = struct();
            if contains('Graph', featureLbls)
                for iConnMeas = 1: length(connMeas)
                    meas = connMeas{iConnMeas};
                    for iBand=1:length(freqBands)
                        fBand = freqBands{iBand};
                        
                        % Load connectivity matrices from the pain group
                        try
                            load(fullfile(graph_path,[bidsID '_graph_' meas '_' fBand '.mat']), 'graph_measures');
                        catch
                            warning(['cannot load data from ' fullfile(graph_path,[bidsID '_graph_' meas '_' fBand '.mat'])])
                            continue
                        end
                        Graph.(meas).(fBand) = graph_measures;
                    end
                end
            end
            if isempty(fieldnames(Graph))
                features(end).Graph = NaN;
            else
                features(end).Graph = Graph;
            end

            Intensity = struct();
            if contains('Intensity', featureLbls)

                % get subj rows
                p = pi(strcmp(pi.participant_id, subj),:);
                % get session rows
                p = p(p.session_id == STUDY.datasetinfo(i).session,:);

                % Assign PLPNRS if there is one matching value
                if height(p) == 1
                    features(end).PainIntensity = p.PLPNRS;
                else
                    features(end).PainIntensity = NaN;
                end

            end
    
            % Metadata is always included, regardless featuresLbls
            if randomizeSubjects
                % Don't get pain and amp data from dataset
                if ismember(subj, IC_subjs)
                    features(end).Amp = 0;
                    features(end).Pain = 0;
                elseif ismember(subj, NoPP_subjs)
                    features(end).Amp = 1;
                    features(end).Pain = 0;
                else % must be in PP_subjs
                    features(end).Amp = 1;
                    features(end).Pain = 1;
                end
            else
                % Get pain and amp data from dataset
                features(end).Amp = STUDY.datasetinfo(i).Amputee;
                features(end).Pain = STUDY.datasetinfo(i).Pain;   
            end
            % Sex and age can follow subject ID
            features(end).Sex = STUDY.datasetinfo(i).Sex;
            features(end).Age = STUDY.datasetinfo(i).Age;
        end
    end
end

features(1) = []; % remove first empty entry

if toAverage
    % Compute the average of each feature per subject
    finalFeatures = struct();
    uniqueSubjects = unique({features.Subject});
    for iSubj = 1:length(uniqueSubjects)
        subj = uniqueSubjects(iSubj);
        subj = subj{1};
        idx = find(strcmp({features.Subject}, subj), 1);
        id1 = idx(1);

        % General data
        finalFeatures(iSubj).Subject = subj;
        finalFeatures(iSubj).Amp = features(id1).Amp;
        finalFeatures(iSubj).Pain = features(id1).Pain;
        finalFeatures(iSubj).Sex = features(id1).Sex;
        finalFeatures(iSubj).Age = features(id1).Age;

        % Features
        if contains('Power', featureLbls)
            pwrs = features(idx).Power;
            pwr = pwrs(1);
            pwr.powspctrm = 0;
            for iPwr = 1:length(pwrs)
                pwr.powspctrm = pwr.powspctrm + pwrs(iPwr).powspctrm;
            end
            pwr.powspctrm = pwr.powspctrm/length(pwrs);
            finalFeatures(iSubj).Power = pwr;
        end
        
        if contains('APF', featureLbls)
            maxs = [features(idx).Max];
            cogs = [features(idx).Cog];
            finalFeatures(iSubj).Max = mean(maxs);
            finalFeatures(iSubj).Cog = mean(cogs);
        end

        if contains('Connectivity', featureLbls)           
            avgConnectivity = struct();
            for iConnMeas = 1: length(connMeas)
                meas = connMeas{iConnMeas};
                for iBand=1:length(freqBands)
                    fBand = freqBands{iBand};
                    
                    mx = 0;
                    for i = idx
                        mx = mx + features(i).Connectivity.(meas).(fBand);
                    end
                    mx = mx/length(idx);
                    avgConnectivity.(meas).(fBand) = mx;
                end
            end
            finalFeatures(iSubj).Connectivity = avgConnectivity;
        end
        
        if contains('Graph', featureLbls)  
            graphFeatures = {'threshold', 'degree', 'cc', 'gcc', 'geff', 'smallworldness'};
            avgGraph = struct();
            for iConnMeas = 1: length(connMeas)
                meas = connMeas{iConnMeas};
                for iBand=1:length(freqBands)
                    fBand = freqBands{iBand};
                    for iG = 1:length(graphFeatures)
                        graphFeature = graphFeatures{iG};
                        gph = 0;
                        for i = idx
                            gph = gph + features(i).Graph.(meas).(fBand).(graphFeature);
                        end
                        gph = gph/length(idx);
                        avgGraph.(meas).(fBand).(graphFeature) = gph;
                    end
                end
            end
            finalFeatures(iSubj).Graph = avgGraph;
        end
    end
else
    finalFeatures = features;
end

% Convert variables and create table
features_tbl = struct();
if contains('Power', featureLbls)
    features_tbl.Power = {finalFeatures.Power}';
end
if contains('APF', featureLbls)
    features_tbl.Max = [finalFeatures.Max]';
    features_tbl.Cog = [finalFeatures.Cog]';
end
if contains('Connectivity', featureLbls)
    features_tbl.Connectivity = {finalFeatures.Connectivity}';
end
if contains('Graph', featureLbls)
    features_tbl.Graph = {finalFeatures.Graph}';
end
if contains('Intensity', featureLbls)
    features_tbl.PainIntensity = [finalFeatures.PainIntensity]';
end
features_tbl.Pain = categorical([finalFeatures.Pain])';
features_tbl.Amp = categorical([finalFeatures.Amp])';
features_tbl.Age = zscore([finalFeatures.Age]');
features_tbl.Sex = categorical({finalFeatures.Sex})';
features_tbl.Subject = categorical({finalFeatures.Subject})';
features_tbl = struct2table(features_tbl);