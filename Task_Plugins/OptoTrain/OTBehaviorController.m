//
// OTBehaviorController.m
// OptoTrain
//
// Window with summary information about behavioral performance.
//
// Copyright 2006-2026 All rights reserved.
//

#define NoGlobals

#import "OT.h"
#import "OTBehaviorController.h"
#import "OTUtilities.h"
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLBinomDist.h>
#import <Lablib/LLViewUtilities.h>

#define kContentWidthPix    (kPlots * kPlotWidthPix + (kPlots + 1) * kMarginPix)
#define kHistHeightPix      150
#define kHistsPerRow        4
#define kHistWidthPix       ((kPlotWidthPix - kMarginPix) / 2)
#define kMarginPix          10
#define kPlotBinsDefault    10
#define kPlotHeightPix      250
#define kPlots              2
#define kPlotWidthPix       300
#define kXTickSpacing       100

#define contentHeightPix    (2 * kPlotHeightPix + kHistHeightPix * histRows + (histRows + 3) * kMarginPix)
#define displayedHists      (MIN(self->blockStatus.numStim, kMaxStimuli))
#define histRows            (ceil(displayedHists / (double)kHistsPerRow))

@interface OTBehaviorController()
{
    BlockStatus     blockStatus;
    long            currentStimIndex;
    NSView          *documentView;
    LLHistView      *hist[kMaxStimuli];
    LLViewScale     *histScaling;
    long            changeHighlightIndex;
    NSMutableArray  *labelArray;
    BlockStatus     lastBlockStatus;
    NSMutableArray<LLBinomDist *> *performance[kNumOptoTypes][kEOTs];         // array of LLBinomDist
    LLPlotView      *perfPlots[kNumOptoTypes];
    LLPlotView      *reactPlots[kNumOptoTypes];
    long            reactTimeMS;
    NSMutableArray<LLNormDist *> *reactTimes[kNumOptoTypes];   // arrays of LLNormDist
    double          rtDist[kNumOptoTypes][kMaxStimuli][kMaxRTMS];
    StimSetting     stimSetting;
    long            stimStartTimeMS;
    long            targetTimeIndices;
    NSMutableArray  *timeLabelArray;
    TrialDesc       trial;
    BOOL            useContrastLabels;
    NSMutableArray  *xAxisContrastLabels;
}

@property long reactMS;

@end

@implementation OTBehaviorController

