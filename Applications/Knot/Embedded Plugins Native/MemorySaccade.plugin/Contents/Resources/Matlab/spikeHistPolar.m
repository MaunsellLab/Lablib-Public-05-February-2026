% %%% spikeHist Function %%%

 function spikeHistPolar(dParams, file, trials)

% Example:
% clear all; clc;
% load '/Users/Shared/Data/MemorySaccade/1520529579/MatFiles/2019-07-30.mat'
% dParams.plotLayout = {8,8};
%     dParams.figure = figure('Name','Spike rate','NumberTitle','Off'); screenSize = get(groot, 'screenSize');
%     set(dParams.figure,'Position', [20, 20, 1000, 800]);set(gcf,'color','w')

nTrials = size(trials,2);
reset=NaN(1,nTrials);
for inT=1:nTrials
    if ~isfield('trialEnd',trials(inT))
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
   %correctIndices = correctIndices(correctIndices>resetIndices & correctIndices<=length(trials));
    correctIndices = correctIndices(correctIndices>resetIndices );
end

%subplot axis handles
if ~isempty(correctIndices)
for j=1:length(length(correctIndices))
    if isfield(trials(correctIndices(j)),'blockStatus');
        if ~isempty(trials(correctIndices(j)).blockStatus)
            blkStr = trials(correctIndices(j)).blockStatus;
            if isfield(blkStr,'numPositions');
              numPositions = trials(correctIndices(j)).blockStatus.numPositions;
            end
            if isfield(blkStr,'polarDeg');
               polarDeg = trials(correctIndices(j)).blockStatus.polarDeg(1:numPositions);
            end
            break
        end
    end
end
end
if exist('numPositions', 'var')==0; numPositions=8;end
    
        
    height = 0.2; width = 0.2;
    rhoPos = (.9 - height)/2 ;
    if exist('polarDeg', 'var')==1;
       thetaPos = polarDeg*pi/180;
    else
       thetaPos = 0:2*pi/numPositions:(2*pi-2*pi/numPositions);
    end
    [x, y] = pol2cart(thetaPos, rhoPos); x = [x, 0]+rhoPos+.08; y = [y,0] +rhoPos+.05;
    axisHandle = zeros(1,numPositions+1);
    for plotIndx=1:numPositions+1
        axisHandle(plotIndx) = subplot('Position',[x(plotIndx), y(plotIndx), width, height]);
    end
    axisHandle(numPositions+2) = subplot('Position',[0.05, 0.85, 0.06, 0.15]); % for polar plot
    
if isempty(correctIndices)  == 1
    for i=1:length(axisHandle)
        cla(axisHandle(i));
        %To do: refreshing of titles/texts 
    end
    
     return;
end;
% Trial description
trialStructs = [trials(correctIndices).trial];
if isfield(trialStructs, 'positionIndex')
    correctPositionIndex = [trialStructs(:).positionIndex];       % position on correct trials
end
if isfield(trialStructs, 'polarDeg')
   correctPolarDeg = [trialStructs(:).polarDeg];                 % polarDegree on correct trials
end
if isfield(trialStructs, 'azimuthDeg')
   correctAzimuthDeg = [trialStructs(:).azimuthDeg];
end
if isfield(trialStructs, 'elevationDeg')
   correctElevationDeg = [trialStructs(:).elevationDeg];
end
if isfield(trialStructs, 'goalDurMS')
   correctGoalDurMS = [trialStructs(:).goalDurMS];
end
if isfield(trialStructs, 'delayMS')
   correctDelayMS = [trialStructs(:).delayMS];
end

% Event timeStamps
if isfield(trials, 'fixOn')
   correctFixOn = [trials(correctIndices).fixOn];
end
if isfield(trials, 'goalOn')
   correctGoalOn = [trials(correctIndices).goalOn];
end
if isfield(trials, 'goalOff')
   correctGoalOff = [trials(correctIndices).goalOff];
end
if isfield(trials, 'fixOff')
   correctFixOff = [trials(correctIndices).fixOff];
end
if isfield(trials, 'react')
   correctReact = [trials(correctIndices).react];
else
   correctReact=[];
end
if isfield(trials, 'saccade')
   correctSaccade = [trials(correctIndices).saccade];
