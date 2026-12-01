%% Estimate effect size for linear regression 

% definition of effect size for multiple regression f^2 = R^2/(1-R^2)
% ref: https://en.wikipedia.org/wiki/Effect_size

% input R2 from analysis
R2 = 0.236;

f2 = R2/(1-R2)
d = sqrt(4*f2)

%%
% Input: effect size from G*Power
stat_power = .95; % statistical power used i G*Power estimation
f2 = 0.297;   % effect size

% point-biserial correlation from d: r^2 ~= d^2 / (d^2 + 4)
% ref: Borenstein, Michael, Larry V Hedges, JPT Higgins, and Hannah R Rothstein. 2009. "Converting Among Effect Sizes." Introduction to Meta-Analysis, 45–49. 
% --> f^2 = d^2/4

% Convert f^2 to approximate Cohen's d
d = sqrt(4*f2);

% Display
fprintf('\nG*Power provided f^2 = %.3f for 1-beta = %.2f\n', f2, stat_power);
fprintf('Approx cohen d ~ %.3f\n', d);