- (void)changeReactMS;
{
    long index, base, labelSpacing;
    long factors[] = {1, 2, 5};
 
    // Find the appropriate spacing for x axis labels
    index = 0;
    base = 1;
    while ((self.reactMS / kXTickSpacing) / (base * factors[index]) > 2) {
        index = (index + 1) % (sizeof(factors) / sizeof(long));
        if (index == 0) {
            base *= 10;
        }
    }
    labelSpacing = base * factors[index];

    // Change the ticks and tick label spacing for each histogram
    long h;
    for (h = 0; h < kMaxStimuli; h++) {
        [self->hist[h] setDataLength:MIN(self.reactMS, kMaxRTMS)];
        [self->hist[h] setDisplayXMin:0 xMax:MAX(1, MIN(self.reactMS, kMaxRTMS))];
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
    if (pCurrent->numStim == 0) {                                // not yet initialized
        return;
    }
    if (pCurrent->numStim != pLast->numStim) {
        dirty = YES;
        pLast->numStim = pCurrent->numStim;
    }
    for (index = 0; index < pCurrent->numStim; index++) {
        if (pCurrent->contrastValuesPC[index] != pLast->contrastValuesPC[index]) {
            dirty = YES;
            pLast->contrastValuesPC[index] = pCurrent->contrastValuesPC[index];
        }
        if (pCurrent->powerValues[index] != pLast->powerValues[index]) {
            dirty = YES;
            pLast->powerValues[index] = pCurrent->powerValues[index];
        }
        if (pCurrent->repsPerBlock != pLast->repsPerBlock) {
            dirty = YES;
            pLast->repsPerBlock = pCurrent->repsPerBlock;
        }
    }
    if (!dirty) {
        return;
    }
    [self makeLabels];
    for (OptoTypes oType = 0; oType < kNumOptoTypes; oType++) {
        reactPlots[oType].numPoints = pCurrent->numStim;
        perfPlots[oType].numPoints = pCurrent->numStim;
    }
    [self positionPlots];
}

- (void)makeLabels;        // make X labels for contrast and delays
{
    [labelArray removeAllObjects];
    [xAxisContrastLabels removeAllObjects];
    for (long index = 0; index < blockStatus.numStim; index++) {
        NSString *string = [NSString stringWithFormat:@"%.*f",
                  [LLTextUtil precisionForValue:blockStatus.contrastValuesPC[index] significantDigits:2],
                  blockStatus.contrastValuesPC[index]];
        [labelArray addObject:string];
        if ((blockStatus.numStim >= 6) && ((index % 2) == (blockStatus.numStim % 2))) {
            [xAxisContrastLabels addObject:@""];
        }
        else {
            [xAxisContrastLabels addObject:string];
        }
    }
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
//    dispatch_async(dispatch_get_main_queue(), ^{
    for (OptoTypes oType = 0; oType < kNumOptoTypes; oType++) {
        long yPix = histRows * (kHistHeightPix + kMarginPix) + kMarginPix + oType * (kPlotHeightPix + kMarginPix);
        [self->reactPlots[oType] setFrameOrigin: NSMakePoint(kMarginPix,yPix)];
        [self->perfPlots[oType] setFrameOrigin:NSMakePoint(kMarginPix + (kPlotWidthPix + kMarginPix), yPix)];
    }
    // Position and hide/show the individual histograms
    for (long level = 0; level < kMaxStimuli; level++) {
        if (level < displayedHists) {
            long row = level / kHistsPerRow;
            long column = (level % kHistsPerRow);
            [self->hist[level] setFrameOrigin:NSMakePoint(kMarginPix + column * (kHistWidthPix + kMarginPix),
                    kMarginPix + (histRows - row - 1) * (kHistHeightPix + kMarginPix))];
            self->hist[level].title = [NSString stringWithFormat:@"Contrast %@%%", self->labelArray[level]];
            self->hist[level].xAxisLabel = (row == histRows - 1) ? @"Time (ms)" : @"";
            self->hist[level].hidden = NO;
            self->hist[level].needsDisplay = YES;
        }
        else {
            self->hist[level].hidden = YES;
        }
    }
    // Set the window to the correct size for the new number of rows and columns, forcing a
    // re-draw of all the exposed histograms.
    self->documentView.frame = NSMakeRect(0, 0, kContentWidthPix, contentHeightPix);
    [super setMaxContentSize:NSMakeSize(kContentWidthPix, contentHeightPix)];
//    });
}

- (LLHistView *)setupHist:(LLViewScale *)scale noStimData:(double *)noStimData stimData:(double *)stimData;
{
    LLHistView *h;
    
    h = [[LLHistView alloc] initWithFrame:NSMakeRect(0, 0, kHistWidthPix, kHistHeightPix) scaling:scale];
    [h setData:noStimData length:kMaxRTMS color:[NSColor colorWithDeviceRed:0.2 green:0.2 blue:0.2 alpha:0.5]];
    [h setData:stimData length:kMaxRTMS color:[NSColor colorWithDeviceRed:0.5 green:0.5 blue:1.0 alpha:0.5]];
    [h setPlotBins:kPlotBinsDefault];
    [h setAutoBinWidth:YES];
    [h setSumWhenBinning:YES];
    h.hidden = YES;
    [documentView addSubview:h];
    return h;
}

- (void) windowDidLoad;
{
    NSColor *rtPlotColors[kNumOptoTypes] = {[NSColor colorWithDeviceRed:0.2 green:0.2 blue:0.2 alpha:1],
                                            [NSColor colorWithDeviceRed:0.5 green:0.5 blue:1.0 alpha:1]};
    [super windowDidLoad];
    documentView = self.scrollView.documentView;
    labelArray = [[NSMutableArray alloc] init];
    timeLabelArray = [[NSMutableArray alloc] init];
    xAxisContrastLabels = [[NSMutableArray alloc] init];
    [self makeLabels];

    // Initialize the reaction time and performance plots
    for (OptoTypes oType = 0; oType < kNumOptoTypes; oType++) {
        reactTimes[oType] = [[NSMutableArray alloc] init];
        for (long index = 0; index < kMaxStimuli; index++) {
            [reactTimes[oType] addObject:[[LLNormDist alloc] init]];
        }
        reactPlots[oType] = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
        [reactPlots[oType] addPlot:reactTimes[oType] plotColor:rtPlotColors[oType]];
        [reactPlots[oType] setXAxisTickLabels:xAxisContrastLabels];
        [reactPlots[oType] setXAxisLabel:@"Contrast (%)"];
        [documentView addSubview:reactPlots[oType]];

        // Initialize the detection plot.  We set the color for kEOTFail to clear, because we don't
        // want to see those values.  They simply mirror to the correct data
        perfPlots[oType] = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
        for (long p = 0; p < kEOTs; p++) {
            performance[oType][p] = [[NSMutableArray alloc] init];
            for (long index = 0; index < kMaxStimuli; index++) {
                [performance[oType][p] addObject:[[LLBinomDist alloc] init]];
            }
            [perfPlots[oType] addPlot:performance[oType][p] plotColor:[LLStandardDataEvents eotColor:p]];
        }
        [perfPlots[oType] setXAxisTickLabels:xAxisContrastLabels];
        [perfPlots[oType].scale setAutoAdjustYMax:NO];
        perfPlots[oType].scale.height = 1;
        [perfPlots[oType] setXAxisLabel:@"Contrast (%)"];
        [documentView addSubview:perfPlots[oType]];
    }

// Initialize the reaction time histogram views
    
    histScaling = [[LLViewScale alloc] init];
    for (long h = 0; h < kMaxStimuli; h++) {
        hist[h] = [self setupHist:histScaling noStimData:rtDist[kNoOptoStim][h] stimData:rtDist[kOptoStim][h]];
    }
    changeHighlightIndex = -1;
    
    // Work down from the default window max size to a default content max size, which
    // we will use as a reference for setting window max size when the view scaling is changed.
    [self checkParams];
    [self changeReactMS];
}

// MARK: Lablib Event Handlers

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
    [self checkParams];
}

