//
// OKPBehaviorController.m
// OKPower
//
// Window with summary information about behavioral performance.
//
// Copyright 2006-2026. All rights reserved.
//

#define NoGlobals

#import "OKPBehaviorController.h"
#import "OKPUtilities.h"
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLBinomDist.h>
#import <Lablib/LLPointDist.h>

#define kContentWidthPix    (kPlots * kPlotWidthPix + (kPlots + 1) * kMarginPix)
#define kHistHeightPix      150
#define kHistsPerRow        (kPlots * 2)
#define kHistWidthPix       ((kContentWidthPix - (kHistsPerRow + 1) * kMarginPix) / kHistsPerRow)
#define kMarginPix          10
#define kPlotBinsDefault    10
#define kPlotHeightPix      250
#define kPlots              2
#define kPlotWidthPix       300
#define kXTickSpacing       100

#define contentHeightPix    (kPlotHeightPix + kHistHeightPix * histRows + (histRows + 2) * kMarginPix)
#define displayedHists      (MIN(self->blockStatus.numVisualStim, kMaxVisStim))
#define histRows            (ceil(displayedHists / (double)kHistsPerRow))

#define kColorSeqInit       {6, 2, 7}

@implementation OKPBehaviorController

- (void)changeResponseTimeMS;
{
    long h, index, base, labelSpacing;
    long factors[] = {1, 2, 5};
 
    // Find the appropriate spacing for x axis labels
    index = 0;
    base = 1;
    while ((responseLimitMS / kXTickSpacing) / (base * factors[index]) > 2) {
        index = (index + 1) % (sizeof(factors) / sizeof(long));
        if (index == 0) {
            base *= 10;
        }
    }
    labelSpacing = base * factors[index];

    // Change the ticks and tick label spacing for each histogram
    for (h = 0; h < kMaxVisStim; h++) {
        [hist[h] setDataLength:MIN(responseLimitMS, kMaxRTMS)];
        [hist[h] setDisplayXMin:0 xMax:MAX(1, MIN(responseLimitMS, kMaxRTMS))];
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
    
    pCurrent = &blockStatus;
    pLast = &lastBlockStatus;
    if (pCurrent->numVisualStim == 0) {                                // not yet initialized
        return;
    }
    if (pCurrent->numVisualStim != pLast->numVisualStim) {
        dirty = YES;
        pLast->numVisualStim = pCurrent->numVisualStim;
    }
    for (index = 0; index < pCurrent->numVisualStim; index++) {
        if (pCurrent->stimValues[index] != pLast->stimValues[index]) {
            dirty = YES;
            pLast->stimValues[index] = pCurrent->stimValues[index];
        }
        pLast->repsPerBlock = pCurrent->repsPerBlock;
    }
    if (!dirty) {
        return;
    }
    [self makeLabels];
    reactPlot.numPoints = pCurrent->numVisualStim;
    [reactPlot setXAxisLabel:@"Contrast (%)"];
    perfPlot.numPoints = pCurrent->numVisualStim;
    [perfPlot setXAxisLabel:@"Contrast (%)"];
    [self positionPlots];

    // If settings have changed (number of stimulus levels, type of stim, etc.  we reset and redraw
    [self reset:[NSData data] eventTime:@0L]; 
}

- (void)dealloc;
{
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:[self.window isVisible]]
                                              forKey:@"OKPBehaviorWindowVisible"];
}

- (instancetype)init;
{
    self = [super initWithWindowNibName:@"OKPBehaviorController"];
    if (self != 0) {
        [[self window] setFrameAutosaveName:@"OKPBehaviorSettingsWindow"];
    }
    return self;
}

- (LLHistView *)initializeHistogram:(LLViewScale *)scale data:(double **)data;
{
    LLHistView *h;
    long plotColorSeq[kNumOptoMW] = kColorSeqInit;
    
    h = [[LLHistView alloc] initWithFrame:NSMakeRect(0, 0, kHistWidthPix, kHistHeightPix) scaling:scale];

    for (long index = 0; index < kNumOptoMW; index++) {
        [h setData:data[index] length:kMaxRTMS color:[plotColors colorWithIndex:plotColorSeq[index]]];
    }
    [h setPlotBins:kPlotBinsDefault];
    [h setAutoBinWidth:YES];
    [h setSumWhenBinning:YES];
    [h hide:YES];
    [documentView addSubview:h];
    return h;
}

- (void)makeLabels;        // make X labels for powers and delays
{
    long index;
    double stimValue;
    NSString *string;

    [labelArray removeAllObjects];
    [xAxisValueLabels removeAllObjects];
    [xAxisDelayLabels removeAllObjects];
    for (index = 0; index < blockStatus.numVisualStim; index++) {
        stimValue = blockStatus.stimValues[index];
        string = [NSString stringWithFormat:@"%.*f",
                                    [LLTextUtil precisionForValue:stimValue significantDigits:2],  stimValue];
        [labelArray addObject:string];
        if ((blockStatus.numVisualStim >= 6) && ((index % 2) == (blockStatus.numVisualStim % 2))) {
            [xAxisValueLabels addObject:@""];
        }
        else {
            [xAxisValueLabels addObject:string];
        }
    }
    [xAxisDelayLabels addObject:@"None"];
}

