function compileSettings;
% compile data on the min/max azimuthDeg, elevationDeg, sigmaDeg, s.f., radius,
% spatial phase, saccade time, reaction time, etc. for all files

global testData;
global plotSpecs;

setDefaultValues;

doPrints = 1;				% set to 1 to make prints
firstPrintFigure = 1;
lastPrintFigure = 2;

plotSpecs.rowGap = 0.025;
plotSpecs.colGap = 0.050;
plotSpecs.leftMargin = 0.15;
plotSpecs.topMargin = 0.15;
plotSpecs.rightMargin = 0.05;
plotSpecs.bottomMargin = 0.05;

fileList = getDataFileList(testData);
fileCount = 1:length(fileList); 
azDegMax = 0;


try
    load([getDataFilePath(testData) 'Summary Data/compileSettings.mat'], 'settingsSummary');
catch
    settingsSummary = [];
end

load([getDataFilePath(testData) 'Summary Data/Summary.mat'], 'fileSummary');
[validSummary] = getValid(fileSummary);

files = length(validSummary);

startFile = 1;
endFile = files;

azDeg = zeros(files, 1);                 % create an empty array to store stimulus values by for each file
elDeg= zeros(files, 1);			
sigmaDeg = zeros(files, 1);
sf = zeros(files, 1);
tf = zeros(files, 1);
sPhase = zeros(files, 1);
tPhase = zeros(files, 1);
tMod = zeros(files, 1);
sMod = zeros(files, 1);
thetaDeg = zeros(files, 1);
phiDeg = zeros(files, 1);
radiusDeg = zeros(files, 1); 

for fileCount = startFile:endFile;                 % creates an array containing all the stimulus values for each file
    file = [];
    gabor = [];
    disp(sprintf('%3.0f of %.0f %s', fileCount, files, validSummary(fileCount).name));
    load ([getDataFilePath(testData) validSummary(fileCount).name]);
    
    oris = file.orientations;
    conts = file.contrasts;
    
    
     for (f = 1:length(fileCount));
        fIndex = fileCount;
       
        azDeg(fIndex, 1) = (file(f).gabor.azimuthDeg);               
        elDeg(fIndex, 1) = (file(f).gabor.elevationDeg);			
        sigmaDeg(fIndex, 1) = (file(f).gabor.sigmaDeg);
        sf(fIndex, 1) = (file(f).gabor.sf);
        tf(fIndex, 1) = (file(f).gabor.tf);
        sPhase(fIndex, 1) = (file(f).gabor.sPhaseDeg);
        tPhase(fIndex, 1) = (file(f).gabor.tPhaseDeg);
        tMod(fIndex, 1) = (file(f).gabor.tModulation);
        sMod(fIndex, 1) = (file(f).gabor.sModulation);
        tDeg(fIndex, 1)= (file(f).gabor.thetaDeg);
        pDeg(fIndex, 1) = (file(f).gabor.phiDeg);
        rDeg(fIndex, 1) = (file(f).gabor.radiusDeg);
     end
          
     for a = 1:length(validSummary)
         azDegMax = max(azDeg);
         azDegMin = min(azDeg);
         elDegMax = max(elDeg);
         elDegMin = min(elDeg);
         sigmaDegMax = max(sigmaDeg);
         sigmaDegMin = min(sigmaDeg);
         sfMax = max(sf);
         sfMin = min(sf);
         tfMax = max(tf);
         tfMin = min(tf);
         sPhaseMax = max(sPhase);
         sPhaseMin = min(sPhase);
         tPhaseMax = max(tPhase);
         tPhaseMin = min(tPhase);
         tModMax = max(tMod);
         tModMin = min(tMod);
         sModMax = max(sMod);
         sModMin = min(sMod);
         tDegMax = max(tDeg);
         tDegMin = min(tDeg);
         pDegMax = max(pDeg);
         pDegMin = min(pDeg);
         rDegMax = max(rDeg);
         rDegMin = min(rDeg);
    end    
        
        
 
    index = 1;
    if (length(settingsSummary) >= index)
        for index = 1:length(settingsSummary)
			if (strcmp(settingsSummary(index).name, fileList(fileCount).name) == 1)
				break;
            else 
                if (index == length(settingsSummary))
                    index = index + 1;
                end
            end
		end
    end
end
        
    settingsSummary(index).name = fileList(fileCount).name;
    settingsSummary(index).createDateNum = datenum(file.createDate);
    settingsSummary(index).meanTargetS = file.medianTargetS;
    settingsSummary(index).maxTargetS = file.maxTargetS;
    settingsSummary(index).oris = oris;
    settingsSummary(index).conts = conts;
    settingsSummary(index).azDeg = azDeg;
    settingsSummary(index).elDeg = elDeg;
    settingsSummary(index).sigmaDeg = sigmaDeg;
    settingsSummary(index).sf = sf;
    settingsSummary(index).tf = tf;
    settingsSummary(index).sPhase = sPhase;
    settingsSummary(index).tPhase = tPhase;
    settingsSummary(index).tMod = tMod;
    settingsSummary(index).sMod = sMod;
    settingsSummary(index).tDeg = tDeg;
    settingsSummary(index).pDeg = pDeg;
    settingsSummary(index).rDeg = rDeg;
    
	
	setUpSettingsFigure(1);
	
	if (doPrints)
		printFigures(firstPrintFigure, lastPrintFigure);
    end


save([getDataFilePath(testData) 'Summary Data/compileSettings.mat'], 'settingsSummary');