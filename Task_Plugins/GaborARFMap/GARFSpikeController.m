//
// GARFSpikeController.m
// GaborARFMap
//
// Window with summary information about behavioral performance.
//
// Copyright 2006-2026. All rights reserved.
//

#define NoGlobals

#import "GARF.h"
#import "GARFMapStimTable.h"
#import "GARFUtilities.h"
#import "GARFSpikeController.h"
#import <Lablib/LLHeatMapView.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLStandardDataEvents.h>

#define kButtonHeightPix    25
#define kContentHeightPix   ((kPlotHeightPix + kMarginPix) * kNumSpikeChannels + kMarginPix)
#define kContentWidthPix    ((kPlotHeightPix + kMarginPix) * (kNumPlots + 1) + kLeftMarginPix)
#define kLabelHeightPix     16
#define kLeftMarginPix      125
#define kMarginPix          10
#define kPlotHeightPix      250
#define kPlotWidthPix       250

LLHeatMapView   *heatMaps[kNumSpikeChannels];
NSMutableArray  *heatMapRates[kNumSpikeChannels];             // LLNormDist for plotting
MapSettings     mapSettings[kNumSpikeChannels];
NSMutableArray  *rates[kNumSpikeChannels][kNumPlots];          // LLNormDist for plotting
LLPlotView      *ratePlots[kNumSpikeChannels][kNumPlots];
NSMutableArray  *stimDescs[kNumSpikeChannels];
short           trialSpikes[kNumSpikeChannels][kMaxSpikeMS];
NSMutableArray  *xAxisLabels[kNumSpikeChannels][kNumPlots];
NSMutableArray  *xHMAxisLabels[kNumSpikeChannels];
NSMutableArray  *yHMAxisLabels[kNumSpikeChannels];

// The entries here must line up with the entries in PlotTypes
long plotMaxValues[] = {kMaxDirValues, kMaxConValues, kMaxTFValues, kMaxSFValues, kMaxSigValues, kMaxSigValues, kMaxTIValues};
NSString *plotLabels[] =
            {@"Direction (deg)", @" Contrast (%)", @"Temp. Freq. (Hz)", @"Spatial Freq. (CPD)", @"Sigma (deg)", @"Tone Int. (a.u.)"};

@interface GARFSpikeController()

@property long photodiodeTime;
@property StimForSpike spike0Stim;
@property StimForSpike spike1Stim;
@property long stimDurMS;

@end

@implementation GARFSpikeController

