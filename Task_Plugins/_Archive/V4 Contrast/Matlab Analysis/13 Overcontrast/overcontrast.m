function overcontrast
% plot responses to overcontrast stimuli

doPrints = false;				% set to 1 to make prints
testData = false;

plotSpecs.rowGap = 0.03;
plotSpecs.colGap = 0.00;
plotSpecs.leftMargin = 0.15;
plotSpecs.topMargin = 0.15;
plotSpecs.rightMargin = 0.025;
plotSpecs.bottomMargin = 0.025;
plotSpecs.cols = 2;
plotSpecs.rows = 3;

setDefaultValues;
load ([getDataFilePath(testData) 'Summary Data/validFitSummary.mat'], 'validFitSummary');
load ([getDataFilePath(testData) 'Summary Data/Summary.mat'], 'fileSummary');

% Extract from the complete file summary the information we need for the
% valid files

validFiles = length(validFitSummary);
files = length(fileSummary);

% loop through fitSummary until it finds a file corresponding to the (f
% (first through last files)) in the valid summary.  And then create a
% validFitSummary file containing the 4 variables in fit summary (name,
% AllOri, BestOri, NullOri).

for validFile = 1:validFiles
    for (file = 1:files) 
        if (strcmp(validFitSummary(validFile).name, fileSummary(file).name))
            validFitSummary(validFile).n = (fileSummary(file).n);
            validFitSummary(validFile).meanRates = (fileSummary(file).meanRates);
            validFitSummary(validFile).seRates = (fileSummary(file).seRates);
            validFitSummary(validFile).overContrast = (fileSummary(file).overContrast);
            validFitSummary(validFile).oris = (fileSummary(file).oris);
            validFitSummary(validFile).conts = (fileSummary(file).conts);
            break;
        end
    end
    if (validFile > 1 & strncmp(validFitSummary(validFile).name, validFitSummary(validFile - 1).name, 5)) 
        error('validFit: Two files from the same unit: %s %s', ...
                validFitSummary(validFile).name, validFitSummary(validFile - 1).name);
    end
    if (file == files)
        if (~strcmp(validFitSummary(validFile).name, fileSummary(file).name))
            error('validFit: entry in validSummary (%s), not found in fitSummary',...
                        validFitSummary(validFile).name);
        end
    end
end

fileSummary = [];
for file = 1:length(validFitSummary)
    if (validFitSummary(file).overContrast == 1)
        fileSummary = [fileSummary validFitSummary(file)];
    end
end
for file = 1:length(fileSummary)
	[fileSummary(file).bestOriIndex fileSummary(file).bestContrastIndex] = ...
                            getBestResp(fileSummary(file).meanRates);
end
for file = 1:length(fileSummary)
    resp100Attend(file) = fileSummary(file).meanRates(1, fileSummary(file).bestOriIndex, end - 1);
    resp100Unattend(file) = fileSummary(file).meanRates(2, fileSummary(file).bestOriIndex, end - 1);
    index100(file) = (resp100Attend(file) - resp100Unattend(file)) / (resp100Attend(file) + resp100Unattend(file));
    respOverAttend(file) = fileSummary(file).meanRates(1, fileSummary(file).bestOriIndex, end);
    respOverUnattend(file) = fileSummary(file).meanRates(2, fileSummary(file).bestOriIndex, end);
    indexOver(file) = (respOverAttend(file) - respOverUnattend(file)) / (respOverAttend(file) + respOverUnattend(file));
end
figure(1);
clf;
subplot(2,1,1);
hold on;
plot(resp100Attend, respOverAttend, 'bo');
title('Rate of firing');
xlabel(sprintf('100%% contrast stimulus (median %.1f)', median(resp100Attend)));
ylabel(sprintf('over contrast stimulus (median %.1f)', median(respOverAttend)));
axis square;
h = axis;
limit = max([h(2), h(4)]);
axis([0 limit 0 limit]);
line([0 limit], [0 limit]);
line([median(resp100Attend) median(resp100Attend)], [0 limit], 'Color', 'k', 'LineStyle', '--');
line([0 limit], [median(respOverAttend) median(respOverAttend)], 'Color', 'k', 'LineStyle', '--');
r = corrcoef(resp100Attend, respOverAttend);

text(0.05 * limit, 0.9 * limit, {'correlation coef:' sprintf('  r = %.3f', r(1,2))});

subplot(2,1,2);
hold on;
plot(index100, indexOver, 'bo');
title('Attentional modulation');
xlabel(sprintf('100%% contrast stimulus (mean %.2f)', mean(index100)));
ylabel(sprintf('over contrast stimulus (mean %.2f)', mean(indexOver)));
line([mean(index100) mean(index100)], [-1 1], 'Color', 'k', 'LineStyle', '--');
line([-1 1], [mean(indexOver) mean(indexOver)], 'Color', 'k', 'LineStyle', '--');
axis square;
plot([-1 1], [-1, 1], 'k-');
plot([0 0], [-1, 1], 'k-');
plot([-1 1], [0 0], 'k-');
axis([-1 1 -1 1]);
[h,p] = ttest(index100, indexOver);
text(-0.9, 0.8, {'paired t-test:' sprintf('  p < %.3f', p)});


