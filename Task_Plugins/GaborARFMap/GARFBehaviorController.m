//
// GARFBehaviorController.m
// GaborARFMap
//
// Window with summary information about behavioral performance.
//
// Copyright 2006-2026 All rights reserved.
//

#define NoGlobals

#import "GARF.h"

#import "GARFUtilities.h"
#import "GARFBehaviorController.h"
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLBinomDist.h>

#define kHistsPerRow        4
#define kHistHeightPix      150
#define kHistWidthPix       ((kViewWidthPix - (kHistsPerRow + 1) * kMarginPix) / kHistsPerRow)
#define kMarginPix          10
#define kMaxTimes           7
#define kPlotBinsDefault    10
#define kPlotHeightPix      250
#define kPlots              3
#define kPlotWidthPix       250
#define kViewWidthPix       (kPlots * (kPlotWidthPix) + (kPlots + 1) * kMarginPix)
#define kXTickSpacing       100

#define contentWidthPix     (kHistsPerRow  * kHistWidthPix +  + (kHistsPerRow + 1) * kMarginPix)
#define contentHeightPix    (kPlotHeightPix + kHistHeightPix * histRows + (histRows + 2) * kMarginPix)
#define histRows            (ceil(displayedHists / (double)kHistsPerRow))
#define displayedHists      (MIN(self.blockStatus.changes, kMaxOriChanges))

@interface GARFBehaviorController()

@property BlockStatus   blockStatus;
@property TrialDesc     trial;

@end

@implementation GARFBehaviorController

- (void)changeResponseTimeMS;
{
    long h, index, base, labelSpacing;
    long factors[] = {1, 2, 5};
 
// Find the appropriate spacing for x axis labels
    index = 0;
    base = 1;
    while ((responseTimeMS / kXTickSpacing) / (base * factors[index]) > 2) {
        index = (index + 1) % (sizeof(factors) / sizeof(long));
        if (index == 0) {
            base *= 10;
        }
    }
    labelSpacing = base * factors[index];

// Change the ticks and tick label spacing for each histogram
    for (h = 0; h < kMaxOriChanges; h++) {
        [hist[h] setDataLength:MIN(responseTimeMS, kMaxRT)];
        [hist[h] setDisplayXMin:0 xMax:MIN(responseTimeMS, kMaxRT)];
        hist[h].xTickSpacing = kXTickSpacing;
        hist[h].xTickLabelSpacing = labelSpacing;
        [self->hist[h] setNeedsDisplay:YES];
    }
}

- (void)checkParams;
{
    long index;
    BlockStatus *pCurrent, *pLast;
    BOOL dirty = NO;
    
    pCurrent = &_blockStatus;
    pLast = &lastBlockStatus;
    
    if (pCurrent->changes == 0) {                                // not initialized yet
        return;
    }
    if (pCurrent->changes != pLast->changes) {
        dirty = YES;
        pLast->changes = pCurrent->changes;
    }
    for (index = 0; index < pCurrent->changes; index++) {
        if (pCurrent->orientationChangeDeg[index] != pLast->orientationChangeDeg[index]) {
            dirty = YES;
            pLast->orientationChangeDeg[index] = pCurrent->orientationChangeDeg[index];
        }
        if (pCurrent->validReps[index] != pLast->validReps[index]) {
            dirty = YES;
            pLast->validReps[index] = pCurrent->validReps[index];
        }
    }
    if (!dirty) {
        return;
    }
    [self makeLabels];
    reactPlot.numPoints = pCurrent->changes;
    [reactPlot setXAxisLabel:@"Direction Change (deg)"];
    perfPlot.numPoints = pCurrent->changes;
    [perfPlot setXAxisLabel:@"Direction Change (deg)"];
    [self positionPlots];

// If settings have changed (number of stimulus levels, type of stim, etc.  we reset and redraw

    [self reset:[NSData data] eventTime:@0L]; 
}

