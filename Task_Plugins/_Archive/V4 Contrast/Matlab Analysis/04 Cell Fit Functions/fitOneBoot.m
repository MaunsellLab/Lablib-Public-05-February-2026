function x = fitOneBoot(rates)
% Fit a contrast response function
% the entries in x are are M, Rmax, n, c50, g (not used here).

global cValues;

x = fitOneState(cValues, mean(rates), std(rates));
return;
