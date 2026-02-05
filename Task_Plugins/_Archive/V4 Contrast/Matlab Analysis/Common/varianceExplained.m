function fraction = varianceExplained(entry, y, coef)

residual = (y(1) - coef(1))^2;      % start with residual at 0 contrast
for index = 2:entry.conts                 % add variance for other contrasts
    c = contrastFromIndex(index, entry.conts, entry.contrastFactor, ...
                entry.overContrast);
    predicted = coef(2) * c^coef(3) / (coef(4)^coef(3) + c^coef(3)) + coef(1);
    residual = residual + (y(index) - predicted)^2;
end
varObs = var(y);
varRemaining = residual / (entry.conts - 1);
if (varObs > 0)
    fraction = 1.0 - varRemaining / varObs;
else 
    if (residual > -Inf)
        fraction = 0.0;
    else
        fraction = 1.0;
    end
end
return

