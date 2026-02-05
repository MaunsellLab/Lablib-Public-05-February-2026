function bootResults = boot(entry, reps, trialResp)

global cValues;

for c = 1:entry.conts;
    cValues(c) = contrastFromIndex(c, entry.conts, ...
                entry.contrastFactor, entry.overContrast);
end

bootResults = bootstrp(reps, 'fitOneBoot', trialResp);
return

