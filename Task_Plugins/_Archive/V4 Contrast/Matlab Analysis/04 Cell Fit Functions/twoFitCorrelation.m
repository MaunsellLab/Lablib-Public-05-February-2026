function fitCorr = twoFitCorrelation(entry, yObs, coef, funcName)

values = zeros(2 * entry.conts, 2);                    % predicted y values
for (a = 1:2)
	for index = 1:entry.conts                     
        c = contrastFromIndex(index, entry.conts, entry.contrastFactor,...
                entry.overContrast);
        values(index + (a - 1) * entry.conts, 1) = eval([funcName '(c, a, coef)']);
        values(index + (a - 1) * entry.conts, 2) = yObs(a, index);
	end
end
correlation = corr(values);
fitCorr = correlation(1, 2);
return

