function explained = twoVarianceExplained(entry, yObs, coef, funcName)

residual = 0.0;
yPred = zeros(2, entry.conts);                    % predicted y values
for (a = 1:2)
	for index = 1:entry.conts                     
        c = contrastFromIndex(index, entry.conts, entry.contrastFactor,...
                entry.overContrast);
        yPred(a, index) = eval([funcName '(c, a, coef)']);
        residual = residual + (yObs(a, index) - yPred(a, index))^2;
	end
end
varRemaining = residual / (entry.conts * 2 - 1);  % equate to variance (n - 1)
varObs = max(var(reshape(yObs, 1, 2 * entry.conts)), 0.0000001);
explained = 1.0 - varRemaining / varObs;
return