- (void)checkTimeParams;
{
    if (maxTargetTimeMS != lastMaxTargetTimeMS || minTargetTimeMS != lastMinTargetTimeMS) {
        [self makeTimeLabels];
        lastMaxTargetTimeMS = maxTargetTimeMS;
        lastMinTargetTimeMS = minTargetTimeMS;

        // If settings have changed (number of stimulus levels, type of stim, etc.  we reset and redraw
        [self reset:[NSData data] eventTime:@0L]; 
    }
}

- (instancetype) init {

    if ((self = [super initWithWindowNibName:@"GARFBehaviorController"]) != nil) {
    }
    return self;
}

- (LLHistView *)myInitHist:(LLViewScale *)scale data:(double *)data {

    LLHistView *h;
    
    h = [[LLHistView alloc] initWithFrame:NSMakeRect(0, 0, kHistWidthPix, kHistHeightPix) scaling:scale];
    [h setScale:scale];
    [h setData:data length:kMaxRT color:[NSColor colorWithDeviceRed:0.0 green:0.0 blue:1.0 alpha:0.6]];
    [h setPlotBins:kPlotBinsDefault];
    [h setAutoBinWidth:YES];
    [h setSumWhenBinning:YES];
    [h hide:YES];
    [documentView addSubview:h];
    return h;
}

- (void)makeLabels;        // make X labels for contrast
{
    long index, levels;
    double stimValue;
    NSString *string;

    levels = self.blockStatus.changes;
    [labelArray removeAllObjects];
    [xAxisLabelArray removeAllObjects];
    for (index = 0; index < levels; index++) {
        stimValue = self.blockStatus.orientationChangeDeg[index];
        string = [NSString stringWithFormat:@"%.*f",  
                    (int)[LLTextUtil precisionForValue:stimValue significantDigits:2],
                    stimValue];
        [labelArray addObject:string];
        if ((levels >= 6) && ((index % 2) == (levels % 2))) {
            [xAxisLabelArray addObject:@""];
        }
        else {
            [xAxisLabelArray addObject:string];
        }
    }
}

- (void)makeTimeLabels;
{
    long index;
    NSString *string;
    
    [timeLabelArray removeAllObjects];
    for (index = 0; index < kMaxTimes; index++) {
        string = [NSString stringWithFormat:@"%ld",
                    minTargetTimeMS + (maxTargetTimeMS - minTargetTimeMS) * index / (kMaxTimes - 1)];
        if ((index % 2)) {
            [timeLabelArray addObject:@""];
        }
        else {
            [timeLabelArray addObject:string];
        }
    }
}

- (void)positionPlots;
{
        long level, row, column;

    // Position the plots
        [self->reactPlot setFrameOrigin:NSMakePoint(kMarginPix,
                        histRows * (kHistHeightPix + kMarginPix) + kMarginPix)];
        [self->perfPlot setFrameOrigin:NSMakePoint(kMarginPix + (kPlotWidthPix + kMarginPix),
                        histRows * (kHistHeightPix + kMarginPix) + kMarginPix)];
        [self->perfTimePlot setFrameOrigin:NSMakePoint(kMarginPix + 2 * (kPlotWidthPix + kMarginPix),
                        histRows * (kHistHeightPix + kMarginPix) + kMarginPix)];

    // Position and hide/show the individual histograms
        for (level = 0; level < kMaxOriChanges; level++) {
            if (level < displayedHists) {
                row = level / kHistsPerRow;
                column = (level % kHistsPerRow);
                [self->hist[level] setFrameOrigin:NSMakePoint(kMarginPix + column * (kHistWidthPix + kMarginPix),
                        kMarginPix + (histRows - row - 1) * (kHistHeightPix + kMarginPix))];
                [self->hist[level] setTitle:[NSString stringWithFormat: @"%@ %@ deg",
                                @"Dir. Change", self->labelArray[level]]];
                if (row == histRows - 1) {
                    [self->hist[level] setXAxisLabel:@"Time (ms)"];
                }
                [self->hist[level] hide:NO];
                [self->hist[level] setNeedsDisplay:YES];
            }
            else {
                [self->hist[level] hide:YES];
            }
        }

    // Set the window to the correct size for the new number of rows and columns, forcing a
    // re-draw of all the exposed histograms.

        self->documentView.frame = NSMakeRect(0, 0, contentWidthPix, contentHeightPix);
        [super setBaseMaxContentSize:NSMakeSize(contentWidthPix, contentHeightPix)];
}

