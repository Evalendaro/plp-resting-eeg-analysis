function ALLEEG = GetAndRenameCommonChannels(ALLEEG, commonChannels)
% Keep only the channels specificed by commonChannels
% Rename channels that erronously ALL CAPS in the EEG struct to avoid
% future problems when the pipeline calls load_preprocessed_data

ALLEEG = pop_select( ALLEEG, 'channel', commonChannels);

for i = 1:length(ALLEEG)
    for j = 1:length(commonChannels)
        k = strcmpi({ALLEEG(i).chanlocs.labels}, commonChannels{j});
        if sum(k) == 1
            ALLEEG(i).chanlocs(k).labels = commonChannels{j};
        end
    end
end
