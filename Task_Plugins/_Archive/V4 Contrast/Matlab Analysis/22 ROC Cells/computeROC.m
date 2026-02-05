function roc = computeROC(bestOriIndex, overContrast, rates, side);

% Convert counts for different contrasts into ROC values

% Strip out everything but the best orientation from 0% to 100%

global plotSpecs;

plotSpecs.rowGap = 0.015;
plotSpecs.colGap = 0.050;
plotSpecs.rightMargin = 0.05;
plotSpecs.bottomMargin = 0.05;

rates = squeeze(rates(bestOriIndex, :, :));
if (overContrast)
    rates = rates(1:end-1, :);
end

plotSpecs.rows = size(rates, 1);
plotSpecs.cols = 4;

if (max(max(rates))) < 10
    histBins = 0:10;
elseif (max(max(rates))) < 50
    histBins = 0:5:50;
else
    histBins = 0:10:100;
end

conts = size(rates, 1);
roc = zeros(1, conts);
base = rates(1,:);
for c = 1:conts
    [roc(c), spontValues, stimValues] = rocValue(rates(1,:), rates(c, :));
    h = setLocation(conts - c + 1, 1 + (side - 1) * 2);
    plot(spontValues, stimValues);
    text(0.95, 0.15, sprintf('%.2f', roc(c)), 'FontSize', 9, 'HorizontalAlignment', 'right');
    set(gca, 'YTick', [0 1]);
    set(gca, 'XTick', [0 1]);
    if (c > 1)
        set(gca, 'XTickLabel', [' ']);
    end
    h = setLocation(conts - c + 1, 2 + (side - 1) * 2);
    n = hist(rates(c, :), histBins);
    hist(rates(c, :), histBins);
    axis([0 max(histBins) -Inf Inf]);
    set(gca, 'YTick', [max(n)]);
    set(gca, 'XTick', [0 max(histBins)]);
    if (c > 1)
        set(gca, 'XTickLabel', [' ']);
    end
end