function responseParams
% Plot histograms showing the distributions of c50, Rmax and n for contrast response
% function for allcells

global testData;
global plotSpecs;
global condition;
global maxBin;

doPrints = 1;				% set to 1 to make prints
firstPrintFigure = 1;
lastPrintFigure = 3;

plotSpecs.rowGap = 0.03;
plotSpecs.colGap = 0.00;
plotSpecs.leftMargin = 0.15;
plotSpecs.topMargin = 0.15;
plotSpecs.rightMargin = 0.025;
plotSpecs.bottomMargin = 0.025;
plotSpecs.cols = 2;
plotSpecs.rows = 3;

setDefaultValues;
validFit;

load ([getDataFilePath(testData) 'Summary Data/validFitSummary.mat'], 'validFitSummary');
files = length(validFitSummary);

startFile = 1;
endFile = files;
n = files;
for f = 1:files
    disp(sprintf('%3.0f of %.0f %s', f, files, validFitSummary(f).name));
    
        
    mAll(f) = validFitSummary(f).AllOri.Attend(1);
    mBest(f) = validFitSummary(f).BestOri.Attend(1);
    mNull(f) = validFitSummary(f).NullOri.Attend(1);
    
    RmaxAll(f) = validFitSummary(f).AllOri.Attend(2);
    RmaxBest(f) = validFitSummary(f).BestOri.Attend(2);
    RmaxNull(f) = validFitSummary(f).NullOri.Attend(2);

    nAll(f) = validFitSummary(f).AllOri.Attend(3);
    nBest(f) = validFitSummary(f).BestOri.Attend(3);
    nNull(f) = validFitSummary(f).NullOri.Attend(3);
    
    c50All(f) = validFitSummary(f).AllOri.Attend(4);
    c50Best(f) = validFitSummary(f).BestOri.Attend(4);
    c50Null(f) = validFitSummary(f).NullOri.Attend(4);       
end
    
bins = 20;
setUpPopFigure(1, files);
setLocation(1, 1);
doOnePlot(RmaxAll, bins, 0, max(RmaxAll), 'Rmax', 'All Orientations');
setLocation(1, 2);
doOnePlot(c50All, bins, 0, 100, 'c50', 'All Orientations');
setLocation(2.5, 1);
doOnePlot(nAll, bins, 0, 15, 'n', 'All Orientations');
setLocation(2.5, 2);
doOnePlot(mAll, bins, 0, max(mAll), 'M',  'All Orientations');
    
setUpPopFigure(2, files);
setLocation(1, 1);
maxBin = 0;
doOnePlot(RmaxBest, bins, 0, 120, 'Rmax',  'Best Orientations');
setLocation(1, 2);
doOnePlot(c50Best, bins, 0, 100, 'c50',  'Best Orientations');
setLocation(2.5, 1);
doOnePlot(nBest, bins, 0, 15, 'n',  'Best Orientations');
setLocation(2.5, 2);
doOnePlot(mBest, bins, 0, max(mBest), 'M', 'Best Orientations');

setUpPopFigure(3, files);
maxBin = 0;
setLocation(1, 1);
doOnePlot(RmaxNull, bins, 0, max(RmaxNull), 'Rmax',  'Null Orientations');
setLocation(1, 2);
doOnePlot(c50Null, bins, 0, 100, 'c50',  'Null Orientations');
setLocation(2.5, 1);
doOnePlot(nNull, bins, 0, 15, 'n',  'Null Orientations');
setLocation(2.5, 2);
doOnePlot(mNull, bins, 0, max(mNull), 'M',  'Null Orientations');
 
if doPrints
    printFigures(firstPrintFigure, lastPrintFigure)
end


function doOnePlot(histValues, bins, minValue, maxValue, label, xAxisLabel)

global maxBin;

    z = 0.4;
    a = 0.2;
    
    hold on;
%     binValues = minValue:(maxValue - minValue)/bins:maxValue;
    t = find(histValues > maxValue);
    histValues(t) = maxValue;
    b = hist(histValues, 20);
    maxBin = max(b);
%     axis([minValue maxValue 0 maxBin * 1.1]);
    axis([-Inf Inf 0 maxBin * 1.1]);
    hist(histValues, 20);
    axis square;
    ylabel('Number of Cells', 'FontWeight', 'Bold');
    xLabel(xAxisLabel, 'FontWeight', 'Bold');
    s1 = sprintf('median = %.3f', median(histValues));
    s2 = sprintf('number over range = %d', length(find(histValues > maxValue)));
    text(maxValue - z,  maxBin * 1.1, {s1, s2}, 'FontSize', 7);
    text(minValue + a, maxBin * 1.1, [sprintf(label)], 'FontWeight', 'Bold')
    line([0 0], [0 maxBin * 1.1], 'Color', 'black', 'LineWidth', 1.5);
