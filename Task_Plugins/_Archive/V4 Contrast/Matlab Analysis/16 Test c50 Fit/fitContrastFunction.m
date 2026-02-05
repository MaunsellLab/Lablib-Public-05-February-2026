function [x, fval, flag] = fitContrastFunction(cValues, rValues, rSD)
% Fit a contrast function
% the parameters are M, Rmax, n, c50, g (not used here).

global obsX;
global obsY;
global obsYSD;

obsX = cValues;
obsY = rValues;
obsYSD = rSD;
vlb = [0 0 0.1 2 0];                % lower bounds
vub = [100 200 50 1000 0 ];         % upper bounds
% clear x0;
x0 = [min(obsY) max(obsY) 2.0 25.0 0];

opts = optimset('fmincon');
opts = optimset(opts, 'LargeScale', 'off', 'Display', 'off');
opts = optimset(opts, 'MaxFunEvals', 1000);
[x, fval, flag, output] = fmincon('contrastFunction', x0, ...
                    [], [], [], [], vlb, vub, [], opts);
return
