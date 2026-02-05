//
// DRFSpikeController.m
// DotsRFMap
//
// Window with summary information about behavioral performance.
//
// Copyright 2006-2026. All rights reserved.
//

#define NoGlobals

#import "DRF.h"
#import "DRFMapStimTable.h"
#import "DRFUtilities.h"
#import "DRFSpikeController.h"
#import <Lablib/LLHeatMapView.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLPointDist.h>
#import <Lablib/LLStandardDataEvents.h>
//#import <Lablib/LLTaskPlugIn.h>

typedef NS_ENUM (long, PlotType) {kDirectionPlot = 0, kSpeedPlot, kRadiusPlot, kNumPlots};

#define kButtonHeightPix    25
#define kContentHeightPix   ((kPlotHeightPix + kMarginPix) + kMarginPix)
#define kContentWidthPix    ((kPlotHeightPix + kMarginPix) * (kNumPlots + 1) + kMarginPix)
#define kLabelHeightPix     16
#define kMarginPix          10
#define kMaxSpikeMS         10000
#define kPlotHeightPix      250
#define kPlotWidthPix       250

@interface DRFSpikeController()
@end

@implementation DRFSpikeController
{
    NSString        *dirValuesString;
    NSMutableArray<LLPointDist *> *fits[kNumPlots];        // LLPointDist for plotting fit rate functions
    LLHeatMapView   *heatMap;
    NSMutableArray  *heatMapRates;                          // LLNormDist for plotting heat map
    NSString        *heatMapXValuesString;
    NSString        *heatMapYValuesString;
    MapSettings     mapSettings;
    long photodiodeTime;
    NSMutableArray<LLNormDist *> *rates[kNumPlots];          // LLNormDist for plotting rate functions
    LLPlotView      *ratePlots[kNumPlots];
    NSMutableArray<NSValue *>  *stimDescs;
    long            stimDurMS;
    short           trialSpikes[kMaxSpikeMS];
    NSMutableArray  *xAxisLabels[kNumPlots];     // Strings of labels for plot x axes
    NSMutableArray  *xHMAxisLabels;
    NSMutableArray  *yHMAxisLabels;
}

long plotMaxValues[kNumPlots] = {kMaxDirValues, kMaxSpeedValues, kMaxRadiusValues};
NSString *plotLabels[kNumPlots] = {@"Direction (deg)", @" Speed (deg/s)", @"Radius (deg)"};

- (void)checkParams;
{
    MapParams *pParam[kNumPlots] = {&mapSettings.directionDeg, &mapSettings.speedDPS, &mapSettings.radiusDeg};

    if (mapSettings.azimuthDeg.n == 0) {                   // not initialized yet
        return;
    }
    BOOL dirty = NO;
    // Then make any adjustments needed to the stimulus setting display for each spike
    MapParams *pPtr = &mapSettings.azimuthDeg;
    // Check for changes needed on heat map
    if (pPtr->n != heatMap.plotXPoints || pPtr->maxValue != heatMap.xMaxValue || pPtr->minValue != heatMap.xMinValue) {
        heatMap.plotXPoints = pPtr->n;
        heatMap.xMaxValue = pPtr->n - 1;
        heatMap.xMinValue = 0;
        heatMapXValuesString = [self changeHMAxis:*pPtr labelArray:xHMAxisLabels stringPrefix:@"xx"];
        dirty = YES;
    }
    pPtr = &mapSettings.elevationDeg;
    if (pPtr->n != heatMap.plotYPoints || pPtr->maxValue != heatMap.yMaxValue || pPtr->minValue != heatMap.yMinValue) {
        heatMap.plotYPoints = pPtr->n;
        heatMap.yMaxValue = pPtr->n - 1;
        heatMap.yMinValue = 0;
        heatMapYValuesString = [self changeHMAxis:*pPtr labelArray:yHMAxisLabels stringPrefix:@"yy"];
        dirty = YES;
    }
    
    // Check for changes needed on other plots
    for (PlotType plotIndex = kDirectionPlot; plotIndex < kNumPlots; plotIndex++) {
        pPtr = pParam[plotIndex];
        if (pPtr->n != ratePlots[plotIndex].numPoints ||
                                        pPtr->maxValue != ratePlots[plotIndex].xMaxDisplayValue ||
                                        pPtr->minValue != ratePlots[plotIndex].xMinDisplayValue) {
            [self changeXAxis:plotIndex];
            dirty = YES;
        }
    }
    if (dirty) {
        [self reset:[NSData data] eventTime:@0L];
    }
}

