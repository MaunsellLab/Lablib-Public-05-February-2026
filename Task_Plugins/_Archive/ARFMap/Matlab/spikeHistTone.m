% %%% spikeHist Function %%%

 function spikeHistTone(dParams, file, trials)

% Example:
% clear all; clc;
% load '/Users/Shared/Data/ARFMap/2547139899/MatFiles/2018-07-18.mat'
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
axisHandle(1) = subplot('Position',[0.1, 0.7, 0.10, 0.25]); % for fixOn raster
axisHandle(2) = subplot('Position',[0.1, 0.12, 0.10, 0.45]); % for fixOn PSTH

axisHandle(3) = subplot('Position',[0.24, 0.7, 0.2, 0.25]); % for TonOn raster
axisHandle(4) = subplot('Position',[0.24, 0.12, 0.2, 0.45]); % for ToneOn PSTH

axisHandle(5) = subplot('Position',[0.51, 0.7, 0.2, 0.25]); % for TonOn raster
axisHandle(6) = subplot('Position',[0.51, 0.12, 0.2, 0.45]); % for ToneOn PSTH

axisHandle(7) = subplot('Position',[0.78, 0.7, 0.2, 0.25]); % for TonOn raster
axisHandle(8) = subplot('Position',[0.78, 0.12, 0.2, 0.45]); % for ToneOn PSTH
    
if isempty(correctIndices)  == 1
    for i=1:length(axisHandle)
        cla(axisHandle(i));
        %To do: refreshing of titles/texts 
    end
    
     return;
end;

% Trial description
if isfield(trials, 'trial')
   trialStructs = [trials(correctIndices).trial];
else
   trialStructs = NaN;
end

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

if isfield(trials, 'pulseTrainData')
   LD = [trials(correctIndices).pulseTrainData];
   if isstruct(LD)
   laserDurationMS = LD.durationMS;
   else
    laserDurationMS = NaN;
   end
else
    laserDurationMS = NaN;
end

% if isfield(trialStructs, 'stimTrial')
% correctStimTrial = [trialStructs(:).stimTrial];       % position on correct trials
% else
% correctStimTrial = NaN;
% end
% 
% if isfield(trialStructs, 'toneTrial')
% correctToneTrial = [trialStructs(:).toneTrial];       % position on correct trials
% else
% correctToneTrial = NaN;
% end

% Event timeStamps
if isfield(trials, 'fixOn')
   correctFixOn = [trials(correctIndices).fixOn];
else
   correctFixOn =NaN; 
end

if isfield(trials, 'toneOn')
   correctToneOn = [trials(correctIndices).toneOn];
else
   correctToneOn = NaN; 
end
if isfield(trials, 'laserOn')
   correctLaserOn = [trials(correctIndices).laserOn];
else
   correctLaserOn = NaN; 
end
if isfield(trials, 'toneAloneOn')
    ind.toneAlone = find(~cellfun( @isempty, {trials(correctIndices).toneAloneOn} ));
   correctToneAloneOn = [trials(correctIndices).toneAloneOn];
else
    correctToneAloneOn = NaN;
    ind.toneAlone=[];
end
if isfield(trials, 'laserAloneOn')
   ind.laserAlone = find(~cellfun( @isempty, {trials(correctIndices).laserAloneOn} ));
   correctLaserAloneOn = [trials(correctIndices).laserAloneOn];
else
    correctLaserAloneOn = NaN;
    ind.laserAlone =[];
end
if isfield(trials, 'toneLaserOn')
    ind.toneLaser = find(~cellfun( @isempty, {trials(correctIndices).toneLaserOn} ));
   correctToneLaserOn = [trials(correctIndices).toneLaserOn];
else
    correctToneLaserOn = NaN;
    ind.toneLaser=[];
end

% if isfield(trials, 'juiceOn')
%    correctjuiceOn = [trials(correctIndices).juiceOn];
% end

if isfield(trials, 'spike0')
    correctSpike0 = cell(length(correctIndices),1);
    for iCI=1:length(correctIndices)
        correctSpike0{iCI,1} = trials(correctIndices(iCI)).spike0;
    end
    correctSpike0(cellfun(@isempty,correctSpike0))={NaN};
