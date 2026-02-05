//
// MSSpikeController.m
// MemorySaccade
//
// Window with summary information about behavioral performance.
//
// Copyright 2006-2025. All rights reserved.
//
// For online display, two spike periods are consider.  One starts fixateTimeMS before the goal onset, and extends
// until delayMS after the goal offset (blue). These spikes are aligned on the goal onset. The other starts delayMS
// before the saccade, and extends until postResponseMonitorMS (red). These spikes are aligned on the saccaade. The
// spike periods are displayed as continuous on the same axis, but there might be a time gap that exist between them,
// or some spike might contribute to both histogram segments near the transition time.

#define NoGlobals

#import "MS.h"
#import "MSSpikeController.h"
#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLNormDist.h>

#define kSpikeCountPeriodMS 150
#define kSpikeCountDelayMS  50
#define kHistsPerRow        4
#define kHistHeightPix      150
#define kHistWidthPix       ((kContentWidthPix - (kHistsPerRow + 1) * kMarginPix) / kHistsPerRow)
#define kMarginPix          10
#define kPlotBinsDefault    10
#define kPlotHeightPix      250
#define kPlots              3
#define kPlotWidthPix       250
#define kContentWidthPix    (kPlots * kPlotWidthPix + (kPlots + 1) * kMarginPix)
#define kXTickSpacing       250

#define histRows            (ceil(self->blockStatus.numPositions / (double)kHistsPerRow))

@interface MSSpikeController()
{
    BlockStatus     blockStatus;
    NSView          *documentView;
    unsigned long   goalOnTime;
    NSColor         *highlightColor;
    long            histDurMS;
    long            histHighlightIndex;
    LLViewScale     *histScaling;
    NSMutableArray  *histViews;
    NSMutableArray  *labelArray;
    BlockStatus     lastBlockStatus;
    StimParams      lastStimParams;
    TaskSetting     lastTaskSetting;
    LLPlotView      *ratePlot;
    NSMutableArray  *ratesGoal;
    NSMutableArray  *ratesSaccade;
    unsigned        referenceOnTimeMS;
    unsigned long   saccadeTime;
    long            spikeDataN[kMaxPositions];
    double          spikeDataGoal[kMaxPositions][kMaxSpikeMS];
    double          spikeDataSaccade[kMaxPositions][kMaxSpikeMS];
    float           spikePeriodMS;
    TaskSetting     taskSetting;
    TrialDesc       trial;
    unsigned long   trialStartTime;
    NSMutableData   *trialSpikes;
    NSMutableArray  *xAxisLabelArray;
}
@end

@implementation MSSpikeController

- (void)checkHistTimeMS;
{
    TaskSetting *pCurrent = &taskSetting;
    TaskSetting *pLast = &lastTaskSetting;
    
    BOOL dirty = NO;
    dirty |= (pCurrent->fixateMS != pLast->fixateMS);
    dirty |= (pCurrent->goalDurMS != pLast->goalDurMS);
    dirty |= (pCurrent->delayMS != pLast->delayMS);
    dirty |= (pCurrent->postResponseMS != pLast->delayMS);
    *pLast = *pCurrent;
    if (!dirty) {
        return;
    }
    // Find the appropriate spacing for x axis labels
    histDurMS = MIN(kMaxSpikeMS,
                    pCurrent->fixateMS + pCurrent->goalDurMS + 2 * pCurrent->delayMS + pCurrent->postResponseMS);
    long index = 0;
    long base = 1;
    long factors[] = {1, 2, 5};
    while ((histDurMS / kXTickSpacing) / (base * factors[index]) > 2) {
        index = (index + 1) % (sizeof(factors) / sizeof(long));
        if (index == 0) {
            base *= 10;
        }
    }
    // Change the ticks and tick label spacing for each histogram
    for (long h = 0; h < kMaxPositions; h++) {
        LLHistView *hist = histViews[h];
        [hist setDataLength:MIN(histDurMS, kMaxSpikeMS)];
        [hist setDisplayXMin:0 xMax:MIN(histDurMS, kMaxSpikeMS)];
        hist.xTickSpacing = kXTickSpacing;
        hist.xTickLabelSpacing = base * factors[index];
        [hist clearAllFills];
        [hist fillXFrom:pCurrent->fixateMS to:(pCurrent->fixateMS + 25)
                color:[NSColor colorWithCalibratedRed:0.75 green:0.75 blue:0.75 alpha:1.0]];
        [hist fillXFrom:pCurrent->fixateMS + pCurrent->goalDurMS + 2 * pCurrent->delayMS
                to:(pCurrent->fixateMS + pCurrent->goalDurMS + 2 * pCurrent->delayMS + 25)
                color:[NSColor colorWithCalibratedRed:0.75 green:0.75 blue:0.75 alpha:1.0]];
        hist.needsDisplay = YES;
    }
}

