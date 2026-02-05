% %%% spikeHist Function %%%

 function spikeHistTone(dParams, file, trials)

% Example:
% clear all; clc;
% load '/Users/Shared/Data/Matlab/0/MatFiles/2017-07-07.mat'
% dParams.plotLayout = {8,8};
%     dParams.figure = figure('Name','Spike rate','NumberTitle','Off'); screenSize = get(groot, 'screenSize');
%     set(dParams.figure,'Position', [20, 20, 1000, 800]);set(gcf,'color','w')



nTrials = size(trials,2);
reset=NaN(1,nTrials);
for inT=1:nTrials
    if isempty(trials(inT).trialEnd)==1
       trials(inT).trialEnd =NaN;
   end
     
    if isfield(trials(inT),'reset') & isnan(trials(inT).reset)==0
       reset(inT) = 0;
    end
end

resetIndices = find(reset == 0,1,'last');           % most recent reset trial
trialEndAll =NaN(length(trials),1);
for t = 1:length(trials)
    trialEndAll(t) = trials(t).trialEnd(1);
end
correctIndices = find(trialEndAll == 0);  % correct trials
if ~isempty(resetIndices)
  % correctIndices = correctIndices(correctIndices>resetIndices & correctIndices<=length(trials));
  correctIndices = correctIndices(correctIndices>resetIndices);
end

%subplot axis handles
axisHandle(1) = subplot('Position',[0.1, 0.7, 0.3, 0.2]); % for fixOn raster
axisHandle(2) = subplot('Position',[0.1, 0.12, 0.3, 0.48]); % for fixOn PSTH

axisHandle(3) = subplot('Position',[0.5, 0.7, 0.45, 0.2]); % for TonOn raster
axisHandle(4) = subplot('Position',[0.5, 0.12, 0.45, 0.48]); % for ToneOn PSTH
    
if isempty(correctIndices)  == 1
    for i=1:length(axisHandle)
        cla(axisHandle(i));
        %To do: refreshing of titles/texts 
    end
    
     return;
end;

% Trial description
trialStructs = [trials(correctIndices).trial];
if isfield(trialStructs, 'toneDuration')
    correctToneDuration = [trialStructs(:).toneDuration];       % position on correct trials
else
    correctToneDuration = NaN;
end
if isfield(trialStructs, 'toneIntensity')
   correctToneIntensity = [trialStructs(:).toneIntensity];                 % polarDegree on correct trials
else
   correctToneIntensity = NaN;
end


% Event timeStamps
if isfield(trials, 'fixOn')
   correctFixOn = [trials(correctIndices).fixOn];
end
if isfield(trials, 'toneOn')
   correctToneOn = [trials(correctIndices).toneOn];
end

if isfield(trials, 'juiceOn')
   correctjuiceOn = [trials(correctIndices).juiceOn];
end
if isfield(trials, 'spike0')
    correctSpike0 = cell(length(correctIndices),1);
    for iCI=1:length(correctIndices)
        correctSpike0{iCI,1} = trials(correctIndices(iCI)).spike0;
    end
    correctSpike0(cellfun(@isempty,correctSpike0))={NaN};
else
    correctSpike0 = {[]};
end


%%% spike count histogram: refernce events are 'toneOn' and 'fixOn'
  xMin = -200; xMax = 1000;%max(correctGoalDurMS) + min(correctDelayMS)-100;
  xMinF = -100; xMaxF = 300;%max(correctGoalDurMS) + min(correctDelayMS)-100;
  sigma=20;
  meanSCToneOn = zeros(1,1);

  if ~cellfun(@isempty,correctSpike0)
     spikeTS = correctSpike0; else spikeTS={[]};
  end
   
  %fix-On resonse
  [edgeFixOn, meanCountFixOn] = spikePSTH(correctFixOn, spikeTS, 'bin',dParams.spikeBins, 'xMin',xMinF, 'xMax',xMaxF, 'sigma',sigma);  % w.r.t. FixOn
  psth.meanCountFixOn = meanCountFixOn*(1000/dParams.spikeBins); %in Hz

  %tone-On resonse
  [edge, meanCountTone] = spikePSTH(correctToneOn, spikeTS, 'bin',dParams.spikeBins, 'xMin',xMin, 'xMax',xMax, 'sigma',sigma);  % w.r.t. ToneOn
  psth.meanCountTone= meanCountTone*(1000/dParams.spikeBins); %in Hz;

  clear meanCount*;
  
  yLimMax = max([1, max(psth.meanCountFixOn), max(psth.meanCountTone) ]);

%FixOn raster plot
  spikeRaster(correctFixOn, spikeTS, 'xMin',xMinF, 'xMax',xMaxF, 'axis_handle',axisHandle(1));
  title(axisHandle(1), 'Fix On','Position',[20, 0],'FontSize', 14,'Color','k')
  refreshdata(axisHandle(1));
  ylabel(axisHandle(1),'Trial#','FontSize',14);
  
%FixOn PSTH plot
  bar(axisHandle(2),edgeFixOn, psth.meanCountFixOn,'histc');hold(axisHandle(2), 'on'); 
  h = findobj(axisHandle(2),'Type','patch');
  set(h,'FaceColor',[.4 .6 .75],'EdgeColor','none');%[0 .2 .6]);
  plot(axisHandle(2), [0 0], [0 1.2*yLimMax], 'k');                         %FixOn
  set(axisHandle(2),'color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[xMinF xMaxF],'ylim',[0 1.5*yLimMax],'xtick',[0:200:xMaxF],'FontSize',14);
  hold(axisHandle(2), 'off'); box(axisHandle(2), 'off'); refreshdata(axisHandle(2));
  xlabel(axisHandle(2),'Time (ms)','FontSize',14);
  ylabel(axisHandle(2),'Spikes/ s','FontSize',14);

%ToneOn raster plot
  spikeRaster(correctToneOn, spikeTS, 'xMin',xMin, 'xMax',xMax, 'axis_handle',axisHandle(3));
  title(axisHandle(3), {strcat('Tone On (Intensity = ', num2str(correctToneIntensity(end)), 'au)')},'Position',[20, 0],'FontSize', 14,'Color',[0 .6 0])
  refreshdata(axisHandle(3));
  ylabel(axisHandle(3),'Trial#','FontSize',14);
    
  
%ToneOn response plot
    bar(axisHandle(4),edge, psth.meanCountTone,'histc');
    box(axisHandle(4), 'off'); hold(axisHandle(4), 'on');
    h = findobj(axisHandle(4),'Type','patch');
    set(h,'FaceColor',[.4 .6 .75],'EdgeColor','none');%[0 .2 .6]);
    plot(axisHandle(4), [0 0], [0 1.2*yLimMax], 'r');                         %ToneOn
    plot(axisHandle(4), [1 1]*nanmean(correctToneDuration), [0 1.2*yLimMax], ':r'); %ToneOff
    set(axisHandle(4),'color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[xMin xMax],'ylim',[0 1.5*yLimMax],'xtick',[0:200:xMax],'FontSize',14);
    xlabel(axisHandle(4),'Time (ms)','FontSize',14);
    ylabel(axisHandle(4),'Spikes/ s','FontSize',14);
    hold(axisHandle(4), 'off'); box(axisHandle(4), 'off'); refreshdata(axisHandle(4));
  


 
    %mean spike counts: for polar plot
    if ~isfield(dParams,'spikeLatency')
       dParams.spikeLatency = 20;
    end

end