- (NSString *)changeHMAxis:(MapParams)params labelArray:(NSMutableArray *)labels  stringPrefix:(NSString *)prefix;
{
    [labels removeAllObjects];
    NSString *matString = [NSString stringWithFormat:@"%@ = [", prefix];
    for (long index = 0; index < params.n; index++) {
        double stimValue;
        if (params.n < 2) {
            stimValue = params.minValue;
        }
        else {
            stimValue = params.minValue + index * (params.maxValue - params.minValue) / (params.n - 1);
        }
        NSString *string = [NSString stringWithFormat:@"%.*f", [LLTextUtil precisionForValue:stimValue significantDigits:2],
                  stimValue];
        if ((params.n >= 6) && ((index % 2) == (params.n % 2))) {
            [labels addObject:@""];
        }
        else {
            [labels addObject:string];
        }
        matString = [matString stringByAppendingString:[NSString stringWithFormat:@"%.2f, ", stimValue]];
    }
    return [matString stringByAppendingString:@"];"];  // return closed off the matlab string
}

- (void)changeXAxis:(PlotType)plotIndex;
{
    MapParams pParam[kNumPlots] = {mapSettings.directionDeg, mapSettings.speedDPS, mapSettings.radiusDeg};

    LLPlotView *plot = ratePlots[plotIndex];
    MapParams params = pParam[plotIndex];
    
    plot.numPoints = params.n;
    [plot setXMin:0 xMax:params.n - 1];
    [xAxisLabels[plotIndex] removeAllObjects];
    NSString *matString = @"x = [";
    for (long index = 0; index < params.n; index++) {
        double stimValue;
        if (params.n < 2) {
            stimValue = params.minValue;
        }
        else {
            if (plotIndex == kSpeedPlot) {
                stimValue = params.minValue * (powf(params.maxValue / params.minValue, (float)index / (params.n - 1)));
            }
            else {
                stimValue = params.minValue + index * (params.maxValue - params.minValue) / (params.n - 1);
            }
        }
        NSString *string = [NSString stringWithFormat:@"%.*f", [LLTextUtil precisionForValue:stimValue significantDigits:2],
                  stimValue];
        if ((params.n >= 6) && ((index % 2) == (params.n % 2))) {
            [xAxisLabels[plotIndex] addObject:@""];
        }
        else {
            [xAxisLabels[plotIndex] addObject:string];
        }
        matString = [matString stringByAppendingString:[NSString stringWithFormat:@"%.2f, ", stimValue]];
    }
    if (plotIndex == kDirectionPlot) {
        dirValuesString = [matString stringByAppendingString:@"];"];
    }
}

- (NSString *)fitDirFunction;
{
    NSString *returnString = @"";
    
    if (self.matlabEngine == nil || mapSettings.directionDeg.n <= 1) {
        return returnString;
    }
    
    // make the rates string as a command for Matlab
    NSString *dirRatesString = @"y = [";
    for (long dIndex = 0; dIndex < mapSettings.directionDeg.n; dIndex++) {
        LLNormDist *theDist = rates[kDirectionPlot][dIndex];
        if (theDist.n < 1) {                    // quit if any direction hasn't been tested
            return returnString;
        }
        dirRatesString = [dirRatesString stringByAppendingFormat:@" %.3f,", theDist.mean];
    }
    dirRatesString = [dirRatesString stringByAppendingString:@"];"];
    
    // make the commands to Matlab and collect the response
    [self.matlabEngine evalString:dirValuesString];
    [self.matlabEngine evalString:dirRatesString];
    NSString *string = [self.matlabEngine evalString:@"[p, yFit] = vonMisesParams(x, y)"];
    
    // parse the Matlab response
    NSRange theRange = [string rangeOfString:@"{["];
    if (theRange.location == NSNotFound) {
        return returnString;
    }
    string = [string substringFromIndex:theRange.location];
    // extract the preferred direction
    NSScanner *scanner = [NSScanner scannerWithString:string];
    NSCharacterSet *numbers = [NSCharacterSet characterSetWithCharactersInString:@"0123456789-."];
    [scanner scanUpToCharactersFromSet:numbers intoString:NULL];
    NSString *numberString;
    if (![scanner scanCharactersFromSet:numbers intoString:&numberString]) {
        return returnString;
    }
    float prefDirDeg = [numberString floatValue];
    prefDirDeg += (prefDirDeg >= 0.0) ? 0.0 : 360.0;
    
    // extract the rsquared, which is the fifth and final entry in the cell array text
    theRange = [string rangeOfString:@"{[" options:NSBackwardsSearch];
    scanner = [NSScanner scannerWithString:[string substringFromIndex:theRange.location]];
    [scanner scanUpToCharactersFromSet:numbers intoString:NULL];
    if (![scanner scanCharactersFromSet:numbers intoString:&numberString]) {
        return returnString;
    }
    float rSquared = [numberString floatValue];
    returnString = [NSString stringWithFormat:@"Peak %.0f°, r^2 %.2f ", prefDirDeg, rSquared];
    
    // compile the fitted values into the fit plot
    theRange = [string rangeOfString:@"yFit = "];
    scanner = [NSScanner scannerWithString:[string substringFromIndex:theRange.location]];
    [scanner scanUpToCharactersFromSet:numbers intoString:NULL];
    for (long index = 0; ; index++) {
        if (![scanner scanCharactersFromSet:numbers intoString:&numberString]) {
            break;
        }
        LLPointDist *theDist = fits[kDirectionPlot][index];
        [theDist addValue:[numberString floatValue]];
    }
               
    return returnString;
}