- (void)checkParams;
{
    long spikeIndex, plotIndex;
    BOOL dirty = NO;

    MapParams *pPtr, *pParam[kNumSpikeChannels][kNumPlots] = {
        {&mapSettings[0].directionDeg, &mapSettings[0].contrastPC, &mapSettings[0].temporalFreqHz,
            &mapSettings[0].spatialFreqCPD, &mapSettings[0].sigmaDeg, &mapSettings[0].toneIntensity},
        {&mapSettings[1].directionDeg, &mapSettings[1].contrastPC, &mapSettings[1].temporalFreqHz,
            &mapSettings[1].spatialFreqCPD, &mapSettings[1].sigmaDeg, &mapSettings[1].toneIntensity}};
    static long previousSpike0Stim = -1;
    static long previousSpike1Stim = -1;

    if (mapSettings[0].azimuthDeg.n == 0) {                   // not initialized yet
        return;
    }
    // First update which stimulus set each spike is using
    if (self.spike0Stim != previousSpike0Stim || self.spike1Stim != previousSpike1Stim) {
        previousSpike0Stim = self.spike0Stim;
        previousSpike1Stim = self.spike1Stim;
        dirty = YES;
    }
    // Then make any adjustments needed to the stimulus setting display for each spike
    StimForSpike stimForSpike[kSpikeStims] = {self.spike0Stim, self.spike1Stim};
    for (spikeIndex = 0; spikeIndex < kNumSpikeChannels; spikeIndex++) {
        pPtr = &mapSettings[stimForSpike[spikeIndex]].azimuthDeg;
        // Check for changes needed on heat map
        if (pPtr->n != heatMaps[spikeIndex].plotXPoints ||
                        pPtr->maxValue != heatMaps[spikeIndex].xMaxValue ||
                        pPtr->minValue != heatMaps[spikeIndex].xMinValue) {
            heatMaps[spikeIndex].plotXPoints = pPtr->n;
            heatMaps[spikeIndex].xMaxValue = pPtr->n - 1;
            heatMaps[spikeIndex].xMinValue = 0;
            [self changeHMAxis:heatMaps[spikeIndex] withSettings:*pPtr labelArray:xHMAxisLabels[spikeIndex]];
            dirty = YES;
        }
        pPtr = &mapSettings[stimForSpike[spikeIndex]].elevationDeg;
        if (pPtr->n != heatMaps[spikeIndex].plotYPoints ||
                        pPtr->maxValue != heatMaps[spikeIndex].yMaxValue ||
                        pPtr->minValue != heatMaps[spikeIndex].yMinValue) {
            heatMaps[spikeIndex].plotYPoints = pPtr->n;
            heatMaps[spikeIndex].yMaxValue = pPtr->n - 1;
            heatMaps[spikeIndex].yMinValue = 0;
            [self changeHMAxis:heatMaps[spikeIndex] withSettings:*pPtr labelArray:yHMAxisLabels[spikeIndex]];
            dirty = YES;
        }
        // Check for changes needed on other plots
        for (plotIndex = 0; plotIndex < kNumPlots; plotIndex++) {
            pPtr = pParam[stimForSpike[spikeIndex]][plotIndex];
            if (pPtr->n != ratePlots[spikeIndex][plotIndex].numPoints ||
                                            pPtr->maxValue != ratePlots[spikeIndex][plotIndex].xMaxDisplayValue ||
                                            pPtr->minValue != ratePlots[spikeIndex][plotIndex].xMinDisplayValue) {
                [self changeXAxis:ratePlots[spikeIndex][plotIndex] withSettings:*pPtr
                                            labelArray:xAxisLabels[spikeIndex][plotIndex]];
                dirty = YES;
            }
        }
    }
    if (dirty) {
        [self reset:[NSData data] eventTime:@0L];
    }
}

- (void)changeHMAxis:(LLHeatMapView *)plot withSettings:(MapParams)params labelArray:(NSMutableArray *)labels;
{
    long index;
    double stimValue;
    NSString *string;
    
    [labels removeAllObjects];
    for (index = 0; index < params.n; index++) {
        if (params.n < 2) {
            stimValue = params.minValue;
        }
        else {
            stimValue = params.minValue + index * (params.maxValue - params.minValue) / (params.n - 1);
        }
        string = [NSString stringWithFormat:@"%.*f", [LLTextUtil precisionForValue:stimValue significantDigits:2],
                  stimValue];
        if ((params.n >= 6) && ((index % 2) == (params.n % 2))) {
            [labels addObject:@""];
        }
        else {
            [labels addObject:string];
        }
    }
}

- (void)changeXAxis:(LLPlotView *)plot withSettings:(MapParams)params labelArray:(NSMutableArray *)labels;
{
    long index;
    double stimValue;
    NSString *string;
    
    plot.numPoints = params.n;
    [plot setXMin:0 xMax:params.n - 1];
    [labels removeAllObjects];
    for (index = 0; index < params.n; index++) {
        if (params.n < 2) {
            stimValue = params.minValue;
        }
        else {
            stimValue = params.minValue + index * (params.maxValue - params.minValue) / (params.n - 1);
        }
        string = [NSString stringWithFormat:@"%.*f", [LLTextUtil precisionForValue:stimValue significantDigits:2],
                  stimValue];
        if ((params.n >= 6) && ((index % 2) == (params.n % 2))) {
            [labels addObject:@""];
        }
        else {
            [labels addObject:string];
        }
    }
}