- (void)checkParams;
{
    long spikeIndex;
    BlockStatus *pCurrent, *pLast;
    BOOL dirty = NO;
    
    pCurrent = &blockStatus;
    pLast = &lastBlockStatus;
    if (pCurrent->numPositions == 0) {                                // not initialized yet
        return;
    }
    if (pCurrent->numPositions != pLast->numPositions) {
        dirty = YES;
        pLast->numPositions = pCurrent->numPositions;
    }
    for (spikeIndex = 0; spikeIndex < pCurrent->numPositions; spikeIndex++) {
        if (pCurrent->polarDeg[spikeIndex] != pLast->polarDeg[spikeIndex]) {
            dirty = YES;
            pLast->polarDeg[spikeIndex] = pCurrent->polarDeg[spikeIndex];
        }
        if (pCurrent->azimuthDeg[spikeIndex] != pLast->azimuthDeg[spikeIndex]) {
            dirty = YES;
            pLast->azimuthDeg[spikeIndex] = pCurrent->azimuthDeg[spikeIndex];
        }
        if (pCurrent->elevationDeg[spikeIndex] != pLast->elevationDeg[spikeIndex]) {
            dirty = YES;
            pLast->elevationDeg[spikeIndex] = pCurrent->elevationDeg[spikeIndex];
        }
    }
    if (!dirty) {
        return;
    }
    ratePlot.numPoints = pCurrent->numPositions;
    [self makeLabels];
    [self positionPlots];
    
    // If settings have changed (number of stimulus levels, type of stim, etc.  we reset and redraw
    [self reset:[NSData data] eventTime:@0L];
}

- (void)dataParam:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    DataParam *pParam = (DataParam *)eventData.bytes;
    
    if (strcmp((char *)&pParam->dataName, "spike0") == 0) {
        spikePeriodMS = pParam->timing;
    }
}

- (void)dealloc;
{
    histViews = nil;
    labelArray = nil;
    xAxisLabelArray = nil;
    trialSpikes = nil;
}

- (instancetype) init;
{
    if ((self = [super initWithWindowNibName:@"MSSpikeController"]) != nil) {
        spikePeriodMS = 1.0;
    }
    return self;
}

- (LLHistView *)initializeHistogram:(LLViewScale *)scale dataGoal:(double *)dataG dataSaccade:(double *)dataS;
{
    LLHistView *h = [[LLHistView alloc] initWithFrame:NSMakeRect(0, 0, kHistWidthPix, kHistHeightPix) scaling:scale];
    [h setScale:scale];
    [h setData:dataG length:kMaxSpikeMS color:[NSColor colorWithDeviceRed:0.0 green:0.0 blue:0.7 alpha:0.6]];
    [h setData:dataS length:kMaxSpikeMS color:[NSColor colorWithDeviceRed:0.7 green:0.0 blue:0.0 alpha:0.6]];
    [h setPlotBins:kPlotBinsDefault];
    [h setAutoBinWidth:YES];
    h.sumWhenBinning = NO;
    [h hide:YES];
    [documentView addSubview:h];
    return h;
}

