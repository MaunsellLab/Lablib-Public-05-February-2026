function h = doOnePlot(values, ses, numX, maxValue, yAxisLabel, labelXAxis, xLabels, overCont)

plotColors = {'r', 'b'};

hold on;
h = zeros(2, 2);
for a = 1:2
	v(1:numX) = values(a, 1:numX);
	se(1:numX) = ses(a, 1:numX);
    if (overCont == 0)
	    h(1:2, a) = plot(1:numX, v, 'o', 1:numX, v, 'Color', plotColors{a}, 'LineWidth', 1);
    else
	    h(1:2, a) = plot(1:numX, v, 'o', 1:numX - 1, v(1:numX - 1), 'Color', ...
                            plotColors{a}, 'LineWidth', 1);
    end
	for x = 1:numX;             % add lines for se
		line([x x], [v(x) + se(x), v(x) - se(x)], 'Color', plotColors{a});
	end
	set(gca, 'TickDir', 'out');
	set(gca, 'XTick', [0:numX + 1]);
	set(gca, 'YTick', [0 maxValue]);
	if labelXAxis == 1
		for x = 1:numX
            text(x, -maxValue/9, xLabels{x}, 'HorizontalAlignment', 'center');
		end
        text(0.5, maxValue, sprintf('%.1f ', maxValue), ...
                    'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle');
    end
	set(gca, 'XTickLabel', []);
	set(gca, 'YTickLabel', []);
end
text(0.5, maxValue / 2.0, yAxisLabel, 'FontSize', 12, 'Rotation', 90, ...
                    'HorizontalAlignment', 'center','VerticalAlignment', 'bottom');
axis([0.5 numX + 0.5 0 maxValue]);

