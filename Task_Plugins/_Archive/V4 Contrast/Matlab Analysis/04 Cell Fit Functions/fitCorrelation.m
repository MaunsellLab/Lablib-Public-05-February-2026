function fitCorr = fitCorrelation(entry, y, coef)

values = zeros(entry.conts, 2);
for index = 1:entry.conts                 % create a response and fit matrix
    c = contrastFromIndex(index, entry.conts, entry.contrastFactor, ...
                entry.overContrast);
    values(index, 1) = coef(2) * c^coef(3) / (coef(4)^coef(3) + c^coef(3)) + coef(1);
    values(index, 2) = y(index);
end
correlation = corr(values);
fitCorr = correlation(1, 2);
return