- (void)makeTimeLabels;
{
    long index;
    
    [timeLabelArray removeAllObjects];
    for (index = 0; index < targetTimeIndices; index++) {
        if (index % 2) {
            [timeLabelArray addObject:@""];
        }
        else {
            [timeLabelArray addObject:[NSString stringWithFormat:@"%ld", index]];
        }
    }
}

- (void)positionPlots;                              // Position the plots and histograms
{
    long row, column;

    long yPix = histRows * (kHistHeightPix + kMarginPix) + kMarginPix;
    [self->reactPlot setFrameOrigin:NSMakePoint(kMarginPix, yPix)];
    [self->perfPlot setFrameOrigin:NSMakePoint(kMarginPix + (kPlotWidthPix + kMarginPix), yPix)];

    // Position and hide/show the individual histograms
    for (long level = 0; level < kMaxVisStim; level++) {
        if (level < displayedHists) {
            [self->hist[level] hide:NO];
            row = level / kHistsPerRow;
            column = (level % kHistsPerRow);
            [self->hist[level] setFrameOrigin:NSMakePoint(kMarginPix + column * (kHistWidthPix + kMarginPix),
                    kMarginPix + (histRows - row - 1) * (kHistHeightPix + kMarginPix))];
            [self->hist[level] setTitle:[NSString stringWithFormat:@"%@%%", self->labelArray[level]]];
            if (row == histRows - 1) {
                [self->hist[level] setXAxisLabel:@"Time (ms)"];
            }
            [self->hist[level] setNeedsDisplay:YES];
        }
        else {
            [self->hist[level] hide:YES];
        }
    }

    // Set the window to the correct size for the new number of rows and columns, forcing a
    // re-draw of all the exposed histograms.
    CGRect frameRect = NSMakeRect(0, 0, kContentWidthPix, contentHeightPix);
    documentView.frame = frameRect;
    [super setBaseMaxContentSize:frameRect.size];
    NSRect windowRect = [self.window frameRectForContentRect:frameRect];
    windowRect = NSOffsetRect(windowRect, self.window.frame.origin.x, self.window.frame.origin.y);
    windowRect.size.height += 25;               // I don't know why the window persists in over-scrolling
    windowRect.size.width += 25;
    [self.window setFrame:windowRect display:YES animate:YES];
    [self.window setMaxSize:windowRect.size];
}

- (void) windowDidLoad;
{
    long index, p, h;
    long plotColorSeq[kNumOptoMW] = kColorSeqInit;

    [super windowDidLoad];
    plotColors = [[LLPlotColors alloc] init];
    documentView = scrollView.documentView;
    labelArray = [[NSMutableArray alloc] init];
    timeLabelArray = [[NSMutableArray alloc] init];
    xAxisValueLabels = [[NSMutableArray alloc] init];
    xAxisDelayLabels = [[NSMutableArray alloc] init];
    [self makeLabels];

    // Initialize the reaction time plot
    reactPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
    for (long dIndex = 0; dIndex < kNumOptoMW; dIndex++) {
        reactTimes[dIndex] = [[NSMutableArray alloc] init];
        for (index = 0; index < kMaxVisStim; index++) {
            [reactTimes[dIndex] addObject:[[LLNormDist alloc] init]];
        }
        [reactPlot addPlot:reactTimes[dIndex] plotColor:[plotColors colorWithIndex:plotColorSeq[dIndex]]];
    }
    [reactPlot setXAxisTickLabels:xAxisValueLabels];
    [documentView addSubview:reactPlot];
    
    // Initialize the detection plot.  We set the color for kEOTFail to clear, because we don't
    // want to see those values.  They simply mirror to the correct data
    perfPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
    for (p = 0; p < kNumOptoMW; p++) {
        performanceCorr[p] = [[NSMutableArray alloc] init];
        for (index = 0; index < kMaxVisStim; index++) {
            [performanceCorr[p] addObject:[[LLBinomDist alloc] init]];
        }
        [perfPlot addPlot:performanceCorr[p] plotColor:[plotColors colorWithIndex:plotColorSeq[p]]];
    }
    [perfPlot setXAxisTickLabels:xAxisValueLabels];
    [perfPlot.scale setAutoAdjustYMax:NO];
    perfPlot.scale.height = 1;
    [documentView addSubview:perfPlot];

    // Initialize the reaction time histogram views
    histScaling = [[LLViewScale alloc] init];
    for (h = 0; h < kMaxVisStim; h++) {
        double *data[kNumOptoMW] = {rtStimDists[h][0], rtStimDists[h][1], rtStimDists[h][2]};
        hist[h] = [self initializeHistogram:histScaling data:data];
    }
    changeHighlightIndex = -1;
    // Work down from the default window max size to a default content max size, which
    // we will use as a reference for setting window max size when the view scaling is changed.
    [self checkParams];
    [self changeResponseTimeMS];
}

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
    [self checkParams];
}

