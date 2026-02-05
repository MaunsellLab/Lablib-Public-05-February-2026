function [summaryRA] = loadFitSummaryRA(summaryRA, name, fitOri, fit2Ori)

index = 1;
if (length(summaryRA) >= index)
    for index = 1:length(summaryRA)
		if (strcmp(summaryRA(index).name, name) == 1)
			break;
        else 
            if (index == length(summaryRA))
                index = index + 1;
            end
        end
	end
end

summaryRA(index).name = name;             % file name
summaryRA(index).Ori.Attend = fitOri(1,:);
summaryRA(index).Ori.Ignore = fitOri(2,:);
summaryRA(index).Ori.ContGain = fit2Ori(1,:);
summaryRA(index).Ori.ActGain = fit2Ori(2,:);
summaryRA(index).Ori.RespGain = fit2Ori(3,:);