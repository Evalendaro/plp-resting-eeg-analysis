function stats = GetStats(tbl, modelFormula, nBoot, verbose)

% Check model formula for random effects
if contains(modelFormula, '(1|Subject)')
    mixedModel = true;
else
    mixedModel = false;
end

% Fit LME
if mixedModel
    mdl = fitlme(tbl, modelFormula);
    % Get coefficient estimates, pValues and CIs
    coef = mdl.Coefficients;
    cis = [coef.Lower, coef.Upper];
    iPLP = find(contains(coef.Name, 'Pain'));
    iAmp = find(contains(coef.Name, 'Amp'));
    iAge = find(contains(coef.Name, 'Age'));
    iSex  = find(contains(coef.Name, 'Sex'));
else % Fit LM
    mdl = fitlm(tbl, modelFormula);
    % Get coefficients, pValues and CIs
    coef = mdl.Coefficients;
    cis = mdl.coefCI;
    iPLP = find(contains(mdl.CoefficientNames, 'Pain'));
    iAmp = find(contains(mdl.CoefficientNames, 'Amp'));
    iAge = find(contains(mdl.CoefficientNames, 'Age'));
    iSex = find(contains(mdl.CoefficientNames, 'Sex'));
end
stats.model = mdl;

stats.PLP.beta = coef.Estimate(iPLP);
stats.PLP.p = coef.pValue(iPLP);
stats.PLP.CI = cis(iPLP,:);

stats.Amp.beta = coef.Estimate(iAmp);
stats.Amp.p = coef.pValue(iAmp);
stats.Amp.CI = cis(iAmp,:);

stats.Age.beta = coef.Estimate(iAge);
stats.Age.p = coef.pValue(iAge);
stats.Age.CI = cis(iAge,:);

stats.Sex.beta = coef.Estimate(iSex);
stats.Sex.p = coef.pValue(iSex);
stats.Sex.CI = cis(iSex,:);

if nBoot > 0
    % Get bootstrapped CIs
    bootCI = BootstrapCIs(tbl, modelFormula, nBoot);
    stats.PLP.bootCI = bootCI.PLP.CI;
    stats.PLP.bootEstimates = bootCI.PLP.estimates;
    stats.Amp.bootCI = bootCI.Amp.CI;
    stats.Amp.bootEstimates = bootCI.Amp.estimates;
    stats.Age.bootCI = bootCI.Age.CI;
    stats.Age.bootEstimates = bootCI.Age.estimates;
    stats.Sex.bootCI = bootCI.Sex.CI;
    stats.Sex.bootEstimates = bootCI.Sex.estimates;
end

if verbose
    % Print results
    if nBoot > 0
        fprintf(['\nPLP effect (AmpPLP - AmpNoPLP): β = %.3f, p = %.4f\n', ...
                 '                          CI = [%.3f, %.3f] \n', ...
                 '                      bootCI = [%.3f, %.3f] \n'],...
                 stats.PLP.beta, stats.PLP.p, stats.PLP.CI(1), stats.PLP.CI(2), ...
                 stats.PLP.bootCI(1), stats.PLP.bootCI(2));
        fprintf(['\nAmputation effect (AmpNoPLP - IC): β = %.3f, p = %.4f,\n', ...
                 '                           CI = [%.3f, %.3f] \n', ...
                 '                       bootCI = [%.3f, %.3f] \n'],...
                 stats.Amp.beta, stats.Amp.p, stats.Amp.CI(1), stats.Amp.CI(2), ...
                 stats.Amp.bootCI(1), stats.Amp.bootCI(2));
        fprintf(['\nAge effect                       : β = %.3f, p = %.4f,\n', ...
                 '                           CI = [%.3f, %.3f] \n', ...
                 '                       bootCI = [%.3f, %.3f] \n'],...
                 stats.Age.beta, stats.Age.p, stats.Age.CI(1), stats.Age.CI(2), ...
                 stats.Age.bootCI(1), stats.Age.bootCI(2));
        fprintf(['\nSex effect (M-F)                 : β = %.3f, p = %.4f,\n', ...
                 '                           CI = [%.3f, %.3f] \n', ...
                 '                       bootCI = [%.3f, %.3f] \n'],...
                 stats.Sex.beta, stats.Sex.p, stats.Sex.CI(1), stats.Sex.CI(2), ...
                 stats.Sex.bootCI(1), stats.Sex.bootCI(2));
    else
        fprintf(['\nPLP effect (AmpPLP - AmpNoPLP): β = %.3f, p = %.4f\n', ...
                 '                          CI = [%.3f, %.3f] \n'],...
                 stats.PLP.beta, stats.PLP.p, stats.PLP.CI(1), stats.PLP.CI(2));
        fprintf(['\nAmputation effect (AmpNoPLP - IC): β = %.3f, p = %.4f,\n', ...
                 '                           CI = [%.3f, %.3f] \n'],...
                 stats.Amp.beta, stats.Amp.p, stats.Amp.CI(1), stats.Amp.CI(2));
        fprintf(['\nAge                              : β = %.3f, p = %.4f,\n', ...
                 '                           CI = [%.3f, %.3f] \n'],...
                 stats.Age.beta, stats.Age.p, stats.Age.CI(1), stats.Age.CI(2));
        fprintf(['\nSex (M-F)                        : β = %.3f, p = %.4f,\n', ...
                 '                           CI = [%.3f, %.3f] \n'],...
                 stats.Age.beta, stats.Age.p, stats.Age.CI(1), stats.Age.CI(2));
    end
end