else
    correctSpike0 = {[]};
end

% trial type: Tone alone, Laser alone, Tone+Laser
% stimTrialT=NaN(size(correctIndices));
% toneTrialT=NaN(size(correctIndices));

% stimTrialT =  correctStimTrial;%(correctIndices);
% toneTrialT =  correctToneTrial;%(correctIndices);

% Sorting toneOn events w.r.t. trial types
% toneOn = correctToneOn(stimTrialT==0 & toneTrialT==1);
% laserOn = correctToneOn(stimTrialT==1 & toneTrialT==0);
% toneLaserOn = correctToneOn(stimTrialT==1 & toneTrialT==1);

%%% spike count histogram: refernce events are 'toneOn' and 'fixOn'
  xMin = -400; xMax = 1500;%max(correctGoalDurMS) + min(correctDelayMS)-100;
  xMinF = -100; xMaxF = 300;%max(correctGoalDurMS) + min(correctDelayMS)-100;
  sigma=20;
  meanSCToneOn = zeros(1,1);

  if ~cellfun(@isempty,correctSpike0)
     spikeTS = correctSpike0; else spikeTS={[]};
  end
   
  %fix-On resonse
  [edgeFixOn, meanCountFixOn] = spikePSTH(correctFixOn, spikeTS, 'bin',dParams.spikeBins, 'xMin',xMinF, 'xMax',xMaxF, 'sigma',sigma);  % w.r.t. FixOn
  psth.meanCountFixOn = meanCountFixOn*(1000/dParams.spikeBins); %in Hz

  
    %tone-On resonse: tone alone
    [edge, meanCountTone] = spikePSTH(correctToneAloneOn, spikeTS(ind.toneAlone), 'bin',dParams.spikeBins, 'xMin',xMin, 'xMax',xMax, 'sigma',sigma);  % w.r.t. ToneOn
    psth.meanCountTone= meanCountTone*(1000/dParams.spikeBins); %in Hz;
  
%     if ~isempty(ind.laserAlone)
    %laser-On resonse: laser alone
    [~, meanCountLaser] = spikePSTH(correctLaserAloneOn, spikeTS(ind.laserAlone), 'bin',dParams.spikeBins, 'xMin',xMin, 'xMax',xMax, 'sigma',sigma);  % w.r.t. ToneOn
    psth.meanCountLaser= meanCountLaser*(1000/dParams.spikeBins); %in Hz;
%     else
%     psth.meanCountLaser =NaN;
%     end
    %tone-On resonse: tone+laser
    [~, meanCountToneLaser] = spikePSTH(correctToneLaserOn, spikeTS(ind.toneLaser), 'bin',dParams.spikeBins, 'xMin',xMin, 'xMax',xMax, 'sigma',sigma);  % w.r.t. ToneOn
    psth.meanCountToneLaser= meanCountToneLaser*(1000/dParams.spikeBins); %in Hz;
    clear meanCount*;
 
  
  yLimMax = max([1, max(psth.meanCountFixOn), max(psth.meanCountTone), max(psth.meanCountLaser), max(psth.meanCountToneLaser) ]);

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
  spikeRaster(correctToneAloneOn, spikeTS(ind.toneAlone), 'xMin',xMin, 'xMax',xMax, 'axis_handle',axisHandle(3));
  title(axisHandle(3), {strcat('Tone On (Intensity = ', num2str(correctToneIntensity(end)), 'au)')},'Position',[400, 0],'FontSize', 14,'Color',[0 .6 0])
  refreshdata(axisHandle(3));
  ylabel(axisHandle(3),'Trial#','FontSize',14);
    
