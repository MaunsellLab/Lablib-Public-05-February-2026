function h = oneFitPlot(entry, values, ses, xCoef, maxValue, xLabels)

plotColors = {'r', 'b'};
baseFontSize = 9;

hold on;
h = zeros(2, 2);
s0 = ' ';
for a = 1:2
	v(1:entry.conts) = values(a, 1:entry.conts);
	se(1:entry.conts) = ses(a, 1:entry.conts);
	h(1:2, a) = plot(1:entry.conts, v, 'o', 'Color', plotColors{a}, 'LineWidth', 1);
    x = 1.50:0.1:entry.conts;
    plot(x, fittedValue(entry, [x], xCoef(a,:)), 'Color', plotColors{a});
    plot([0.75 1.25], [xCoef(a, 1) xCoef(a, 1)], 'Color', plotColors{a});
	set(gca, 'TickDir', 'out');
	set(gca, 'XTick', [0:entry.conts + 1]);
	set(gca, 'YTick', [0 maxValue]);
	for x = 1:entry.conts
	    plot([x x], [v(x) + se(x) v(x) - se(x)], 'Color', plotColors{a}, 'LineWidth', 1);
        if (~isempty(xLabels))
            text(x, -maxValue/9, xLabels{x}, 'HorizontalAlignment', 'center');
        end
	end
    text(0.5, maxValue, sprintf('%.1f ', maxValue), ...
                'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle');
	set(gca, 'XTickLabel', []);
	set(gca, 'YTickLabel', []);
    s1 = sprintf('%.1f', xCoef(a, 4));
    s2 = sprintf('%.1f', xCoef(a, 3));
    s3 = sprintf('%.1f', xCoef(a, 2));
    s4 = sprintf('%.1f', xCoef(a, 1));
    s5 = sprintf('%.2f', xCoef(a, 6));
    text(entry.conts * 0.45 + 0.20 * entry.conts * (a - 1), maxValue * 0.95, ...
        {s1, s2, s3, s4, s5}, 'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'top', 'Color', plotColors{a}, 'FontSize', baseFontSize);
end
axis([0.5 entry.conts + 0.5 0 maxValue]);
text(entry.conts * 0.15, maxValue * 0.95, ...
    {'c50:', 'n:', 'Rmax:', 'M:', 'var:'},...
    'VerticalAlignment', 'top', 'HorizontalAlignment', 'left', 'FontSize', baseFontSize);

% Return y values corresponding to the fitted function

function y = fittedValue(entry, cValues, xCoef)

x = 100.0 ./ exp(log(entry.contrastFactor) * (entry.conts - cValues));
y = (xCoef(2) * exp(log(x) * xCoef(3))) ./ ...
           (exp(log(xCoef(4)) * xCoef(3)) + exp(log(x) * xCoef(3)))...
           + xCoef(1);
