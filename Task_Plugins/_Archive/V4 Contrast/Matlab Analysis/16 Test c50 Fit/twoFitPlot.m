function h = twoFitPlot(entry, values, ses, xCoef, funcName, ...
            maxValue, xLabels)

plotColors = {'r', 'b'};

baseFontSize = 9;

hold on;
h = zeros(2, 2);
s0 = ' ';

x = 1.50:0.1:entry.conts;
for (a = 1:2)
    plot(x, fittedValue(entry, x, a, xCoef, funcName), 'Color', plotColors{a});
    asymptote = fittedValue(entry, 1, a, xCoef, funcName);
    plot([0.75 1.25], [asymptote asymptote], 'Color', plotColors{a});
end

for a = 1:2
	v(1:entry.conts) = values(a, 1:entry.conts);
	se(1:entry.conts) = ses(a, 1:entry.conts);
	h(1:2, a) = plot(1:entry.conts, v, 'o', 'Color', plotColors{a}, 'LineWidth', 1);
	set(gca, 'TickDir', 'out');
	set(gca, 'XTick', [0:entry.conts + 1]);
	set(gca, 'YTick', [0 maxValue]);
	for x = 1:entry.conts
        if (~isempty(xLabels))
            text(x, -maxValue/9, xLabels{x}, 'HorizontalAlignment', 'center');
        end
	    plot([x x], [v(x) + se(x) v(x) - se(x)], 'Color', plotColors{a}, 'LineWidth', 1);
	end
	text(0.5, maxValue, sprintf('%.1f ', maxValue), ...
                'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle');
	set(gca, 'XTickLabel', []);
	set(gca, 'YTickLabel', []);
end
s1 = sprintf('%.1f', xCoef(4));
s2 = sprintf('%.1f', xCoef(3));
s3 = sprintf('%.1f', xCoef(2));
s4 = sprintf('%.1f', xCoef(1));
s5 = sprintf('%.2f', xCoef(5));
s6 = sprintf('%.2f', xCoef(6));
text(entry.conts * 0.45 + 0.20, maxValue * 0.95, ...
    {s1, s2, s3, s4, s5, s6}, 'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'top', 'FontSize', baseFontSize);
axis([0.5 entry.conts + 0.5 0 maxValue]);
text(entry.conts * 0.15, maxValue * 0.95, ...
    {'c50:', 'n:', 'Rmax:', 'M:', 'gain:', 'var:'},...
    'VerticalAlignment', 'top', 'HorizontalAlignment', 'left', 'FontSize', baseFontSize);

% Return y values corresponding to the fitted function

function y = fittedValue(entry, cValues, a, xCoef, funcName)

if (cValues == 1)
    x = 0.0;
else    
    x = 100.0 ./ exp(log(entry.contrastFactor)*(entry.conts - cValues));
end
y = zeros(1, length(x));
for (i = 1:length(x))
    y(i) = eval([funcName '(x(i), a, xCoef)']);
end
