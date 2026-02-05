function plotROCs(file, n, attROC, attFit, ignROC, ignFit);


global plotSpecs;
plotSpecs.rowGap = 0.050;
plotSpecs.colGap = 0.050;
plotSpecs.rightMargin = 0.05;
plotSpecs.bottomMargin = 0.05;

plotSpecs.rows = 2;
plotSpecs.cols = 1;

setUpCellFigure(2, file, n);
doROCPlot(1, file, attROC, attFit);
doROCPlot(2, file, ignROC, ignFit);

function doROCPlot(index, file, rocValues, rocFit);

plotColors = {'r', 'b'};
conts = length(rocValues);
for c = 1:conts
    contrast(c) = contrastFromIndex(c, conts, file.contrastFactor, false);
    contrastLabels{c} = contrastLabelFromIndex(c, conts, file.contrastFactor, false);
end

setLocation(index, 1);
hold on;
plot(1:conts, rocValues, 'o', 'Color', plotColors{index}, 'LineWidth', 1);
x = 1.50:0.1:conts;
plot(x, fittedValue(file.contrastFactor, conts, [x], rocFit), 'Color', plotColors{index});
set(gca, 'TickDir', 'out');
set(gca, 'XTick', [0:conts + 1]);
set(gca, 'YTick', [0 1]);
set(gca, 'XTickLabel', [' ']);
for x = 1:conts
    text(x, -0.05, contrastLabels{x}, 'HorizontalAlignment', 'center');
end
% set(gca, 'YTickLabel', []);
text(0.5, 0.5, 'Percent Correct', 'FontSize', 12, 'Rotation', 90, ...
                    'HorizontalAlignment', 'center','VerticalAlignment', 'bottom');
xlabel('Contrast');
axis([0.5 conts + 0.5 0.0 1.1]);
line([0.5 (conts + 0.5)], [0.5 0.5], 'LineStyle', ':');
line([0.5 (conts + 0.5)], [1 1], 'LineStyle', ':');
s1 = sprintf('alpha %.2f', rocFit(1));
s2 = sprintf('beta %.2f', rocFit(2));
text(1, 0.9, {s1, s2});


function y = fittedValue(contrastFactor, conts, cValues, fit)

x = 100.0 ./ exp(log(contrastFactor) * (conts - cValues));
y = 1.0 - 0.5 * exp(-(x / fit(1)).^fit(2));