// Time of the response on a given trial

- (void)reactTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&reactTimeMS length:sizeof(reactTimeMS)];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    for (OptoTypes oType = 0; oType < kNumOptoTypes; oType++) {
        for (long index = 0; index < kMaxStimuli; index++) {
            for (long bin = 0; bin < kMaxRTMS; bin++) {
                rtDist[oType][index][bin] = 0;
            }
        }
        for (long p = 0; p < kEOTs; p++) {
            [performance[oType][p] makeObjectsPerformSelector:@selector(clear)];
        }
        [reactTimes[oType] makeObjectsPerformSelector:@selector(clear)];
        reactPlots[oType].scale.height = 100;                                           // Reset scaling as well
    }
    [LLViewUtilities markAllViewsInWindowForDisplay:self.window];
}

// Response time limit

- (void)reactMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long newReactMS;
    
    [eventData getBytes:&newReactMS length:sizeof(long)];
    if (self.reactMS != newReactMS) {
        self.reactMS = newReactMS;
        [self changeReactMS];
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
        for (OptoTypes oType = 0; oType < kNumOptoTypes; oType++) {
            [reactPlots[oType] setHighlightXRangeFrom:0 to:0];
            [perfPlots[oType] setHighlightXRangeFrom:0 to:0];
       }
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
    changeHighlightIndex = trial.stimulusIndex;
    if (changeHighlightIndex >= 0) {
        [hist[changeHighlightIndex] setHighlightHist:YES];
    }
    if (trial.optoIndex < kNoOptoStim || trial.optoIndex > kOptoStim) {
        NSLog(@"OTBehaviorController: invalid optoIndex: %ld", trial.optoIndex);
    }
    [reactPlots[trial.optoIndex] setHighlightXRangeFrom:changeHighlightIndex - 0.25 to:changeHighlightIndex + 0.25];
    [perfPlots[trial.optoIndex] setHighlightXRangeFrom:changeHighlightIndex - 0.25 to:changeHighlightIndex + 0.25];
    [reactPlots[1 - trial.optoIndex] setHighlightXRangeFrom:0 to:0];
    [perfPlots[1 - trial.optoIndex] setHighlightXRangeFrom:0 to:0];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    NSString *titleStr[kNumOptoTypes] = {@"No Opto", @"Opto"};

    long OTEotCode;
    [eventData getBytes:&OTEotCode length:sizeof(OTEotCode)];
    
// Process reaction time on correct trials only

    if ((OTEotCode == kEOTCorrect) & (reactTimeMS > 0)) {
        [reactTimes[trial.optoIndex][trial.stimulusIndex] addValue:reactTimeMS];
        if (reactTimeMS < kMaxRTMS) {
            rtDist[trial.optoIndex][trial.stimulusIndex][reactTimeMS]++;
            self->hist[self->trial.stimulusIndex].needsDisplay = YES;
        }
        long minN = LONG_MAX;
        for (long level = 0; level < blockStatus.numStim; level++) {
            if (blockStatus.numRepsEachStim[trial.optoIndex][level] > 0) {
                minN = MIN(minN, reactTimes[trial.optoIndex][level].n);
            }
        }
        reactPlots[trial.optoIndex].title = [NSString stringWithFormat:@"%@ Reaction Times (n >= %ld)",
                                             titleStr[trial.optoIndex], minN];
        reactPlots[trial.optoIndex].needsDisplay = YES;
    }
    
    // For behavior as a function of change increment, we increment the counts of different eots in a customized way.
    // We want corrects and fails to add to 100%, because these are outcomes of completed trials.  Because they are
    // perfectly complementary, we only display the corrects.  Ignores, breaks and wrongs (early) are
    // computed to be percentages of all trials for change values (but not for times)
    // because they occur before a change value is defined.
    long ignoredValue = 0;
    long wrongValue = 0;
    long brokeValue = 0;
    switch (OTEotCode) {
    case kEOTCorrect:
            [performance[trial.optoIndex][kEOTCorrect][trial.stimulusIndex] addValue:1];
        break;
    case kEOTFailed:
            [performance[trial.optoIndex][kEOTCorrect][trial.stimulusIndex] addValue:0];
        break;
    case kEOTBroke:
        brokeValue = 1;
        break;
    case kEOTWrong:
        wrongValue = 1;
        break;
    case kEOTIgnored:
        ignoredValue = 1;
        break;
    default:
        break;
    }
    if (OTEotCode < kEOTs) {
        long minN = LONG_MAX;
        for (long level = 0; level < blockStatus.numStim; level++) {
            [performance[trial.optoIndex][kEOTIgnored][level] addValue:ignoredValue];
            [performance[trial.optoIndex][kEOTBroke][level] addValue:brokeValue];
            [performance[trial.optoIndex][kEOTWrong][level] addValue:wrongValue];
            // Figure out the minimum number of correct/failed counts for each point
            if (blockStatus.numRepsEachStim[trial.optoIndex][level] > 0) {
                minN = MIN(minN, performance[trial.optoIndex][kEOTCorrect][level].n +
                           performance[trial.optoIndex][kEOTFailed][level].n);
            }
        }
        perfPlots[trial.optoIndex].title = [NSString stringWithFormat:@"%@ Trial Outcomes (n >= %ld)",
                                            titleStr[trial.optoIndex], minN];
        perfPlots[trial.optoIndex].needsDisplay = YES;
    }
}

@end