- (NSString *)fitRFFunction;
{
    NSString *returnString = @"";
    
    if (self.matlabEngine == nil || (mapSettings.azimuthDeg.n <= 1 && mapSettings.elevationDeg.n <= 1)) {
        return returnString;
    }
    
    // make the rates string as a command for Matlab
    NSString *ratesString = @"zz = [";
    for (long eIndex = 0; eIndex < mapSettings.elevationDeg.n; eIndex++) {
        for (long aIndex = 0; aIndex < mapSettings.azimuthDeg.n; aIndex++) {
            NSArray<LLNormDist *> *eleArray = heatMapRates[aIndex];
            LLNormDist *theDist = eleArray[eIndex];
            if (theDist.n < 1) {                    // quit if any location hasn't been tested
                return returnString;
            }
            ratesString = [ratesString stringByAppendingFormat:@" %.3f,", theDist.mean];
        }
        ratesString = [ratesString stringByAppendingString:@";"];
    }
    ratesString = [ratesString stringByAppendingString:@"];"];

    // make the commands to Matlab and collect the response
    [self.matlabEngine evalString:heatMapXValuesString];
    [self.matlabEngine evalString:heatMapYValuesString];
    [self.matlabEngine evalString:ratesString];
    NSString *string = [self.matlabEngine evalString:@"[x0, y0, r2] = gaussian2DParams(xx, yy, zz)"];

    // parse the Matlab response
    NSString *returnKeys[3] = {@"x0 = ", @"y0 = ", @"r2 = "};
    float returnResults[3];
    NSString *numberString;
    NSCharacterSet *numbers = [NSCharacterSet characterSetWithCharactersInString:@"0123456789-."];
    for (long index = 0; index < 3; index++) {
        NSRange theRange = [string rangeOfString:returnKeys[index]];
        if (theRange.location == NSNotFound) {
            return returnString;
        }
        NSScanner *scanner = [NSScanner scannerWithString:
                                            [string substringFromIndex:theRange.location + theRange.length]];
        [scanner scanUpToCharactersFromSet:numbers intoString:NULL];    // pass over the key text
        if (![scanner scanCharactersFromSet:numbers intoString:&numberString]) {
            return returnString;
        }
        returnResults[index] = [numberString floatValue];

    }
    returnString = [NSString stringWithFormat:@"Azi %.1f Ele %.1f, r2 = %.2f",
                                            returnResults[0], returnResults[1], returnResults[2]];
    return returnString;
}

- (instancetype) init;
{
    if ((self = [super initWithWindowNibName:@"DRFSpikeController"]) != nil) {
    }
    return self;
}

- (void)mouseDown:(NSEvent *)theEvent;
{
    for (PlotType plotIndex = kDirectionPlot; plotIndex < kNumPlots; plotIndex++) {
        [ratePlots[plotIndex] mouseDown:theEvent];
    }
}