%ToneOn response plot
    bar(axisHandle(4),edge, psth.meanCountTone,'histc');
    box(axisHandle(4), 'off'); hold(axisHandle(4), 'on');
    h = findobj(axisHandle(4),'Type','patch');
    set(h,'FaceColor',[.4 .6 .4],'EdgeColor','none');%[0 .2 .6]);
    plot(axisHandle(4), [0 0], [0 1.2*yLimMax], 'color',[0 .6 0]);                         %ToneOn
    plot(axisHandle(4), [1 1]*nanmean(correctToneDuration), [0 1.2*yLimMax], 'color',[0 .6 0]); %ToneOff
    set(axisHandle(4),'color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[xMin xMax],'ylim',[0 1.5*yLimMax],'xtick',[-200:200:xMax],'FontSize',14);
    xlabel(axisHandle(4),'Time (ms)','FontSize',14);
    ylabel(axisHandle(4),'Spikes/ s','FontSize',14);
    hold(axisHandle(4), 'off'); box(axisHandle(4), 'off'); refreshdata(axisHandle(4));
  
%LaserOn raster plot
  spikeRaster(correctLaserAloneOn, spikeTS(ind.laserAlone), 'xMin',xMin, 'xMax',xMax, 'axis_handle',axisHandle(5));
  title(axisHandle(5), {'Laser On'},'Position',[100, 0],'FontSize', 14,'Color',[0 0 .6])
  refreshdata(axisHandle(5));
  ylabel(axisHandle(5),'Trial#','FontSize',14);
    
%LaserOn response plot
    bar(axisHandle(6),edge, psth.meanCountLaser,'histc');
    box(axisHandle(6), 'off'); hold(axisHandle(6), 'on');
    h = findobj(axisHandle(6),'Type','patch');
    set(h,'FaceColor',[.4 .4 .8],'EdgeColor','none');%[0 .2 .6]);
    plot(axisHandle(6), [0 0], [0 1.2*yLimMax], 'color',[0 0 .6]);                         %LaserOn
    plot(axisHandle(6), [1 1]*nanmean(laserDurationMS), [0 1.2*yLimMax], 'color',[0 0 .6]); %LaserOff
    set(axisHandle(6),'color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[xMin xMax],'ylim',[0 1.5*yLimMax],'xtick',[-200:200:xMax],'FontSize',14);
    xlabel(axisHandle(6),'Time (ms)','FontSize',14);
    ylabel(axisHandle(6),'Spikes/ s','FontSize',14);
    hold(axisHandle(6), 'off'); box(axisHandle(6), 'off'); refreshdata(axisHandle(6));

%Tone+LaserOn raster plot
  spikeRaster(correctToneLaserOn, spikeTS(ind.toneLaser), 'xMin',xMin, 'xMax',xMax, 'axis_handle',axisHandle(7));
  title(axisHandle(7), {strcat('Tone+Laser On (Intensity = ', num2str(correctToneIntensity(end)), 'au)')},'Position',[500, 0],'FontSize', 14,'Color',[0 .6 .6])
  refreshdata(axisHandle(7));
  ylabel(axisHandle(7),'Trial#','FontSize',14);
    
%Tone+LaseOn response plot
    bar(axisHandle(8),edge, psth.meanCountToneLaser,'histc');
    box(axisHandle(8), 'off'); hold(axisHandle(8), 'on');
    h = findobj(axisHandle(8),'Type','patch');
    set(h,'FaceColor',[.4 .8 .8],'EdgeColor','none');%[0 .2 .6]);
    plot(axisHandle(8), [0 0], [0 1.2*yLimMax], 'color',[0 .6 .6]);                         %Tone+LaserOn
    plot(axisHandle(8), [1 1]*nanmean(correctToneDuration), [0 1.2*yLimMax], 'color',[0 .6 .6]); %Tone+LaserOff
    set(axisHandle(8),'color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[xMin xMax],'ylim',[0 1.5*yLimMax],'xtick',[-200:200:xMax],'FontSize',14);
    xlabel(axisHandle(8),'Time (ms)','FontSize',14);
    ylabel(axisHandle(8),'Spikes/ s','FontSize',14);
    hold(axisHandle(8), 'off'); box(axisHandle(8), 'off'); refreshdata(axisHandle(8));
 
 
    %mean spike counts: for polar plot
    if ~isfield(dParams,'spikeLatency')
       dParams.spikeLatency = 20;
    end
    
 end % function end

