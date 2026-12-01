function RunModelDiagnostics(stats, DV, mixedModel)

mdl = stats.model;

if mixedModel
    
% Check residuals
    res_lme = mdl.residuals;
    fitted_lme = fitted(mdl); 
    % Residuals vs fitted
    figure; scatter(fitted_lme, res_lme, 12, 'filled'); 
    xlabel('Fitted'); ylabel('Residuals'); title('LME: Residuals vs Fitted'); 
    hline = refline(0,0); hline.Color = [0 0 0];
    % Q-Q plot
    figure; qqplot(res_lme); title('LME residuals Q-Q');
    % Histogram
    figure; histogram(res_lme,20); title('LME residuals histogram'); xlabel('Residual');
    
% Check random effects
    re = mdl.randomEffects;
    % Histogram
    figure; histogram(re,10); title('Random intercepts distribution');
    % Q-Q plot
    figure; qqplot(re); title('Random intercepts Q-Q');

% Check R-squared
    Y = mdl.Variables.(DV);   % replace with actual DV column from lme.Variables
    yhat_marginal = predict(mdl, mdl.Variables, 'Conditional', false); % fixed-effects predictions
    yhat_conditional = predict(mdl, mdl.Variables, 'Conditional', true); % fixed+random
    
    varY = var(Y,1);
    R2_marginal = var(yhat_marginal) / varY;
    R2_conditional = var(yhat_conditional) / varY;
    
    fprintf('R2_marginal = %.3f, R2_conditional = %.3f\n', R2_marginal, R2_conditional);

% Check bootrstrap estimates
    figure; histogram(stats.PLP.bootEstimates,20); title('PLP Bootstrap estimate distribution'); xlabel('beta_{PLP}');
    figure; histogram(stats.Amp.bootEstimates,20); title('Amp Bootstrap estimate distribution'); xlabel('beta_{Amp}');

    % Check model fit statistics
    disp(mdl.ModelCriterion)

% Check collinearity and pairwise correlations of predictors
    X = designMatrix(mdl, 'fixed');
    X = X(:,2:end);
    R = corrcoef(X);
    VIF = diag(inv(R));
    figure;imagesc(R);colormap(sky);colorbar;clim([0,1]);title('Correlation matrix')
    xticks(1:length(VIF)); xticklabels(mdl.PredictorNames(1:end-1))
    yticks(1:length(VIF)); yticklabels(mdl.PredictorNames(1:end-1))
    table(VIF, 'RowNames', mdl.PredictorNames(1:end-1))

else
% Check residuals
    res_lm = mdl.Residuals.Standardized;
    fitted_lm = mdl.Fitted;
    % Residuals vs fitted
    figure; scatter(fitted_lm, res_lm, 12, 'filled');
    xlabel('Fitted'); ylabel('Standardized residuals'); title('LM: Residuals vs Fitted'); 
    refline(0,0);
    % Q-Q plot
    figure; qqplot(res_lm); title('LM residuals Q-Q');
    % Histogram
    figure; histogram(res_lm,20); title('LM residuals histogram'); xlabel('Residual');

% Check bootrstrap estimates
    figure; histogram(stats.PLP.bootEstimates,20); title('PLP Bootstrap estimate distribution'); xlabel('beta_{PLP}');
    figure; histogram(stats.Amp.bootEstimates,20); title('Amp Bootstrap estimate distribution'); xlabel('beta_{Amp}');

% Check R squared
    fprintf('R2_ordinary = %.3f, R2_adjusted = %.3f\n', mdl.Rsquared.Ordinary, mdl.Rsquared.Adjusted);

% Check model fit statistics
    disp(mdl.ModelCriterion)
    fprintf('LogLikelihood = %.3f', mdl.LogLikelihood);
% Check collinearity
    X_tbl = mdl.Variables(:, mdl.PredictorNames);
    varinf = mdl.VariableInfo(mdl.PredictorNames,:);
    
    % Build the matrix
    X = [];
    for i = 1:height(varinf)
        if varinf.IsCategorical(i)
            X = [X, double(table2array(X_tbl(:,i)))-1]; % convert to double
        else
            X = [X, table2array(X_tbl(:,i))]; % already double
        end
    end

    R = corrcoef(X);
    VIF = diag(inv(R));
    figure;imagesc(R);colormap(sky);colorbar; clim([0,1]); title('Correlation matrix')
    xticks(1:length(VIF)); xticklabels(mdl.PredictorNames)
    yticks(1:length(VIF)); yticklabels(mdl.PredictorNames)
    table(VIF, 'RowNames', mdl.PredictorNames)

end