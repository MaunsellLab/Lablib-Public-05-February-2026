% %%% spikeHist Function %%%

function dParams = spikeHistPolar(dParams, newTrials)

% Example:
% clear all; clc;
% load '/Users/Shared/Data/MemorySaccade/694266604/MatFiles/2024-10-28.mat/'
% dParams.plotLayout = {8,8};
%     dParams.figure = figure('Name','Spike rate','NumberTitle','Off'); screenSize = get(groot, 'screenSize');
%     set(dParams.figure,'Position', [20, 20, 1000, 800]);set(gcf,'color','w')

    if isempty(newTrials)
       return;
    end

    % Check for reset flag in any new trial
    resetIndices = find(arrayfun(@(t) isfield(t, 'reset') && ~isempty(t.reset) && isequal(t.reset, 0), newTrials), 1, 'last');
    if ~isempty(resetIndices)
        % Clear accumulated psth and counts
           if isfield(dParams, 'psthSum'),      dParams = rmfield(dParams,'psthSum');     end
           if isfield(dParams, 'trialCount'),   dParams = rmfield(dParams,'trialCount');  end
           if isfield(dParams, 'axisHandles'),  dParams = rmfield(dParams,'axisHandles'); end
           if isfield(dParams, 'nProcessed'),   dParams = rmfield(dParams,'nProcessed');  end
           disp('Spike plot reset triggered');
       return;
    end

    % disp('--- DEBUG: Inspecting newTrials ---');
    % for i = 1:length(newTrials)
    %     fprintf('Trial %d:\n', i);
    %     if isfield(newTrials(i), 'trialEnd')
    %        disp(['  trialEnd = ', num2str(newTrials(i).trialEnd)]);
    %     else
    %        disp('  trialEnd field is MISSING');
    %     end
    % end


    % Filter correct trials
    correctIndices = find(arrayfun(@(t) isfield(t, 'trialEnd') && ~isempty(t.trialEnd) && t.trialEnd == 0 , newTrials));
    disp(['new trials:', num2str(correctIndices)]);
    if isempty(correctIndices)
       return;
    end
    
    
    % Get number of positions and polarDeg
    for j = 1:length(correctIndices)
       if isfield(newTrials(correctIndices(j)), 'blockStatus')
          blkStr = newTrials(correctIndices(j)).blockStatus;
          if isfield(blkStr, 'numPositions')
              numPositions = blkStr.numPositions;
          else
            numPositions = 8;
          end
          if isfield(blkStr, 'polarDeg')
             polarDeg = blkStr.polarDeg(1:numPositions);
          else
             polarDeg = linspace(0, 360, numPositions+1);
             polarDeg(end) = [];
          end
          break;
       end
    end

    if ~exist('numPositions', 'var')
      numPositions = 8;
      polarDeg = linspace(0, 360, numPositions+1);
      polarDeg(end) = [];
    end
    thetaPos = polarDeg * pi / 180;


    % Initialize cumulative storage if not already
    if ~isfield(dParams,'psthSum')
       % PSTH sum over trials for Goal and Saccade
       dParams.psthSum.goal    = [];
       dParams.psthSum.saccade = [];
       dParams.psthSum.fixon   = [];
    end
    if ~isfield(dParams,'trialCount')
       dParams.trialCount.goal  = [];
       dParams.trialCount.fixon = 0;
    end

    % Initialize figure if needed
    if ~isfield(dParams, 'axisHandles') || isempty(dParams.axisHandles) || any(~isvalid(dParams.axisHandles))
       if ~isfield(dParams, 'figure') || ~ishghandle(dParams.figure)
          dParams.figure = figure('Name','Spike rate: GoalOn','NumberTitle','Off');
       else
         figure(dParams.figure); % make current
       end
       set(dParams.figure, 'Color', 'w');

       height = 0.2; width = 0.2;
       rhoPos = (.9 - height) / 2;
       thetaPos = 0:2*pi/numPositions:(2*pi-2*pi/numPositions);
       [x, y] = pol2cart(thetaPos, rhoPos);
       x = [x, 0] + rhoPos + 0.08;
       y = [y, 0] + rhoPos + 0.05;
       dParams.axisHandles = gobjects(1, numPositions + 2);
       for plotIndx = 1:numPositions
           dParams.axisHandles(plotIndx) = subplot('Position', [x(plotIndx), y(plotIndx), width, height]);
       end
       polarAx = polaraxes('Position', [x(numPositions+1), y(numPositions+1), width, height]);
       dParams.axisHandles(end-1) = polarAx;

       dParams.axisHandles(end) = subplot('Position', [0.05, 0.85, 0.06, 0.15]);
    end
    axisHandle = dParams.axisHandles;

   % Get trial-level data
   trialStructs = [newTrials(correctIndices).trial];
   correctPositionIndex = [trialStructs(:).positionIndex];
   if isfield(trialStructs, 'goalDurMS') && ~isempty([trialStructs(:).goalDurMS])
      correctGoalDurMS = max([trialStructs(:).goalDurMS], [], 'omitnan');
   else
       correctGoalDurMS =200;
   end


   % Time events
   correctFixOn = [cellfun(@(x) x(1), {newTrials(correctIndices).fixOn})];
   correctGoalOn = [cellfun(@(x) x(1), {newTrials(correctIndices).goalOn})];
   if isfield(newTrials, 'saccade')
      correctSaccade = [newTrials(correctIndices).saccade];
   else
      correctSaccade = [];
   end
   if isfield(newTrials, 'spike0')
      correctSpike0 = cell(length(correctIndices), 1);
      for i = 1:length(correctIndices)
          correctSpike0{i,1} = newTrials(correctIndices(i)).spike0;
      end
      correctSpike0(cellfun(@isempty, correctSpike0)) = {NaN};
   else
      correctSpike0 = {[]};
   end

   % Parameters
   xMin = -400; xMax = 600;
   sigma = 20;
   xShift = xMax + abs(xMin) + 350;
   spikeBin = dParams.spikeBins;


   % Fix-On PSTH
   [edgeFixOn, meanCountFixOn] = spikePSTH(correctFixOn, correctSpike0, 'bin', spikeBin, 'xMin', -100, 'xMax', 200, 'sigma', sigma);
   newFixonRate = meanCountFixOn * (1000 / spikeBin);
   if isempty(dParams.psthSum.fixon)
        dParams.psthSum.fixon = zeros(size(newFixonRate));
    end
    dParams.psthSum.fixon = dParams.psthSum.fixon + newFixonRate;
    dParams.trialCount.fixon = dParams.trialCount.fixon + length(correctFixOn);

   % Main PSTH per position
   for nP = 1:numPositions
       tind = find(correctPositionIndex == (nP - 1));
       goalOnEventTS = correctGoalOn(tind);
       if ~isempty(correctSaccade)
          saccadeEventTS = correctSaccade(tind);
       else
          saccadeEventTS = [];
       end
       spikeTS = correctSpike0(tind);

       [edge, meanCountGoal] = spikePSTH(goalOnEventTS, spikeTS, 'bin', spikeBin, 'xMin', xMin, 'xMax', xMax, 'sigma', sigma);
       [~, meanCountSaccade] = spikePSTH(saccadeEventTS, spikeTS, 'bin', spikeBin, 'xMin', xMin, 'xMax', xMax, 'sigma', sigma);
    
       newGoalRate    = meanCountGoal*(1000/spikeBin);
       newSaccadeRate = meanCountSaccade*(1000/spikeBin);

       % initialize if empty
       if size(dParams.psthSum.goal,1) < numPositions
          dParams.psthSum.goal     = zeros(numPositions,size(newGoalRate,2));
          dParams.psthSum.saccade  = zeros(numPositions,size(newGoalRate,2));
       end

       % Ensure trialCount.goal exists and has correct size
       if ~isfield(dParams.trialCount, 'goal') || length(dParams.trialCount.goal) < numPositions
          existing = zeros(1, numPositions);
          if isfield(dParams.trialCount, 'goal')
             existing(1:length(dParams.trialCount.goal)) = dParams.trialCount.goal;
          end
          dParams.trialCount.goal = existing;
       end

       dParams.psthSum.goal(nP,:)    = dParams.psthSum.goal(nP,:)    + newGoalRate;
       dParams.psthSum.saccade(nP,:) = dParams.psthSum.saccade(nP,:) + newSaccadeRate;
       dParams.trialCount.goal(nP)   = dParams.trialCount.goal(nP)   + length(tind);
       nTind(nP) = dParams.trialCount.goal(nP);  % updated total
   end

   % Compute mean PSTH for plotting
   psth.meanCountFixOn   = dParams.psthSum.fixon / max(dParams.trialCount.fixon,1);
   psth.meanCountGoal    = dParams.psthSum.goal ./ max(dParams.trialCount.goal',1);
   psth.meanCountSaccade = dParams.psthSum.saccade ./ max(dParams.trialCount.goal',1);

   disp(['Trial counts: ', num2str(dParams.trialCount.goal)])
   disp('Plotting PSTH now')
   % Plot histograms
   yLimMax = max([1, max(psth.meanCountFixOn), max(psth.meanCountGoal,[],'all'), max(psth.meanCountSaccade,[],'all')]);
   for nP = 1:numPositions
        cla(axisHandle(nP));
        bar(axisHandle(nP),edge,psth.meanCountGoal(nP,:),'histc'); box(axisHandle(nP),'off'); hold(axisHandle(nP),'on');
        bar(axisHandle(nP),edge+xShift,psth.meanCountSaccade(nP,:),'histc');
        h = findobj(axisHandle(nP),'Type','patch');
        set(h,'FaceColor',[.4 .6 .75],'EdgeColor','none');
        plot(axisHandle(nP),[0 0],[0 1.2*yLimMax],'r');
        plot(axisHandle(nP),[mean(correctGoalDurMS) mean(correctGoalDurMS)],[0 1.2*yLimMax],':r');
        plot(axisHandle(nP),[xShift xShift],[0 1.2*yLimMax],'color',[0 0 .7]);
        set(axisHandle(nP),'Color','none','TickDir','out','TickLength',[0.025 0.025],'XLim',[xMin (xShift+xMax)],'YLim',[0 1.5*yLimMax],'FontSize',14);
        title(axisHandle(nP), sprintf('%0.0f° (n = %d)', polarDeg(nP), nTind(nP)), 'FontSize', 14, 'Color', [0 .6 0], 'BackgroundColor', 'w');
        if nP==1
            xlabel(axisHandle(nP),'Time (ms)','FontSize',14);
            ylabel(axisHandle(nP),'Spike rate (Hz)','FontSize',14);
        end
        hold(axisHandle(nP),'off');
    end

    % Fix-On plot
    cla(axisHandle(end));
    bar(axisHandle(end),edgeFixOn,psth.meanCountFixOn,'histc'); box(axisHandle(end),'off'); hold(axisHandle(end),'on');
    h = findobj(axisHandle(end),'Type','patch');
    set(h,'FaceColor',[.4 .6 .75],'EdgeColor','none');
    plot(axisHandle(end),[0 0],[0 1.2*yLimMax],'k');
    set(axisHandle(end),'Color','none','TickDir','out','XLim',[-100 200],'YLim',[0 1.5*yLimMax],'FontSize',14);
    title(axisHandle(end),'Fix On','FontSize',12,'Color','k');
    hold(axisHandle(end),'off');
     
    % mean responses for Polar plot (visual/delay/saccade)
    delayPeriod = 400; % goal off to  400 ms
    nBin = round(mean(correctGoalDurMS)/spikeBin);
    startBin = find(abs(edge - dParams.spikeLatency) == min(abs(edge - dParams.spikeLatency)));
    meanSCGoalOn = mean(psth.meanCountGoal(:, startBin:startBin+nBin-1), 2);

    nBinDelay = round(abs(delayPeriod) / spikeBin);
    startBinDelay = find(abs(edge - correctGoalDurMS) == min(abs(edge - correctGoalDurMS)));
    %meanSCDelay = mean(psth.meanCountGoal(:, startBinDelay:startBinDelay+nBinDelay-1), 2);
    nCols = size(psth.meanCountGoal, 2);
    if startBinDelay <= nCols
       meanSCDelay = mean(psth.meanCountGoal(:, startBinDelay : min(startBinDelay + nBinDelay - 1, nCols)), 2);
    else
       meanSCDelay = zeros(size(psth.meanCountGoal, 1), 1);  
    end


    saccadeLatency = -100;
    nBinSaccade = round(200 / spikeBin);
    startBinSaccade = find(abs(edge - saccadeLatency) == min(abs(edge - saccadeLatency)));
    %meanSCSaccade = mean(psth.meanCountSaccade(:, startBinSaccade:startBinSaccade+nBinSaccade-1), 2);
    nCols = size(psth.meanCountSaccade, 2);
    if startBinSaccade <= nCols
       meanSCSaccade = mean(psth.meanCountSaccade(:, startBinSaccade : min(startBinSaccade + nBinSaccade - 1, nCols)), 2);
    else
       meanSCSaccade = zeros(size(psth.meanCountSaccade, 1), 1);  
    end


   % Polar plot
   normPolar = [meanSCGoalOn, meanSCDelay, meanSCSaccade];
   maxPolar = max(normPolar(:));
   if maxPolar > 0
      normPolar = normPolar / maxPolar;
   end
   [~, c] = max(normPolar(:));
   [~, dominantCond] = ind2sub(size(normPolar), c);
   restC = setdiff(1:3, dominantCond);
   polarColor = [1 0 0; 0 1 1; 0 0 1];

   cla(axisHandle(end-1)); hold(axisHandle(end-1), 'on');
   polarplot(axisHandle(end-1), [thetaPos'; thetaPos(1)], normPolar([1:end,1], dominantCond), '-', 'LineWidth', 2, 'Color', polarColor(dominantCond,:));
   polarplot(axisHandle(end-1), [thetaPos'; thetaPos(1)], normPolar([1:end,1], restC(1)), '-', 'LineWidth', 2, 'Color', polarColor(restC(1),:));
   polarplot(axisHandle(end-1), [thetaPos'; thetaPos(1)], normPolar([1:end,1], restC(2)), '-', 'LineWidth', 2, 'Color', polarColor(restC(2),:));
   hold(axisHandle(end-1), 'off');


   figure(dParams.figure); 
   drawnow;

end