- (instancetype) init;
{
    if ((self = [super initWithWindowNibName:@"GARFSpikeController"]) != nil) {
    }
    return self;
}

- (void)mouseDown:(NSEvent *)theEvent;
{
    for (long spikeIndex = 0; spikeIndex < kNumSpikeChannels; spikeIndex++) {
        for (long plotIndex = 0; plotIndex < kNumPlots; plotIndex++) {
            [ratePlots[spikeIndex][plotIndex] mouseDown:theEvent];
        }
    }
}

- (void) windowDidLoad;
{
    long index, eleIndex, aziIndex, spikeIndex, plotIndex;
    NSMutableArray *theArray;
    
    NSColor *grayColor = [NSColor colorWithCalibratedRed:0.7 green:0.7 blue:0.7 alpha:1.0];
    NSColor *greenColor = [NSColor colorWithCalibratedRed:0.0 green:0.7 blue:0.0 alpha:1.0];
    NSColor *brownColor = [NSColor colorWithCalibratedRed:0.6 green:0.4 blue:0.2 alpha:1.0];
    NSColor *plotColors[] = {greenColor, brownColor, grayColor};

    [super windowDidLoad];
    for (index = 0; index < kNumSpikeChannels; index++) {
        stimDescs[index] = [[NSMutableArray alloc] init];
    }
    NSView *documentView = scrollView.documentView;
    documentView.frame = NSMakeRect(0, 0, kContentWidthPix, kContentHeightPix);
    [super setBaseMaxContentSize:NSMakeSize(kContentWidthPix, kContentHeightPix)];
        
    // Position the labels and pop-up buttons
    CGFloat labelYPix = kMarginPix + 2 * kPlotHeightPix - kLabelHeightPix;
    [self.spike0Label setFrameOrigin:NSMakePoint(kMarginPix, labelYPix)];
    [self.spike0StimButton setFrameOrigin:NSMakePoint(kMarginPix, labelYPix - kMarginPix - kButtonHeightPix)];
    labelYPix -= kPlotHeightPix;
    [self.spike1Label setFrameOrigin:NSMakePoint(kMarginPix, labelYPix)];
    [self.spike1StimButton setFrameOrigin:NSMakePoint(kMarginPix, labelYPix - kMarginPix - kButtonHeightPix)];
    
    // Initialize the spike rate plots
    for (spikeIndex = 0; spikeIndex < kNumSpikeChannels; spikeIndex++) {
        heatMaps[spikeIndex] = [[LLHeatMapView alloc] initWithFrame:NSMakeRect(kLeftMarginPix,
                                kMarginPix + (1 - spikeIndex) * (kMarginPix + kPlotHeightPix),
                                kPlotWidthPix, kPlotHeightPix)];
        heatMapRates[spikeIndex] = [[NSMutableArray alloc] init];
        for (aziIndex = 0; aziIndex < kMaxAziValues; aziIndex++ ) {
            theArray = [[NSMutableArray alloc] init];
            for (eleIndex = 0; eleIndex < kMaxEleValues; eleIndex++) {
                [theArray addObject:[[LLNormDist alloc] init]];
            }
            [heatMapRates[spikeIndex] addObject:theArray];
        }
        heatMaps[spikeIndex].plotValues = heatMapRates[spikeIndex];
        xHMAxisLabels[spikeIndex] = [[NSMutableArray alloc] init];
        [heatMaps[spikeIndex] setXTickLabels:xHMAxisLabels[spikeIndex]];
        yHMAxisLabels[spikeIndex] = [[NSMutableArray alloc] init];
        [heatMaps[spikeIndex] setYTickLabels:yHMAxisLabels[spikeIndex]];
        [heatMaps[spikeIndex] setXAxisLabel:[NSString stringWithFormat:@"Spike %ld Azimuth", spikeIndex]];
        [heatMaps[spikeIndex] setYAxisLabel:[NSString stringWithFormat:@"Spike %ld Elevation", spikeIndex]];
        [documentView addSubview:heatMaps[spikeIndex]];
        LLViewScale *plotScaling = [[LLViewScale alloc] init];
        for (plotIndex = 0; plotIndex < kNumPlots; plotIndex++) {
            ratePlots[spikeIndex][plotIndex] = [[LLPlotView alloc] initWithFrame:NSMakeRect(
                        kLeftMarginPix + (plotIndex + 1) * (kMarginPix + kPlotHeightPix),
                        kMarginPix + (1 - spikeIndex) * (kMarginPix + kPlotHeightPix),
                        kPlotWidthPix, kPlotHeightPix) scaling:plotScaling];
            xAxisLabels[spikeIndex][plotIndex] = [[NSMutableArray alloc] init];
            [ratePlots[spikeIndex][plotIndex] setXAxisTickLabels:xAxisLabels[spikeIndex][plotIndex]];
            [ratePlots[spikeIndex][plotIndex] setXAxisLabel:
                [NSString stringWithFormat:@"Spike %ld %@", spikeIndex, plotLabels[plotIndex]]];
            rates[spikeIndex][plotIndex] = [[NSMutableArray alloc] init];
            for (index = 0; index < plotMaxValues[plotIndex]; index++) {
                [rates[spikeIndex][plotIndex] addObject:[[LLNormDist alloc] init]];
            }
            [ratePlots[spikeIndex][plotIndex] addPlot:rates[spikeIndex][plotIndex] plotColor:plotColors[spikeIndex]];
            [documentView addSubview:ratePlots[spikeIndex][plotIndex]];
        }
    }
    [self checkParams];
}