- (void) windowDidLoad {

    long index, p, h;
    
    [super windowDidLoad];
    documentView = scrollView.documentView;
    labelArray = [[NSMutableArray alloc] init];
    timeLabelArray = [[NSMutableArray alloc] init];
    xAxisLabelArray = [[NSMutableArray alloc] init];
    [self makeLabels];

// Initialize the reaction time plot

    reactTimes = [[NSMutableArray alloc] init];
    for (index = 0; index < kMaxOriChanges; index++) {
        [reactTimes addObject:[[LLNormDist alloc] init]];
    }
    reactPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
    [reactPlot addPlot:reactTimes plotColor:nil];
    [reactPlot setXAxisLabel:@"Direction Change (deg)"];
    [reactPlot setXAxisTickLabels:xAxisLabelArray];
    [documentView addSubview:reactPlot];
    
// Initialize the performance (by change value) plot.  We set the color for kEOTFail to clear, because we don't 
// want to see those values.  They are mirror image to the correct data

    perfPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
    for (p = 0; p < kEOTs; p++) {
        performance[p] = [[NSMutableArray alloc] init];
        for (index = 0; index < kMaxOriChanges; index++) {
            [performance[p] addObject:[[LLBinomDist alloc] init]];
        }        
        [perfPlot addPlot:performance[p] plotColor:[LLStandardDataEvents eotColor:p]];
    }
    [perfPlot setXAxisLabel:@"Direction Change (deg)"];
    [perfPlot setXAxisTickLabels:xAxisLabelArray];
    [perfPlot.scale setAutoAdjustYMax:NO];
    perfPlot.scale.height = 1;
    [perfPlot setHighlightYRangeFrom:0.49 to:0.51];
    [documentView addSubview:perfPlot];

// Initialize the performance-by-time plot.  We set the color for kEOTWrong to clear, because we don't 
// want to see those values.  They are mirror image to the correct data

    perfTimePlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
    for (p = 0; p < kEOTs; p++) {
        performanceByTime[p] = [[NSMutableArray alloc] init];
        for (index = 0; index < kMaxTimes; index++) {
            [performanceByTime[p] addObject:[[LLBinomDist alloc] init]];
        }        
        [perfTimePlot addPlot:performanceByTime[p] plotColor:[LLStandardDataEvents eotColor:p]];
    }
    [perfTimePlot setXAxisLabel:@"Time (ms)"];
    [perfTimePlot.scale setAutoAdjustYMax:NO];
    perfTimePlot.scale.height = 1;
    [perfTimePlot setHighlightYRangeFrom:0.49 to:0.51];
    [documentView addSubview:perfTimePlot];
    
    [perfTimePlot setXAxisTickLabels:timeLabelArray];

// Initialize the histogram views
    
    histScaling = [[LLViewScale alloc] init];
    for (h = 0; h < kMaxOriChanges; h++) {
        hist[h] = [self myInitHist:histScaling data:rtDist[h]];
    }
    histHighlightIndex = -1;

    [zoomButton.cell setBordered:NO];
    [zoomButton.cell setBezeled:YES];
    zoomButton.cell.font = [NSFont labelFontOfSize:10.0];

// Work down from the default window max size to a default content max size, which 
// we will use as a reference for setting window max size when the view scaling is changed.

    [self checkParams];
    [self changeResponseTimeMS];
}

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_blockStatus length:sizeof(BlockStatus)];
   [self checkParams];
}

- (void)maxTargetTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    [eventData getBytes:&maxTargetTimeMS length:sizeof(long)];
    [self checkTimeParams];
}

