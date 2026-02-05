function parameterHists
% Distributions of changes in fit parameters caused by attention

global testData;
global plotSpecs;
global condition;
global maxBin;

oriLabels = {'All', 'Best', 'Null'};

doPrints = 0;				% set to 1 to make prints
firstPrintFigure = 1;
lastPrintFigure = 3;

plotSpecs.rowGap = 0.075;
plotSpecs.colGap = 0.00;
plotSpecs.leftMargin = 0.15;
plotSpecs.topMargin = 0.15;
plotSpecs.rightMargin = 0.025;
plotSpecs.bottomMargin = 0.025;
plotSpecs.cols = 2;
plotSpecs.rows = 3;

setDefaultValues;
validFit;

load([getDataFilePath(testData) 'Summary Data/validFitSummary.mat'], 'validFitSummary');
files = length(validFitSummary);

rMax = zeros(files, 3);                     % All oris, Best ori, Null ori for last dimension
c50 = zeros(files, 3);
n = zeros(files, 3);
m = zeros(files, 3);

for f = 1:files
    disp(sprintf('%3.0f of %.0f %s', f, files, validFitSummary(f).name));
    m(f,:) = getParameters(validFitSummary(f), 1);
    rMax(f,:) = getParameters(validFitSummary(f), 2);    
    n(f,:) = getParameters(validFitSummary(f), 3);
    c50(f,:) = getParameters(validFitSummary(f), 4);
end

for (index = 1:3)
    doOnePage(index, m, rMax, n, c50, oriLabels{index}, doPrints);
end


function doOnePage(index, m, rMax, n, c50, label, doPrints)

    maxBin = 0;
    files = size(m, 1);
    setUpPopFigure(index, files);

    setLocation(1, 1);
    doOnePlot(m(:,index)', 'm', mean(m(:, index)), [label ' Orientations']);
    setLocation(1, 2);
    doOnePlot(rMax(:,index)', 'Rmax', mean(rMax(:, index)), [label ' Orientations']);
    setLocation(2, 1);
    doOnePlot(n(:,index)', 'n', mean(n(:, index)), [label ' Orientations']);
    setLocation(2, 2);
    doOnePlot(c50(:,index)', 'c50', mean(c50(:, index)), [label ' Orientations']);
     
    if doPrints
        printFigures(firstPrintFigure, lastPrintFigure)
    end

% compute a modulation (contrast) index for the parameter, across all
% orientation conditions

function results = getParameters(v, index);
    
    results = zeros(1,3);
    warning('off', 'MATLAB:divideByZero');
    results(1) = ((v.AllOri.Attend(index) - v.AllOri.Ignore(index)) / ...
                   (v.AllOri.Attend(index) + v.AllOri.Ignore(index)));
    results(2) = ((v.BestOri.Attend(index) - v.BestOri.Ignore(index)) / ...
                (v.BestOri.Attend(index) + v.BestOri.Ignore(index)));
    results(3) = ((v.NullOri.Attend(index) - v.NullOri.Ignore(index)) / ...
                (v.NullOri.Attend(index) + v.NullOri.Ignore(index)));
   warning('on', 'MATLAB:divideByZero');
   results(find(results == Inf)) = 0;
   results(find(isnan(results))) = 0;
  
    
function doOnePlot(histValues, label, mean, xAxisLabel)

global maxBin;

    maxValue = 1.05;
    minValue = -1.05;
    bins = -1:0.1:1;
   
    hold on;
    b = hist(histValues, bins);
    maxBin = max(maxBin, max(b));
    hist(histValues, bins);
    axis square;
    ylabel('Number of Cells', 'FontWeight', 'Bold');
    xLabel(xAxisLabel, 'FontWeight', 'Bold');
    [h p] = ttest(histValues, 0.0, 0.05, 'right');
    s1 = sprintf('mean = %.3f', mean);
    s2 = sprintf('p = %.3f', p);
    text(minValue + 0.2, maxBin * 0.9, {label, s1, s2})
    line([0 0], [0 maxBin * 1.1], 'Color', 'black', 'LineWidth', 1.5);
    axis([minValue maxValue 0 maxBin * 1.1]);