- (void) windowDidLoad;
{
    long index, eleIndex, aziIndex;
    
    NSColor *grayColor = [NSColor colorWithCalibratedRed:0.7 green:0.7 blue:0.7 alpha:1.0];
    NSColor *greenColor = [NSColor colorWithCalibratedRed:0.0 green:0.7 blue:0.0 alpha:1.0];
//    NSColor *plotColors[] = {greenColor, grayColor};

    [super windowDidLoad];
    stimDescs = [[NSMutableArray alloc] init];
    NSView *documentView = scrollView.documentView;
    documentView.frame = NSMakeRect(0, 0, kContentWidthPix, kContentHeightPix);
    [super setBaseMaxContentSize:NSMakeSize(kContentWidthPix, kContentHeightPix)];
        
    // Initialize the heat map plot for azimuth and elevation
    heatMap = [[LLHeatMapView alloc] initWithFrame:NSMakeRect(kMarginPix, kMarginPix, kPlotWidthPix, kPlotHeightPix)];
    heatMapRates = [[NSMutableArray alloc] init];
    for (aziIndex = 0; aziIndex < kMaxAziValues; aziIndex++ ) {
        NSMutableArray *theArray = [[NSMutableArray alloc] init];
        for (eleIndex = 0; eleIndex < kMaxEleValues; eleIndex++) {
            [theArray addObject:[[LLNormDist alloc] init]];
        }
        [heatMapRates addObject:theArray];
    }
    heatMap.plotValues = heatMapRates;
    xHMAxisLabels = [[NSMutableArray alloc] init];
    [heatMap setXTickLabels:xHMAxisLabels];
    yHMAxisLabels = [[NSMutableArray alloc] init];
    [heatMap setYTickLabels:yHMAxisLabels];
    [heatMap setXAxisLabel:@"Azimuth"];
    [heatMap setYAxisLabel:@"Elevation"];
    [documentView addSubview:heatMap];
    
    // Initialize the spike rate plots
    LLViewScale *plotScaling = [[LLViewScale alloc] init];
    for (PlotType plotIndex = kDirectionPlot; plotIndex < kNumPlots; plotIndex++) {
        ratePlots[plotIndex] = [[LLPlotView alloc] initWithFrame:NSMakeRect(
                    kMarginPix + (plotIndex + 1) * (kMarginPix + kPlotHeightPix), kMarginPix,
                    kPlotWidthPix, kPlotHeightPix) scaling:plotScaling];
        xAxisLabels[plotIndex] = [[NSMutableArray alloc] init];
        [ratePlots[plotIndex] setXAxisTickLabels:xAxisLabels[plotIndex]];
        [ratePlots[plotIndex] setXAxisLabel:plotLabels[plotIndex]];
        rates[plotIndex] = [[NSMutableArray alloc] init];
        fits[plotIndex] = [[NSMutableArray alloc] init];
        for (index = 0; index < plotMaxValues[plotIndex]; index++) {
            [rates[plotIndex] addObject:[[LLNormDist alloc] init]];
            [fits[plotIndex] addObject:[[LLPointDist alloc] init]];
        }
        [ratePlots[plotIndex] addPlot:fits[plotIndex] plotColor:grayColor];
        [ratePlots[plotIndex] addPlot:rates[plotIndex] plotColor:greenColor];
        [documentView addSubview:ratePlots[plotIndex]];
    }
    [self checkParams];
}

- (float)floatFromMatlab:(NSString *)matlabCommand;
{
    NSString *dispCommand = [NSString stringWithFormat:@"disp(%@)", matlabCommand];
    NSString *matStr = [self.matlabEngine evalString:dispCommand];
    matStr = [matStr substringFromIndex:4];                             // remove ">>  " matlab prefix
    return atof(matStr.UTF8String);
}
- (void)mapStimDurationMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&stimDurMS length:sizeof(long)];
}

- (void)mapSettings:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&mapSettings length:sizeof(MapSettings)];
    [self checkParams];
}

- (void)photodiodeTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&photodiodeTime length:sizeof(long)];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    heatMap.scale.height = 10;                    // Reset scaling as well
    for (long aziIndex = 0; aziIndex < kMaxAziValues; aziIndex++ ) {
        [heatMapRates[aziIndex] makeObjectsPerformSelector:@selector(clear)];
    }
    heatMap.needsDisplay = YES;
    for (PlotType plotIndex = kDirectionPlot; plotIndex < kNumPlots; plotIndex++) {
        [rates[plotIndex] makeObjectsPerformSelector:@selector(clear)];
        [fits[plotIndex] makeObjectsPerformSelector:@selector(clear)];
        ratePlots[plotIndex].scale.height = 10;    // Reset scaling as well
        ratePlots[plotIndex].needsDisplay = YES;
   }
}

