function nextFig = plotTimeHists(nextFig, plotSpecs, files, hists, fileMeanRates);

global times;

hists = hists ./ files;
temp = mean(fileMeanRates);
meanRates = squeeze(temp(1,:,:,:));
temp = std(fileMeanRates);
seRates = squeeze(temp(1,:,:,:)) / sqrt(files);

for t = 2:plotSpecs.cols:times
	setUpPopFigure(nextFig, plotSpecs, files);
	nextFig = nextFig + 1;
	plotTimeHistPage(plotSpecs, t, hists, meanRates, seRates);
end