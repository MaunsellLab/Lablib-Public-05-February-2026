function [summary] = loadFitSummary(summary, name, fitAll, fitBest, fitNull, ...
                fit2All, fit2Best, fit2Null, avgCorr, bestCorr, worstCorr, ...
                bestAttBoot, bestIgnBoot, bestDiffBoot)

index = 1;
if (length(summary) >= index)
    for index = 1:length(summary)
		if (strcmp(summary(index).name, name) == 1)
			break;
        else 
            if (index == length(summary))
                index = index + 1;
            end
        end
	end
end

summary(index).name = name;             % file name
summary(index).AllOri.Attend = fitAll(1,:);
summary(index).AllOri.Ignore = fitAll(2,:);
summary(index).AllOri.ContGain = fit2All(1,:);
summary(index).AllOri.ActGain = fit2All(2,:);
summary(index).AllOri.RespGain = fit2All(3,:);
summary(index).AllOri.Corr = avgCorr;

summary(index).BestOri.Attend = fitBest(1,:);
summary(index).BestOri.Ignore = fitBest(2,:);
summary(index).BestOri.ContGain = fit2Best(1,:);
summary(index).BestOri.ActGain = fit2Best(2,:);
summary(index).BestOri.RespGain = fit2Best(3,:);
summary(index).BestOri.Corr = bestCorr;

summary(index).NullOri.Attend = fitNull(1,:);
summary(index).NullOri.Ignore = fitNull(2,:);
summary(index).NullOri.ContGain = fit2Null(1,:);
summary(index).NullOri.ActGain = fit2Null(2,:);
summary(index).NullOri.RespGain = fit2Null(3,:);
summary(index).NullOri.Corr = worstCorr;

summary(index).BestOri.attBoot = bestAttBoot;
summary(index).BestOri.ignBoot = bestIgnBoot;
summary(index).BestOri.diffBoot = bestDiffBoot;