- (void)spike:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    TimestampData spikeData;
    [eventData getBytes:&spikeData length:sizeof(TimestampData)];
    if (spikeData.time >= 0 && spikeData.time < kMaxSpikeMS) {
        trialSpikes[spikeData.time]++;
    }
}

- (void)stimDesc:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    StimDesc stimDesc;
    
    [eventData getBytes:&stimDesc length:sizeof(StimDesc)];
    [stimDescs addObject:[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]];
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    photodiodeTime = 0;
    [stimDescs removeAllObjects];
    for (long bin = 0; bin < kMaxSpikeMS; bin++) {
        trialSpikes[bin] = 0;
    }
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode;
    StimDesc stimDesc;
    // These pointers must line up with the plotLabels in -windowDidLoad
    long *pIndices[kNumPlots] = {&stimDesc.directionIndex, &stimDesc.speedIndex, &stimDesc.radiusIndex};
    long minCounts[kNumPlots] = {0, 0, 0};
    
    // scan each stimDesc and update rate counts for each of the plots
    [eventData getBytes:&eotCode length:sizeof(long)];
    for (NSValue *value in stimDescs) {                // For each stimulus on the assigned side
        [value getValue:&stimDesc];
        long startTimeMS = photodiodeTime + stimDesc.frameRendered * 1000.0 / stimDesc.frameRateHz;
        long stopTimeMS = startTimeMS + (stimDesc.stimOffFrame - stimDesc.stimOnFrame) * 1000.0 / stimDesc.frameRateHz;
        if (startTimeMS < 0 || stopTimeMS >= kMaxSpikeMS) {
            continue;
        }
        long spikeCount = 0;
        for (long bin = startTimeMS; bin < stopTimeMS; bin++) {
            spikeCount += trialSpikes[bin];
        }
        // Do the linear plots (dir, contrast, etc)
        for (PlotType plotIndex = kDirectionPlot; plotIndex < kNumPlots; plotIndex++) {
            [rates[plotIndex][*pIndices[plotIndex]] addValue:spikeCount * 1000.0 / stimDurMS];
            minCounts[plotIndex] = [rates[plotIndex][*pIndices[plotIndex]] n];
        }
        
        [heatMapRates[stimDesc.azimuthIndex][stimDesc.elevationIndex]
         addValue:spikeCount * 1000.0 / stimDurMS];
    }
    
    // put the titles on the line plots, fitting the direction function as appropriate
    for (PlotType plotIndex = kDirectionPlot; plotIndex < kNumPlots; plotIndex++) {
        MapParams *pParam[kNumPlots] = {&mapSettings.directionDeg, &mapSettings.speedDPS, &mapSettings.radiusDeg};
        NSString *fitString = @"";
        if (plotIndex == kDirectionPlot && eotCode == kEOTCorrect) {
            fitString = [self fitDirFunction];
        }
        long minN = LONG_MAX;
        for (long value = 0; value < pParam[plotIndex]->n; value++) {
            LLNormDist *theDist = rates[plotIndex][value];
            minN = MIN(minN, theDist.n);
            [ratePlots[plotIndex] setTitle:[NSString stringWithFormat:@"%@(n >= %ld)", fitString,
                                            minCounts[plotIndex]]];
            ratePlots[plotIndex].needsDisplay = YES;
        }
    }
    long minN = LONG_MAX;
    float minRate = FLT_MAX;
    float maxRate = FLT_MIN;
    for (long aziIndex = 0; aziIndex < mapSettings.azimuthDeg.n; aziIndex++) {
        NSArray *eleArray = heatMapRates[aziIndex];
        for (long eleIndex = 0; eleIndex < mapSettings.elevationDeg.n; eleIndex++) {
            minN = MIN(minN, [eleArray[eleIndex] n]);
            float meanRate = [eleArray[eleIndex] mean];
            minRate = MIN(minRate, meanRate);
            maxRate = MAX(maxRate, meanRate);
        }
    }
    if (eotCode == kEOTCorrect) {
        NSString *returnString = [self fitRFFunction];
        heatMap.title = [NSString stringWithFormat:@"%@ %.1f sp/s (n = %ld)",
                         returnString, maxRate, minN];
    }
    else {
        heatMap.title = [NSString stringWithFormat:@"Peak %.1f sp/s (n >= %ld)", maxRate, minN];
    }
    heatMap.needsDisplay = YES;

}

@end