else
   correctSaccade=[];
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

%%% spike count histogram: refernce events are 'goalOn' and 'react'
xMin = -200; xMax = 600;%max(correctGoalDurMS) + min(correctDelayMS)-100;  
sigma=20;
xMinReact = -400; xMaxReact = 400;
xShift = xMax + abs(xMin) + 350;
meanSCGoalOn = zeros(numPositions,1);
meanSCDelay = zeros(numPositions,1);
meanSCSaccade = zeros(numPositions,1);
 
  %fix-On resonse
  [edgeFixOn, meanCountFixOn] = spikePSTH(correctFixOn, correctSpike0, 'bin',dParams.spikeBins, 'xMin',-100, 'xMax',200, 'sigma',sigma);  % w.r.t. FixOn
  psth.meanCountFixOn = meanCountFixOn*(1000/dParams.spikeBins); %in Hz
   
  for nP = 1:numPositions
    %trial of same polarDeg
    tind = find(correctPositionIndex == (nP-1));
    nTind(nP) = length(tind);
    goalOnEventTS = correctGoalOn(tind);   % GoalON
    %reactEventTS = correctReact(tind);     % React
    reactEventTS = correctSaccade(tind);     % Saccade
    if ~isempty(correctSaccade)
       saccadeEventTS = correctSaccade(tind); % Saccade
    else
       saccadeEventTS =[];
    end

    if ~cellfun(@isempty,correctSpike0) 
       spikeTS = correctSpike0(tind); else spikeTS={[]}; 
    end
       
    [edge, meanCountGoal] = spikePSTH(goalOnEventTS, spikeTS, 'bin',dParams.spikeBins, 'xMin',xMin, 'xMax',xMax, 'sigma',sigma);  % w.r.t. GoalOn
    [edgeReact, meanCountReact]   = spikePSTH(reactEventTS, spikeTS, 'bin',dParams.spikeBins, 'xMin',xMinReact, 'xMax',xMaxReact, 'sigma',sigma); % w.r.t. React
    [edgeSaccade, meanCountSaccade]   = spikePSTH(saccadeEventTS, spikeTS, 'bin',dParams.spikeBins, 'xMin',xMinReact, 'xMax',xMaxReact, 'sigma',sigma); % w.r.t. Saccade
    psth.meanCountGoal(nP,:)= meanCountGoal*(1000/dParams.spikeBins); %in Hz;
    psth.meanCountReact(nP,:)= meanCountReact*(1000/dParams.spikeBins);
    psth. meanCountSaccade(nP,:)= meanCountSaccade*(1000/dParams.spikeBins);
  end
  clear meanCount*;
  
  yLimMax = max([1, max(psth.meanCountFixOn), max(max(psth.meanCountGoal)), max(max(psth.meanCountReact)) ]);
  
  for nP = 1:numPositions 
    bar(axisHandle(nP),edge, psth.meanCountGoal(nP,:),'histc');
    box(axisHandle(nP), 'off'); hold(axisHandle(nP), 'on');
    bar(axisHandle(nP), edgeReact+xShift, psth.meanCountReact(nP,:),'histc');
    % bar(axisHandle(nP), edgeSaccade+xShift, meanCountSaccade,'histc');
      h = findobj(axisHandle(nP),'Type','patch');
      set(h,'FaceColor',[.4 .6 .75],'EdgeColor','none');%[0 .2 .6]);
    plot(axisHandle(nP), [0 0], [0 1.2*yLimMax], 'r');                         %GoalOn
    plot(axisHandle(nP), [1 1]*mean(correctGoalDurMS), [0 1.2*yLimMax], ':r'); %GoalOff
    %plot(axisHandle(nP), [1 1]*(xShift), [0 1.2*yLimMax], 'color','c');        %React
    plot(axisHandle(nP), [1 1]*(xShift), [0 1.2*yLimMax], 'color',[0 0 .7]);  %saccade
      set(axisHandle(nP),'color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[xMin (xShift+xMaxReact)],'ylim',[0 1.5*yLimMax],'xtick',[0, 400, xShift+xMinReact, xShift, xShift+xMaxReact],'xTickLabel',[0, 400, xMinReact, 0, xMaxReact],'FontSize',14);
      title(axisHandle(nP), {strcat(num2str((180/pi)*mod(thetaPos(nP),360)),'^{o}'), strcat('n=',num2str(nTind(nP)))},'BackGroundColor','w','Position',[xMax+100, max([0.9 1.1*yLimMax])],'FontSize', 14,'Color',[0 .6 0])
    if (nP-1)==0
        xlabel(axisHandle(nP),'Time (ms)','FontSize',14);
        ylabel(axisHandle(nP),'Spike rate (Hz)','FontSize',14);
    end
      hold(axisHandle(nP), 'off');
      refreshdata(axisHandle(nP));
  end
  
  %FixOn response plot
  bar(axisHandle(end),edgeFixOn, psth.meanCountFixOn,'histc');hold(axisHandle(end), 'on');     h = findobj(axisHandle(end),'Type','patch');
  set(h,'FaceColor',[.4 .6 .75],'EdgeColor','none');%[0 .2 .6]); 
  plot(axisHandle(end), [0 0], [0 1.2*yLimMax], 'k');                         %FixOn
    set(axisHandle(end),'color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[-100 200],'ylim',[0 1.5*yLimMax],'xtick',[-100 0 200],'FontSize',14);
    title(axisHandle(end), 'Fix On','Position',[20, max([0.9 1.2*yLimMax])],'FontSize', 12,'Color','k')
    hold(axisHandle(end), 'off'); box(axisHandle(end), 'off'); refreshdata(axisHandle(end));
  
 
    %mean spike counts: for polar plot
    if ~isfield(dParams,'spikeLatency')
       dParams.spikeLatency = 20;
    end
    if ~isempty(tind)
    
       %Goal On: visual response
       nBin = round(mean(correctGoalDurMS(tind))/dParams.spikeBins);
       startBin = find(abs(edge-dParams.spikeLatency)==min(abs(edge-dParams.spikeLatency)));
       meanSCGoalOn = mean(psth.meanCountGoal(:,startBin:startBin+nBin-1),2);
       
       %Delay  response: -400 to 0 ms from React
       delayPeriod = -400;
       nBinDelay = round(abs(delayPeriod)/dParams.spikeBins); %400 ms before react
       startBinDelay = find(abs(edgeReact-delayPeriod)==min(abs(edgeReact-delayPeriod)));
       meanSCDelay = mean(psth.meanCountReact(:, startBinDelay:startBinDelay+nBinDelay-1),2); 
       
       %Saccade  response: -100 to 100 ms from Saccade
       saccadeLatency = -100;
       nBinSaccade = round(200/dParams.spikeBins); %200 ms around react
       startBinSaccade = find(abs(edgeReact-saccadeLatency)==min(abs(edgeReact-saccadeLatency)));
       meanSCSaccade = mean(psth.meanCountReact(:, startBinSaccade:startBinSaccade+nBinSaccade-1),2); % in Hz
    end
      
  
  %Polar plot
  meanPolar = [meanSCGoalOn meanSCDelay meanSCSaccade];
  maxPolar = max(meanPolar(:));
  if ~maxPolar==0
     normPolar = meanPolar/maxPolar;
     [~,c]=find(normPolar==max(normPolar(:)));
     
  else
     normPolar = meanPolar;
     c =1;
  end
    restC = setdiff([1:3],c);  
  
  
  polarColor = [1 0 0; 0 1 1; 0 0 1];
  p1 = polar(axisHandle(end-1),[thetaPos'; thetaPos(1)],normPolar([1:end,1],c),'-');
  set(p1,'LineWidth', 2,'Color',polarColor(c,:)); hold(axisHandle(end-1), 'on');box(axisHandle(end-1), 'off');
  p2 = polar(axisHandle(end-1),[thetaPos'; thetaPos(1)],normPolar([1:end,1],restC(1)),'-');
  set(p2,'LineWidth', 2,'Color',polarColor(restC(1),:));
  p3 = polar(axisHandle(end-1),[thetaPos'; thetaPos(1)],normPolar([1:end,1],restC(2)),'-');
  set(p3,'LineWidth', 2,'Color',polarColor(restC(2),:));
  hold(axisHandle(end-1), 'off');
  refreshdata(axisHandle(end-1));
 end


