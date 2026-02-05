//
// TRBehaviorController.m
// Transect
//
// Window with summary information about behavioral performance.
//
// Copyright 2006-2026 All rights reserved.
//

#define NoGlobals

#import "TR.h"
#import "TRBehaviorController.h"
#import "TRUtilities.h"
#import <Lablib/LLNormDist.h>
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLStandardDataEvents.h>

#define kContentHeightPix   (kPlotHeightPix + 2 * kMarginPix)
#define kContentWidthPix    (kPlots * kPlotWidthPix + (kPlots + 1) * kMarginPix)
#define kMarginPix          10
#define kPlotHeightPix      250
#define kPlots              3
#define kPlotWidthPix       300

@interface TRBehaviorController()

@end

@implementation TRBehaviorController

// Check whether the length of any of the stimulus dimensions has changed.  If so, clear the counters and
// update the axis dimensions and labels

- (void)checkParams;
{
    NSMutableArray *labelArrays[] = {aziLabels, eleLabels, contrastLabels};
    NSMutableArray *plotArrays[] = {aziPlots, elePlots, contrastPlots};
    long numStims[] = {blockStatus.numAzimuths, blockStatus.numElevations, blockStatus.numContrasts};
    long lastMaxs[] = {lastStatus.azimuthsDeg[blockStatus.numAzimuths - 1],
        lastStatus.elevationsDeg[blockStatus.numElevations - 1], lastStatus.contrastsPC[blockStatus.numContrasts - 1]};
    long lastMins[] = {lastStatus.azimuthsDeg[0], lastStatus.elevationsDeg[0], lastStatus.contrastsPC[0]};
    long lastNumStims[] = {lastStatus.numAzimuths, lastStatus.numElevations, lastStatus.numContrasts};
    float mins[] = {blockStatus.azimuthsDeg[0], blockStatus.elevationsDeg[0], blockStatus.contrastsPC[0]};
    float maxs[] = {blockStatus.azimuthsDeg[blockStatus.numAzimuths - 1],
        blockStatus.elevationsDeg[blockStatus.numElevations - 1], blockStatus.contrastsPC[blockStatus.numContrasts - 1]};
    float *stimValues[] = {blockStatus.azimuthsDeg, blockStatus.elevationsDeg, blockStatus.contrastsPC};
    LLPlotView *plots[] = {aziPlot, elePlot, contrastPlot};
    
    BOOL powerChange = (blockStatus.numPowers != lastStatus.numPowers ||
                blockStatus.powersMW[0] != lastStatus.powersMW[0] ||
                blockStatus.powersMW[blockStatus.numPowers - 1] != lastStatus.powersMW[lastStatus.numPowers - 1]);
    for (long t = kAzimuth; t < kPower; t++) {
        if (powerChange || numStims[t] != lastNumStims[t] || mins[t] != lastMins[t] || maxs[t] != lastMaxs[t]) {
            plots[t].numPoints = numStims[t];
            [labelArrays[t] removeAllObjects];
            for (long index = 0; index < numStims[t]; index++) {
                [labelArrays[t] addObject:((numStims[t] >= 6) && ((index % 2) == (numStims[t] % 2))) ? @"" :
                    [NSString stringWithFormat:@"%.*f",
                    [LLTextUtil precisionForValue:stimValues[t][index] significantDigits:2], stimValues[t][index]]];
            }
            plots[t].xAxisTickLabels = labelArrays[t];
            [plots[t] removeAllPlots];
            [plotArrays[t] removeAllObjects];
            for (long p = 0; p < blockStatus.numPowers; p++) {
                NSMutableArray *plot = [[NSMutableArray alloc] init];
                for (long x = 0; x < numStims[t]; x++) {
                    [plot addObject:[[LLNormDist alloc] init]];
                }
                [plotArrays[t] addObject:plot];
                float col = 0.75 - p * 0.75 / MAX(1, (blockStatus.numPowers - 1));
                [plots[t] addPlot:plot plotColor:[NSColor colorWithDeviceRed:col green:col blue:col alpha:1.0]];
            }
            [plots[t] setNeedsDisplay:YES];
        }
    }
    lastStatus = blockStatus;
}

- (instancetype)init;
{
    return [super initWithWindowNibName:@"TRBehaviorController"];
}