- (void)mapStimDurationMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_stimDurMS length:sizeof(long)];
}

- (void)map0Settings:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&mapSettings[0] length:sizeof(MapSettings)];
    // don't checkParams here - wait for map1Settings, which will always follow map0Settings
}

- (void)map1Settings:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&mapSettings[1] length:sizeof(MapSettings)];
    [self checkParams];
}

- (void)photodiodeTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_photodiodeTime length:sizeof(long)];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long spikeIndex, plotIndex, aziIndex;
    
    for (spikeIndex = 0; spikeIndex < kNumSpikeChannels; spikeIndex++) {
        heatMaps[spikeIndex].scale.height = 10;                    // Reset scaling as well
        for (aziIndex = 0; aziIndex < kMaxAziValues; aziIndex++ ) {
            [heatMapRates[spikeIndex][aziIndex] makeObjectsPerformSelector:@selector(clear)];
        }
        heatMaps[spikeIndex].needsDisplay = YES;
        for (plotIndex = 0; plotIndex < kNumPlots; plotIndex++) {
            [rates[spikeIndex][plotIndex] makeObjectsPerformSelector:@selector(clear)];
            ratePlots[spikeIndex][plotIndex].scale.height = 10;    // Reset scaling as well
            ratePlots[spikeIndex][plotIndex].needsDisplay = YES;
       }
    }
}

- (void)spike:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    TimestampData spikeData;
    [eventData getBytes:&spikeData length:sizeof(TimestampData)];
    if (spikeData.time >= 0 && spikeData.time < kMaxSpikeMS) {
        trialSpikes[spikeData.channel][spikeData.time]++;
    }
}

- (void)spike0Stim:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_spike0Stim length:sizeof(_spike0Stim)];
    [self checkParams];
}

- (void)spike1Stim:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_spike1Stim length:sizeof(_spike1Stim)];
    [self checkParams];
}

