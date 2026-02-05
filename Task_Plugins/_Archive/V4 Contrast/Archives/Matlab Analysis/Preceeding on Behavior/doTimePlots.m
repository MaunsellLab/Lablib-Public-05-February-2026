function doTimePlots(col, values, average, yRange, doYLabel, plotTitle)
% Compile behavioral responses

global requiredConts;
global requiredContrastFactor;

conts = requiredConts;
times = size(values, 2);
for c = 1:conts
    contrastLabels{c} = sprintf('%.0f%%', ...
                        contrastFromIndex(c, conts, requiredContrastFactor));
end

for c = 2:conts
    setLocation(conts - c + 2, col);
    if (c == conts) 
        title(plotTitle);
    end
	hold on;
	h = plot(values(c, 2:times));
	set(h, 'LineStyle', '-', 'Marker', 'o');
    line([0 times], [average(c) average(c)]); 
	axis([0 times average(c) - yRange average(c) + yRange]);
    if (doYLabel)
	    ylabel(sprintf('Target %s Contrast', contrastLabels{c}));
    end
    if (c == 2)
	    xlabel('Target Position in Trial');
    else
    	set(gca, 'XTick', []);
    end
end
