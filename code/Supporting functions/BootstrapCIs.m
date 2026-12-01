function bootCI = BootstrapCIs(T, modelFormula, nBoot)

% Check model formula for random effects
if contains(modelFormula, '(1|Subject)')
    mixedModel = true; 
else
    mixedModel = false;
end

% Get subject IDs for each group
subs_IC         = unique(T.Subject(T.Amp=="0"));
subs_AmpNoPLP   = unique(T.Subject(T.Amp=="1" & T.Pain=="0"));
subs_AmpPLP     = unique(T.Subject(T.Pain=="1"));

bootCoef = zeros(nBoot, 4);
for b = 1:nBoot
    % Ensure bootstrap has subjects from all groups
    bootSubs_IC        = randsample(subs_IC, numel(subs_IC), true);
    bootSubs_AmpNoPLP  = randsample(subs_AmpNoPLP, numel(subs_AmpNoPLP), true);
    bootSubs_AmpPLP    = randsample(subs_AmpPLP, numel(subs_AmpPLP), true);
    bootSubs = [bootSubs_IC; bootSubs_AmpNoPLP; bootSubs_AmpPLP];

    % Recreate table with bootstrapped subjects
    idx = [];
    for i = 1:length(bootSubs)
        idx = [idx, find(T.Subject == bootSubs(i))'];
    end
    Tboot = T(idx, :);

    % Refit model
    if mixedModel
        mdlboot = fitlme(Tboot, modelFormula);
        coefs = fixedEffects(mdlboot);
        iPain = find(contains(mdlboot.CoefficientNames, 'Pain'));
        iAmp = find(contains(mdlboot.CoefficientNames, 'Amp'));
        iAge = find(contains(mdlboot.CoefficientNames, 'Age'));
        iSex = find(contains(mdlboot.CoefficientNames, 'Sex'));
    else
        mdlboot = fitlm(Tboot, modelFormula);
        coefs = mdlboot.Coefficients.Estimate;
        iPain = find(contains(mdlboot.CoefficientNames, 'Pain'));
        iAmp = find(contains(mdlboot.CoefficientNames, 'Amp'));
        iAge = find(contains(mdlboot.CoefficientNames, 'Age'));
        iSex = find(contains(mdlboot.CoefficientNames, 'Sex'));
    end

    % Extract relevant coefficient
    bootCoef(b,:) = coefs([iPain, iAmp, iAge, iSex]);
    
end

% Compute percentile CIs for each coeficient
bootCI = struct();
bootCI.PLP.estimates = bootCoef(:,1);
bootCI.PLP.CI = quantile(bootCoef(:,1), [0.025 0.975]);
bootCI.Amp.estimates = bootCoef(:,2);
bootCI.Amp.CI = quantile(bootCoef(:,2), [0.025 0.975]);
bootCI.Age.estimates = bootCoef(:,3);
bootCI.Age.CI = quantile(bootCoef(:,3), [0.025 0.975]);
bootCI.Sex.estimates = bootCoef(:,4);
bootCI.Sex.CI = quantile(bootCoef(:,4), [0.025 0.975]);

% bootCI = [];
% for i = 1:2
%     bootCI = [bootCI; quantile(bootCoef(:,i), [0.025 0.975])];
% end

end