- (void)makeLabels;
{
    long numPos = blockStatus.numPositions;
    [labelArray removeAllObjects];
    [xAxisLabelArray removeAllObjects];
    for (long index = 0; index < numPos; index++) {
        double stimValue = blockStatus.polarDeg[index];
        NSString *string = [NSString stringWithFormat:@"%.0f°", stimValue];
        [labelArray addObject:string];
        if ((numPos >= 6) && ((index % 2) == (numPos % 2))) {
            [xAxisLabelArray addObject:@""];
        }
        else {
            [xAxisLabelArray addObject:string];
        }
    }
    [ratePlot setXAxisTickLabels:xAxisLabelArray];
    [ratePlot setNeedsDisplay:YES];
}

- (void)mouseDown:(NSEvent *)theEvent;
{
    [histViews makeObjectsPerformSelector:@selector(mouseDown:) withObject:theEvent];
    [ratePlot mouseDown:theEvent];
}

- (void)positionPlots;
{
    long level, row, column;
    LLHistView *hist;

    // Position the plots
    [self->ratePlot setFrameOrigin:NSMakePoint(kMarginPix, histRows * (kHistHeightPix + kMarginPix) + kMarginPix)];

    // Position and hide/show the individual histograms
    for (level = column = 0; level < kMaxPositions; level++) {
        hist = self->histViews[level];
        if (level < self->blockStatus.numPositions) {
            row = level / kHistsPerRow;
            column = (level % kHistsPerRow);
            [hist setFrameOrigin:NSMakePoint(kMarginPix + column * (kHistWidthPix + kMarginPix),
                    kMarginPix + (histRows - row - 1) * (kHistHeightPix + kMarginPix))];
            if (row == histRows - 1) {
                [hist setXAxisLabel:@"time (ms)"];
            }
            [hist hide:NO];
            hist.needsDisplay = YES;
        }
        else {
            [hist setFrameOrigin:NSMakePoint(-(kMarginPix + column * (kHistWidthPix + kMarginPix)),
                    kMarginPix + (histRows - 1) * (kHistHeightPix + kMarginPix))];
            [hist hide:YES];
        }
    }

    // Set the window to the correct size for the new number of rows and columns, forcing a
    // re-draw of all the exposed histograms.

    long contentHeightPix = (kPlotHeightPix + kHistHeightPix * histRows + (histRows + 2) * kMarginPix);
    self->documentView.frame = NSMakeRect(0, 0, kContentWidthPix, contentHeightPix);
    [super setBaseMaxContentSize:NSMakeSize(kContentWidthPix, contentHeightPix)];
}

- (void) windowDidLoad;
{
    [super windowDidLoad];
    histViews = [[NSMutableArray alloc] init];
    labelArray = [[NSMutableArray alloc] init];
    xAxisLabelArray = [[NSMutableArray alloc] init];
    trialSpikes = [[NSMutableData alloc] init];
    documentView = scrollView.documentView;

    highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];

    // Initialize the spike rate plot
    ratePlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
    ratePlot.xHighlightColor = highlightColor;
    [ratePlot setXAxisLabel:@"Polar Angle (deg)"];
    [ratePlot setYAxisLabel:@"Firing Rate (spikes/s)"];
    [documentView addSubview:ratePlot];
    ratesGoal = [[NSMutableArray alloc] init];
    ratesSaccade = [[NSMutableArray alloc] init];
    for (long pos = 0; pos < kMaxPositions; pos++) {
        [ratesGoal addObject:[[LLNormDist alloc] init]];
        [ratesSaccade addObject:[[LLNormDist alloc] init]];
    }
    [ratePlot addPlot:ratesGoal plotColor:[NSColor colorWithDeviceRed:0.0 green:0.0 blue:0.7 alpha:0.6]];
    [ratePlot addPlot:ratesSaccade plotColor:[NSColor colorWithDeviceRed:0.7 green:0.0 blue:0.0 alpha:0.6]];
    // Initialize the histogram views
    histScaling = [[LLViewScale alloc] init];
    for (long h = 0; h < kMaxPositions; h++) {
        [histViews addObject:[self initializeHistogram:histScaling dataGoal:spikeDataGoal[h]
                 dataSaccade:spikeDataSaccade[h]]];
    }
}