- (void)minTargetTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    [eventData getBytes:&minTargetTimeMS length:sizeof(long)];
    [self checkTimeParams];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long index, p, bin;
        
    [reactTimes makeObjectsPerformSelector:@selector(clear)];
    for (p = 0; p < kEOTs; p++) {
        [performance[p] makeObjectsPerformSelector:@selector(clear)];
        [performanceByTime[p] makeObjectsPerformSelector:@selector(clear)];
    }
    for (index = 0; index < kMaxOriChanges; index++) {
        for (bin = 0; bin < kMaxRT; bin++) {
            rtDist[index][bin] = 0;
        }
    }
    reactPlot.scale.height = 100;                    // Reset scaling as well
    [self.window.contentView setNeedsDisplay:YES];
}

- (void)reactMS:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long newReactMS;
    
    [eventData getBytes:&newReactMS length:sizeof(long)];
    if (responseTimeMS != newReactMS) {
        responseTimeMS = newReactMS;
        [self changeResponseTimeMS];
    }
}

- (void)saccade:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    if (targetOnTimeMS > 0) {
        reactTimeMS = eventTime.unsignedLongValue - targetOnTimeMS;
    }
}

- (void)stimulusOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    if (stimStartTimeMS == 0) {
        stimStartTimeMS = eventTime.unsignedLongValue;
    }
}