// Time of the response on a given trial
- (void)reactTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&reactTimeMS length:sizeof(reactTimeMS)];
    if (reactTimeMS == LONG_MAX) {              // make all invalid RTs equal to -1 for simplicity
        reactTimeMS = -1;
    }
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long index, p, bin;

    for (long oIndex = 0; oIndex < kNumOptoMW; oIndex++) {
        [reactTimes[oIndex] makeObjectsPerformSelector:@selector(clear)];
    }
    for (p = 0; p < kNumOptoMW; p++) {
        [performanceCorr[p] makeObjectsPerformSelector:@selector(clear)];
    }
    for (index = 0; index < kMaxVisStim; index++) {
        for (long oIndex = 0; oIndex < kNumOptoMW; oIndex++) {
            for (bin = 0; bin < kMaxRTMS; bin++) {
                rtStimDists[index][oIndex][bin] = 0;
            }
        }
    }
    reactPlot.scale.height = 100;                    // Reset scaling as well
    [self->reactPlot setNeedsDisplay:YES];
    [self->perfPlot setNeedsDisplay:YES];
    for (long h = 0; h < kMaxVisStim; h++) {
        [self->hist[h] setNeedsDisplay:YES];
    }
}

// Response time limit
- (void)responseLimitMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long newResponseLimitMS;
    
    [eventData getBytes:&newResponseLimitMS length:sizeof(long)];
    if (responseLimitMS != newResponseLimitMS) {
        responseLimitMS = newResponseLimitMS;
        [self changeResponseTimeMS];
    }
}

- (void)stimulusOnTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    stimStartTimeMS = eventTime.unsignedLongValue;
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long taskMode;
    
    [eventData getBytes:&taskMode length:sizeof(taskMode)];
    if (taskMode == kTaskIdle) {
        if (changeHighlightIndex >= 0) {
            [hist[changeHighlightIndex] setHighlightHist:NO];
            changeHighlightIndex = -1;
        }
        [reactPlot setHighlightXRangeFrom:0 to:0];
        [perfPlot setHighlightXRangeFrom:0 to:0];
    }
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{    
    [eventData getBytes:&trial length:sizeof(trial)];
    stimStartTimeMS = 0;
    
    // Highlight the appropriate histogram
    if (changeHighlightIndex >= 0) {
        [hist[changeHighlightIndex] setHighlightHist:NO];
    }
    changeHighlightIndex = trial.visualStimIndex;
    if (changeHighlightIndex >= 0) {
        [hist[changeHighlightIndex] setHighlightHist:YES];
    }
    [reactPlot setHighlightXRangeFrom:changeHighlightIndex - 0.25 to:changeHighlightIndex + 0.25];
    [perfPlot setHighlightXRangeFrom:changeHighlightIndex - 0.25 to:changeHighlightIndex + 0.25];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long oIndex, sIndex, eotCode;

    [eventData getBytes:&eotCode length:sizeof(eotCode)];

    // Process reaction time on correct trials or fails within the response time window
    long numStim = blockStatus.numVisualStim;
    if (((eotCode == kEOTCorrect) & (reactTimeMS > 0)) || ((eotCode == kEOTFailed) & (reactTimeMS > 0))) {
        if (reactTimeMS < responseLimitMS) {
            [reactTimes[trial.optoIndex][trial.visualStimIndex] addValue:reactTimeMS];
            rtStimDists[trial.visualStimIndex][trial.optoIndex][reactTimeMS]++;
            [self->hist[self->trial.visualStimIndex] setNeedsDisplay:YES];
        }
        long minN = LONG_MAX;
        for (sIndex = 0; sIndex < numStim; sIndex++) {
            for (oIndex = 0; oIndex < kNumOptoMW; oIndex++) {
                if (blockStatus.numRepsEachValue[sIndex][oIndex] > 0) {
                    minN = MIN(minN, [reactTimes[oIndex][sIndex] n]);
                }
            }
        }
        [self->reactPlot setTitle:[NSString stringWithFormat:@"Reaction Times (n >= %ld)", minN]];
        [self->reactPlot setNeedsDisplay:YES];
    }
    if (eotCode == kEOTCorrect || eotCode == kEOTFailed) {
        [performanceCorr[trial.optoIndex][trial.visualStimIndex] addValue:eotCode == kEOTCorrect];
        long minN = LONG_MAX;
        for (sIndex = 0; sIndex < numStim; sIndex++) {
            for (oIndex = 0; oIndex < kNumOptoMW; oIndex++) {
                if (blockStatus.numRepsEachValue[sIndex][oIndex] > 0) {
                    minN = MIN(minN, [performanceCorr[oIndex][sIndex] n]);
                }
            }
        }
        [perfPlot setTitle:[NSString stringWithFormat:@"Trial Outcomes (n >= %ld)", minN]];
        [self->perfPlot setNeedsDisplay:YES];
    }
}

@end