// MARK: - Lablib Event Handlers

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
    [self checkParams];
}

- (void)goalOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    goalOnTime = eventTime.unsignedLongValue;
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [ratesGoal makeObjectsPerformSelector:@selector(clear)];
    [ratesSaccade makeObjectsPerformSelector:@selector(clear)];
    for (long pos = 0; pos < kMaxPositions; pos++) {
        spikeDataN[pos] = 0;
        for (long bin = 0; bin < kMaxSpikeMS; bin++) {
            spikeDataGoal[pos][bin] = spikeDataSaccade[pos][bin] = 0;
        }
        if (pos < labelArray.count) {
            [histViews[pos] setTitle:self->labelArray[pos]];
            [histViews[pos] setNeedsDisplay:YES];
        }
    }
    ratePlot.scale.height = 10;                    // Reset scaling as well
    self.window.contentView.needsDisplay = YES;
}

- (void)saccade:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    saccadeTime = eventTime.unsignedLongValue;
}


- (void)spike:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    TimestampData spikeData;
    
    [eventData getBytes:&spikeData length:sizeof(TimestampData)];
    [trialSpikes appendData:eventData];
}

- (void)taskSetting:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&taskSetting length:sizeof(TaskSetting)];
    [self checkHistTimeMS];
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&trial length:sizeof(TrialDesc)];
    trialStartTime = eventTime.unsignedLongValue;
    [trialSpikes setLength:0];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&eotCode length:sizeof(long)];
    if (eotCode != kEOTCorrect) {
        return;
    }
    long goalOnTimeMS = goalOnTime - trialStartTime;
    long goalRangeStart = MAX(0, goalOnTimeMS - taskSetting.fixateMS);
    long goalRangeEnd = goalOnTimeMS + taskSetting.goalDurMS + taskSetting.delayMS;
    goalRangeEnd = MIN(goalRangeEnd, goalRangeStart + kMaxSpikeMS / 2);
    long saccadeTimeMS = saccadeTime - trialStartTime;
    long saccadeRangeStart = saccadeTimeMS - taskSetting.delayMS;
    long saccadeRangeEnd = MIN(saccadeTimeMS + taskSetting.postResponseMS, kMaxSpikeMS);
    NSUInteger count = trialSpikes.length / sizeof(TimestampData);
    long goalCount = 0;
    long saccadeCount = 0;
    long pos = trial.positionIndex;
    TimestampData *spikeData = (TimestampData *)trialSpikes.bytes;
    for (long index = 0; index < count; index++) {
        if (spikeData->time >= goalRangeStart && spikeData->time < goalRangeEnd) {
            NSAssert(spikeData->time - goalRangeStart >= 0 && spikeData->time - goalRangeStart < kMaxSpikeMS,
                     @"Out of Range");
            spikeDataGoal[pos][spikeData->time - goalRangeStart]++;
            goalCount++;
        }
        if (spikeData->time >= saccadeRangeStart && spikeData->time < saccadeRangeEnd) {
            NSAssert(spikeData->time - saccadeRangeStart + goalRangeEnd >= 0 &&
                     spikeData->time - saccadeRangeStart + goalRangeEnd < kMaxSpikeMS, @"Out of Range");
            spikeDataSaccade[pos][spikeData->time - saccadeRangeStart + (goalRangeEnd -
                                                                                         goalRangeStart)]++;
            saccadeCount++;
        }
        spikeData++;
    }
    [ratesGoal[pos] addValue:goalCount * 1000.0 / (goalRangeEnd - goalRangeStart)];
    [ratesSaccade[pos] addValue:saccadeCount * 1000.0 / (saccadeRangeEnd - saccadeRangeStart)];
    [ratePlot setNeedsDisplay:YES];
    [histViews[pos] setTitle:[NSString stringWithFormat: @"%@ (n = %ld)",
                self->labelArray[pos], ++spikeDataN[pos]]];
    [histViews[pos] setYUnit:1000.0 / spikeDataN[pos]];
    [histViews[pos] setNeedsDisplay:YES];
}

@end