- (void)stimDesc:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    StimDesc stimDesc;
    
    [eventData getBytes:&stimDesc length:sizeof(StimDesc)];
    if (stimDesc.gaborIndex != kMapGabor0 && stimDesc.gaborIndex != kMapGabor1) {
        return;
    }
    [stimDescs[stimDesc.gaborIndex - kMapGabor0]
                        addObject:[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]];
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long index, bin;
    
    self.photodiodeTime = 0;
    for (index = 0; index < kNumSpikeChannels; index++) {
        [stimDescs[index] removeAllObjects];
        for (bin = 0; bin < kMaxSpikeMS; bin++) {
            trialSpikes[index][bin] = 0;
        }
    }
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode, startTimeMS, stopTimeMS, index, aziIndex, eleIndex, spikeIndex;
    long spikeCount, plotIndex, bin, minN;
    float meanRate, maxRate, minRate;
    StimDesc stimDesc;
    NSValue *value;
    NSArray *eleArray;
    // These pointers must line up with the plotLabels in -windowDidLoad
    long *pIndices[kNumPlots] = {&stimDesc.directionIndex, &stimDesc.contrastIndex, &stimDesc.temporalFreqIndex,
        &stimDesc.spatialFreqIndex, &stimDesc.sigmaIndex, &stimDesc.toneIntensityIndex};
    StimForSpike spikesForStim[kSpikeStims] = {self.spike0Stim, self.spike1Stim};
    
    // Set up the indices that determine how spike0 and spike1 map to the plot rows
    // Update only for correct trials? Is there any reason to update for other trials?
    // Maybe separate superimposed histograms for failed trials
    [eventData getBytes:&eotCode length:sizeof(long)];
    for (spikeIndex = 0; spikeIndex < kNumSpikeChannels; spikeIndex++) {
        StimForSpike stimForSpike = spikesForStim[spikeIndex];
        for (value in stimDescs[stimForSpike]) {                // For each stimulus on the assigned side
            [value getValue:&stimDesc];
            if (stimDesc.stimType != kValidStim) {              // ignore invalid stimuli
                continue;
            }
            startTimeMS = self.photodiodeTime + stimDesc.frameRendered * 1000.0 / stimDesc.frameRateHz;
            stopTimeMS = startTimeMS + (stimDesc.stimOffFrame - stimDesc.stimOnFrame) * 1000.0 / stimDesc.frameRateHz;
            if (startTimeMS < 0 || stopTimeMS >= kMaxSpikeMS) {
                continue;
            }
            for (bin = startTimeMS, spikeCount = 0; bin < stopTimeMS; bin++) {
                spikeCount += trialSpikes[spikeIndex][bin];
            }
            // Do the linear plots (dir, contrast, etc)
            for (plotIndex = 0; plotIndex < kNumPlots; plotIndex++) {
                [rates[spikeIndex][plotIndex][*pIndices[plotIndex]] addValue:spikeCount * 1000.0 / self.stimDurMS];
                for (index = 0, minN = LONG_MAX; index < kNumSpikeChannels; index++) {
                    minN = MIN(minN, [rates[spikeIndex][plotIndex][index] n]);
                }
                [ratePlots[spikeIndex][plotIndex] setTitle:[NSString stringWithFormat:@"(n >= %ld)", minN]];
                ratePlots[spikeIndex][plotIndex].needsDisplay = YES;
            }
            // Do the heat map
            [heatMapRates[spikeIndex][stimDesc.azimuthIndex][stimDesc.elevationIndex]
                        addValue:spikeCount * 1000.0 / self.stimDurMS];
            minN = LONG_MAX;
            minRate = FLT_MAX;
            maxRate = FLT_MIN;
            for (aziIndex = 0; aziIndex < mapSettings[spikeIndex].azimuthDeg.n; aziIndex++) {
                eleArray = heatMapRates[spikeIndex][aziIndex];
                for (eleIndex = 0; eleIndex < mapSettings[spikeIndex].elevationDeg.n; eleIndex++) {
                    minN = MIN(minN, [eleArray[eleIndex] n]);
                    meanRate = [eleArray[eleIndex] mean];
                    minRate = MIN(minRate, meanRate);
                    maxRate = MAX(maxRate, meanRate);
                }
            }
            heatMaps[spikeIndex].title = [NSString stringWithFormat:@"Rates %.1f-%.1f (n >= %ld)",
                                            minRate, maxRate, minN];
            [heatMaps[spikeIndex] setNeedsDisplay:YES];
        }
    }
}

@end
