function x = fitTwoStates(cValues, rValues, rSD, fitname)
% Fit a contrast function
% the parameters are M, Rmax, n, c50, g, var, cor (not used here).

global obsX;
global obsY;
global obsYSD;

obsX = cValues;
obsY = rValues;
obsYSD = rSD;
vlb = [0 0 0.1 2 0.4];              % lower bounds
vub = [100 200 50 1000 2.5];         % upper bounds
x0 = [min(min(obsY)) max(max(obsY)) 2.0 25.0 1.0];

opts = optimset('fmincon');
opts = optimset(opts, 'LargeScale', 'off', 'Display', 'off');
opts = optimset(opts, 'MaxFunEvals', 1000);
[x, fval, flag, output] = fmincon(fitname, x0, ...
                    [], [], [], [], vlb, vub, [], opts);
return