- (void) windowDidLoad;
{
    [super windowDidLoad];
    documentView = scrollView.documentView;
    
    aziHighlightIndex = contrastHighlightIndex = eleHighlightIndex = -1;
    aziPlots = [[NSMutableArray alloc] init];
    elePlots = [[NSMutableArray alloc] init];
    contrastPlots = [[NSMutableArray alloc] init];

    // Initialize the azimuth plot
    aziPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(kMarginPix, kMarginPix, kPlotWidthPix, kPlotHeightPix)];
    aziLabels = [[NSMutableArray alloc] init];
    aziPlot.xAxisLabel = @"Azimuth (deg)";
    aziPlot.yAxisLabel = @"Fraction Correct";
    [aziPlot.scale setAutoAdjustYMax:NO];
    aziPlot.scale.height = 1;
    [documentView addSubview:aziPlot];

    // Initialize the elevation plot
    elePlot = [[LLPlotView alloc] initWithFrame:
            NSMakeRect(kMarginPix + (kMarginPix + kPlotWidthPix), kMarginPix, kPlotWidthPix, kPlotHeightPix)];
    eleLabels = [[NSMutableArray alloc] init];
    elePlot.xAxisLabel = @"Elevation (deg)";
    [documentView addSubview:elePlot];

    // Initialize the contrast plot
    contrastPlot = [[LLPlotView alloc] initWithFrame:
            NSMakeRect(kMarginPix + 2 * (kMarginPix + kPlotWidthPix), kMarginPix, kPlotWidthPix, kPlotHeightPix)];
    contrastLabels = [[NSMutableArray alloc] init];
    [contrastPlot.scale setAutoAdjustYMax:NO];
    contrastPlot.scale.height = 1;
    contrastPlot.xAxisLabel = @"Contrast (%)";
    contrastPlot.xAxisTickLabels = contrastLabels;
    [documentView addSubview:contrastPlot];

    [zoomButton.cell setBordered:NO];
    [zoomButton.cell setBezeled:YES];
    zoomButton.cell.font = [NSFont labelFontOfSize:10.0];

// Work down from the default window max size to a default content max size, which 
// we will use as a reference for setting window max size when the view scaling is changed.
    
    documentView.frame = NSMakeRect(0, 0, kContentWidthPix, kContentHeightPix);
    [super setBaseMaxContentSize:NSMakeSize(kContentWidthPix, kContentHeightPix)];
    [self checkParams];
}

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(TRBlockStatus)];
    [self checkParams];
}

// Time of the response on a given trial
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    NSMutableArray *plotArrays[] = {aziPlots, elePlots, contrastPlots};

    for (long t = kAzimuth; t < kPower; t++) {
        for (long p = 0; p < blockStatus.numPowers; p++) {
            [plotArrays[t][p] makeObjectsPerformSelector:@selector(clear)];
        }
    }
    elePlot.scale.height = aziPlot.scale.height = contrastPlot.scale.height = 1.0;
    [self.window.contentView setNeedsDisplay:YES];
}

- (void)stimDesc:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    float hWidth;
    
    [eventData getBytes:&stimDesc length:sizeof(StimDesc)];
    aziHighlightIndex = stimDesc.azimuthIndex;
    hWidth = (aziPlot.scale.xMax - aziPlot.scale.xMin) * 0.03;
    [aziPlot setHighlightXRangeFrom:aziHighlightIndex - hWidth to:aziHighlightIndex + hWidth];
    eleHighlightIndex = stimDesc.elevationIndex;
    hWidth = (elePlot.scale.xMax - elePlot.scale.xMin) * 0.03;
    [elePlot setHighlightXRangeFrom:eleHighlightIndex - hWidth to:eleHighlightIndex + hWidth];
    contrastHighlightIndex = stimDesc.contrastIndex;
    hWidth = (contrastPlot.scale.xMax - contrastPlot.scale.xMin) * 0.03;
    [contrastPlot setHighlightXRangeFrom:contrastHighlightIndex - hWidth to:contrastHighlightIndex + hWidth];
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long taskMode;
    
    [eventData getBytes:&taskMode length:sizeof(taskMode)];
    if (taskMode == kTaskIdle) {
        long *highlightIndices[] = {&aziHighlightIndex, &eleHighlightIndex, &contrastHighlightIndex};
        LLPlotView *plots[]  = {aziPlot, elePlot, contrastPlot};
        for (long p = 0; p <= kContrast; p++) {
            if (*highlightIndices[p] >= 0) {
                [plots[p] setHighlightXRangeFrom:0 to:0];
                *highlightIndices[p] = -1;
            }
        }
    }
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    LLPlotView *plots[] = {aziPlot, elePlot, contrastPlot};
    EOTType eotCode;

    NSString *title[] = {@"Azimuth", @"Elevation", @"Contrast"};
    [eventData getBytes:&eotCode length:sizeof(eotCode)];
    if (eotCode == kEOTCorrect || eotCode == kEOTFailed) {
        float value = (eotCode == kEOTCorrect) ? 1.0 : 0.0;
        [aziPlots[stimDesc.powerIndex][stimDesc.azimuthIndex] addValue:value];
        [elePlots[stimDesc.powerIndex][stimDesc.elevationIndex] addValue:value];
        [contrastPlots[stimDesc.powerIndex][stimDesc.contrastIndex] addValue:value];
        for (long p = 0; p <= kContrast; p++) {
            plots[p].title = [NSString stringWithFormat:@"Power v. %@ (n >= %ld)", title[p], blockStatus.blocksDone];
            [plots[p] setNeedsDisplay:YES];
        }
    }
}

@end
