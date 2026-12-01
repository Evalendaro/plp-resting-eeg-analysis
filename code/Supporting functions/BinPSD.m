function psd_down = BinPSD(psd, binSize)
% Bin power and frequencies to reduce freq resolution

    F = length(psd.freq);
    newF = floor(F/binSize);
    
    % Example for a single subject/channel 2D matrix pow(chan, freq):
    pow_down = zeros(size(psd.powspctrm,1), newF);
    freq_down = zeros(1,newF);
    
    for b = 1:newF
        idx = (b-1)*binSize + (1:binSize);
        pow_down(:,b) = mean(psd.powspctrm(:,idx), 2);       % mean across freq bins
        freq_down(b)    = mean(psd.freq(idx));
    end

    psd_down = psd;
    psd_down.powspctrm = pow_down;
    psd_down.freq = freq_down;