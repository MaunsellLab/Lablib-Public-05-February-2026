function [allPartCor bestPartCor nullPartCor, allSEZ, bestSEZ, nullSEZ] =...
                    compilePartialCorr(validFitSummary, fileSummary);

% compile a matrix of partial correlations for different response models

files = length(validFitSummary);

% 3 by 3 matrix is the partial correlation of 1 of 3 functions with 1 of 3
% held fixed

allPartCor = zeros(3, 3, files);
bestPartCor = zeros(3, 3, files);
nullPartCor = zeros(3, 3, files);

for file = 1:length(validFitSummary);
    allPartCor(1:3, 1:3, file) = onePartialSet(validFitSummary(file).AllOri.Corr);
    bestPartCor(1:3, 1:3, file) = onePartialSet(validFitSummary(file).BestOri.Corr);
    nullPartCor(1:3, 1:3, file) = onePartialSet(validFitSummary(file).NullOri.Corr);
    display(sprintf('%s contrast %f activity %f', validFitSummary(file).name,...
        bestPartCor(1, 2, file), bestPartCor(2, 1, file)));
 
% get the se of the Z transform of correlation (Fisher's r to Z transform

   df = contrastsForFile(validFitSummary(file).name, fileSummary) - 3;
   allSEZ(1:3, 1:3, file) = makeSEZ(allPartCor(:, :, file), df);
   bestSEZ(1:3, 1:3, file) = makeSEZ(bestPartCor(:, :, file), df);
   nullSEZ(1:3, 1:3, file) = makeSEZ(nullPartCor(:, :, file), df);
end


function partCorSet = onePartialSet(corr)

partCorSet = zeros(3, 3);

for f = 1:3             % three types of partial correlation
    for h = 1:3         % taking out the contribution of the other three
        if (f == h)     % no partial correlation with ourselves 
            continue;
        end
        fCorr = corr(1, f + 1);         % simple corr data with function f
        hCorr = corr(1, h + 1);         % simple corr data with function h
        fhCorr = corr(f + 1, h + 1);    % simple corr function f with function h
        partCorSet(f, h) = (fCorr - hCorr * fhCorr) / ...
                sqrt((1.0 - hCorr^2) * (1.0 - fhCorr^2));
    end
end

function contrasts = contrastsForFile(name, fileSummary);

contrasts = 0;
for f = 1:length(fileSummary)
    if (strcmp(name, fileSummary(f).name))
        contrasts = fileSummary(f).conts;
        if (fileSummary(f).overContrast > 0) 
            contrasts = contrasts - 1;
        end
        break;
    end
end

function SEZ = makeSEZ(pCorr, df);

SEZ = zeros(3, 3);
for f = 1:3
    for h = 1:3
        if (f == h)
            continue;
        end
        SEZ(f,h) = (0.5 * log((1 + pCorr(f,h)) / (1 - pCorr(f,h)))) / sqrt(1 / df);
    end
end
