function [edge, meanCount] = spikePSTH(eventTS, spikeTS, varargin)

% Compute PSTH of spike trains for online spike hist plot: Supriya Ghosh
%
% Inputs:
%        eventTS   : timeStamps of events, in ms, array
%        spikeTS   : timeStamps of spikes, in ms, cell aray
% Optional inputs:  
%        bin       : bin size, in ms (default, 10 ms)
%        xMin      : min x-axis limit (default, -100 ms)
%        xMax      : max x-axis limit (default, +100 ms)
%        sigma     : width of Gaussian smmothing, in ms (default = 0, i.e. no smoothing)
% Outputs:          
%        edge      : Time bins of the PSTH, in ms, array
%        count     : Spike counts for each trial, array
%        meanCount : Trial averaged spike counts, array
%        raster    : spike timestamps with reference to the events

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Intiation of optional inputs
bin = getVararg(varargin,'bin');
if isempty(bin)
    bin = 10;
end
xMin = getVararg(varargin,'xMin');
if isempty(xMin)
    xMin = -100;
end
xMax = getVararg(varargin,'xMax');
if isempty(xMax)
    xMax = 100;
end
sigma = getVararg(varargin,'sigma');
if isempty(sigma)
    sigma = 0;
end

edge = xMin:bin:xMax-bin;   % binning time
nBin = length(edge);      % number of bins
zeroEdge = find(abs(edge)==min(abs(edge)));

% Gaussian filter
if sigma>0
   hG = 2/(sqrt(2*pi)*sigma);   % height of Gaussian
   sigma2 = sigma^2;
   fgFilter = bin*hG*exp(-0.5*((edge-mean(edge)).^2)/sigma2 );
%    size(fgFilter)
   gFilter = [zeros(1, ceil((nBin+1)/2)-1) fgFilter(ceil((nBin+1)/2):end)]; % Half Gaussian filter
else
   gFilter = 1;
end

% Counting spikes
nEvent = length(eventTS);
count = zeros(1,nBin);
    
if ~isempty(nEvent)
   xMinR = eventTS(:) + xMin; 
   xMaxR = eventTS(:) + xMax;
   for evtIndx = 1:nEvent
       if ~cellfun(@isempty,spikeTS)
          k = find(xMinR(evtIndx)<spikeTS{evtIndx} & spikeTS{evtIndx}<=xMaxR(evtIndx));
          normSpikeTS = spikeTS{evtIndx}(k) - eventTS(evtIndx); % normalized spike timestamps around the event
          raster{evtIndx,1} = normSpikeTS;
       for binIndx =1:nBin
           countR(evtIndx,binIndx) = length( normSpikeTS(normSpikeTS>edge(binIndx) &...
                                                           normSpikeTS<=(edge(binIndx)+bin)) );
       end
       else
          raster{evtIndx,1} = NaN;
          countR(evtIndx,:) = zeros(1,nBin);
       end
       
       count(evtIndx,:)= conv(countR(evtIndx,:), gFilter, 'same'); % Gaussian smmothing
   end
   
   meanCount(1,:) = mean(count,1); % mean spike counts
else
   count = zeros(1,nBin);
   meanCount = zeros(1,nBin);
   raster = {NaN(1,nBin)};
end

%% Optinal Inputs
function a = getVararg(v, param)
         ind = find(strcmpi(v, param)) + 1;
         if isempty(ind)
            a = [];
         else
            a = v{ind};
         end
end

end