- (void)targetOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    if (targetOnTimeMS == 0) {
        targetOnTimeMS = eventTime.unsignedLongValue;
    }
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long taskMode;
    
    [eventData getBytes:&taskMode length:sizeof(long)];
    if (taskMode == kTaskIdle) {
        if (histHighlightIndex >= 0) {
            [hist[histHighlightIndex] setHighlightHist:NO];
            histHighlightIndex = -1;
        }
        [reactPlot setHighlightXRangeFrom:0 to:0];
        [perfPlot setHighlightXRangeFrom:0 to:0];
        [perfTimePlot setHighlightXRangeFrom:0 to:0];
    }
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long targetOnEstimateMS;
    
    [eventData getBytes:&_trial length:sizeof(TrialDesc)];
    reactTimeMS = stimStartTimeMS = targetOnTimeMS = 0;
    
    // Highlight the appropriate RT histogram
    if (self.trial.catchTrial) {
        [reactPlot setHighlightXRangeFrom:0.0 to:0.0];
        [perfPlot setHighlightXRangeFrom:0.0 to:0.0];
        if (histHighlightIndex >= 0) {
            [hist[histHighlightIndex] setHighlightHist:NO];
            histHighlightIndex = -1;
        }
    }
    else if (histHighlightIndex != self.trial.orientationChangeIndex) {
        if (histHighlightIndex >= 0) {
            [hist[histHighlightIndex] setHighlightHist:NO];
        }
        histHighlightIndex = self.trial.orientationChangeIndex;
        if (histHighlightIndex >= 0) {
            [hist[histHighlightIndex] setHighlightHist:YES];
            [reactPlot setHighlightXRangeFrom:histHighlightIndex - 0.25 to:histHighlightIndex + 0.25];
            [perfPlot setHighlightXRangeFrom:histHighlightIndex - 0.25 to:histHighlightIndex + 0.25];
        }
    }
    targetOnEstimateMS = (self.trial.targetOnTimeMS > 0) ? self.trial.targetOnTimeMS : maxTargetTimeMS;
    timeIndex = ((float)targetOnEstimateMS - minTargetTimeMS) /
                            (maxTargetTimeMS - minTargetTimeMS) * kMaxTimes;
    timeIndex = MAX(0, MIN(timeIndex, kMaxTimes - 1));
    [perfTimePlot setHighlightXRangeFrom:timeIndex - 0.25 to:timeIndex + 0.25];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long level, eot, minN, eotCode, ignoredValue, wrongValue, brokeValue, dirChangeIndex;
    long levels = self.blockStatus.changes;
    
    [eventData getBytes:&eotCode length:sizeof(long)];
    ignoredValue = wrongValue = brokeValue = 0;
    switch (eotCode) {
    case kEOTBroke:
        brokeValue = 1;
        break;
    case kEOTWrong:
        wrongValue = 1;
        break;
    case kEOTIgnored:
        ignoredValue = 1;
        break;
    case kEOTCorrect:
    case kEOTFailed:
    default:
        break;
    }
    
    // For performance as a function of time, we simple record events as they occurred, assigning them
    // each to the time that the change would have occurred.
    if (targetOnTimeMS == 0) {                              // got no target this trial
        targetOnTimeMS = self.trial.targetOnTimeMS;         // self.trial.targetOnTimeMS is estimate of target time
    }
    else {
        targetOnTimeMS -= stimStartTimeMS;                  // we got a target, convert from time of day
    }
    for (eot = 0; eot < kEOTs; eot++) {
        [performanceByTime[eot][timeIndex] addValue:((eot == eotCode) ? 1 : 0)];
    }
    for (level = 0, minN = LONG_MAX; level < levels; level++) {
        for (eot = 0; eot < kEOTs; eot++) {
            if (eot != kEOTBroke && eot != kEOTIgnored) {
                minN = MIN(minN, [performance[eot][level] n]);
            }
        }
    }
    [perfPlot setTitle:[NSString stringWithFormat:@"Trial Outcomes (n >= %ld)", minN]];
    [self->perfPlot setNeedsDisplay:YES];
    if (eotCode < kEOTs) {
        for (level = (levels > 1) ? 1 : 0; level < kMaxTimes; level++) {
            [performanceByTime[kEOTIgnored][level] addValue:ignoredValue];
        }
    }
    for (level = (levels > 1) ? 1 : 0, minN = LONG_MAX; level < kMaxTimes; level++) {
        for (eot = 0; eot < kEOTs; eot++) {
            if (eot != kEOTBroke && eot != kEOTIgnored) {
                minN = MIN(minN, [performanceByTime[eot][level] n]);
            }
        }
    }
    [self->perfTimePlot setTitle:[NSString stringWithFormat:@"Trial Outcomes (n >= %ld)", minN]];
    [self->perfTimePlot setNeedsDisplay:YES];

    // No further updates on catch trials
    if (self.trial.catchTrial == YES) {
        return;
    }
    dirChangeIndex = self.trial.orientationChangeIndex;
    
    // Process reaction time on correct trials only

    if (eotCode == kMyEOTCorrect && reactTimeMS > 0) {
        [reactTimes[dirChangeIndex] addValue:reactTimeMS];
        if (reactTimeMS < kMaxRT) {
            rtDist[dirChangeIndex][reactTimeMS]++;
            [self->hist[dirChangeIndex] setNeedsDisplay:YES];
        }
        for (level = (levels > 1) ? 1 : 0, minN = LONG_MAX; level < levels; level++) {
            minN = MIN(minN, [reactTimes[level] n]);
        }
        [reactPlot setTitle:[NSString stringWithFormat:@"Reaction Times (n >= %ld)", minN]];
        [self->reactPlot setNeedsDisplay:YES];
    }

    // For behavior as a function of change increment, we increment the counts of different eots in a customized way.
    // We want corrects and fails to add to 100%, because these are outcomes of completed trials.  Because they are
    // perfectly complementary, we only display the corrects.  Ignores, breaks and wrongs (early) are
    // computed to be percentages of all trials for change values (but not for times)
    // because they occur before a change value is defined.
    switch (eotCode) {
    case kEOTCorrect:
            [performance[kEOTCorrect][dirChangeIndex] addValue:1];
        break;
    case kEOTFailed:
            [performance[kEOTCorrect][dirChangeIndex] addValue:0];
        break;
    case kEOTBroke:
    case kEOTWrong:
    case kEOTIgnored:
    default:
        break;
    }
    if (eotCode < kEOTs) {
        for (level = 0; level < levels; level++) {
            [performance[kEOTIgnored][level] addValue:ignoredValue];
            [performance[kEOTBroke][level] addValue:brokeValue];
            [performance[kEOTWrong][level] addValue:wrongValue];
        }
    }
}

@end
