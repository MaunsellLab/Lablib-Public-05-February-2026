//
// TOBehaviorController.m
// TwoOpto
//
// Window with summary information about behavioral performance.
//
// Copyright 2006-2026 All rights reserved.
//

#define NoGlobals

#import "TO.h"
#import "TOBehaviorController.h"
#import "TOUtilities.h"
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLBinomDist.h>

#define kContentWidthPix    (kPlots * kPlotWidthPix + (kPlots + 1) * kMarginPix)
#define kHistHeightPix      150
#define kHistsPerRow        6
#define kHistWidthPix       ((kContentWidthPix - (kHistsPerRow + 1) * kMarginPix) / kHistsPerRow)
#define kMarginPix          10
#define kPlotBinsDefault    10
#define kPlotHeightPix      250
#define kPlots              3
#define kPlotWidthPix       300
#define kXTickSpacing       100

#define contentHeightPix    (kPlotHeightPix + kHistHeightPix * histRows + (histRows + 2) * kMarginPix)
#define displayedHists      (MIN(kTrialTypes, kMaxStimuli))
#define histRows            (ceil(displayedHists / (double)kHistsPerRow))

@interface TOBehaviorController()
@property long reactMS;
@end

@implementation TOBehaviorController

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
    BOOL dirty = NO;
    BlockStatus *pCurrent = &blockStatus;
    BlockStatus *pLast = &lastBlockStatus;
    for (TrialType index = 0; index < kTrialTypes; index++) {
        dirty |= (pCurrent->contrastValuesPC[index] != pLast->contrastValuesPC[index]);
        dirty |= (pCurrent->power0ValuesMW[index] != pLast->power0ValuesMW[index]);
        dirty |= (pCurrent->power1ValuesMW[index] != pLast->power1ValuesMW[index]);
        dirty |= (pCurrent->repsPerBlock != pLast->repsPerBlock);
        lastBlockStatus = blockStatus;
    }
    if (dirty) {
        for (TrialType index = 0; index < kTrialTypes; index++) {
            double contrastPC = blockStatus.contrastValuesPC[index];
            double opto0MW = blockStatus.power0ValuesMW[index];
            double opto1MW = blockStatus.power1ValuesMW[index];
            [hist[index] setTitle:[NSString stringWithFormat:@"%.0f%%/%.*f/%.*f", contrastPC,
                        [LLTextUtil precisionForValue:opto0MW significantDigits:2], opto0MW,
                        [LLTextUtil precisionForValue:opto1MW significantDigits:2], opto1MW]];
            [hist[index] setNeedsDisplay:YES];
        }
    }
}

- (instancetype)init;
{
    return [super initWithWindowNibName:@"TOBehaviorController"];
}

- (LLHistView *)initializeHistogram:(LLViewScale *)scale data:(double *)data;
{
    LLHistView *h;
    
    h = [[LLHistView alloc] initWithFrame:NSMakeRect(0, 0, kHistWidthPix, kHistHeightPix) scaling:scale];
    [h setData:data length:kMaxRTMS color:[NSColor colorWithDeviceRed:0.0 green:0.0 blue:1.0 alpha:0.6]];
    [h setPlotBins:kPlotBinsDefault];
    [h setAutoBinWidth:YES];
    [h setSumWhenBinning:YES];
    [h hide:YES];
    [documentView addSubview:h];
    return h;
}

- (void)makeTimeLabels;
{
    [timeLabelArray removeAllObjects];
    for (long index = 0; index < targetTimeIndices; index++) {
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
    [self->reactPlot setFrameOrigin:NSMakePoint(kMarginPix, histRows * (kHistHeightPix + kMarginPix) + kMarginPix)];
    [self->perfPlot setFrameOrigin:NSMakePoint(kMarginPix + (kPlotWidthPix + kMarginPix),
                                         histRows * (kHistHeightPix + kMarginPix) + kMarginPix)];

    // Position and hide/show the individual histograms

    for (long level = 0; level < kMaxStimuli; level++) {
        if (level < displayedHists) {
            [self->hist[level] hide:NO];
            long row = level / kHistsPerRow;
            long column = (level % kHistsPerRow);
            [self->hist[level] setFrameOrigin:NSMakePoint(kMarginPix + column * (kHistWidthPix + kMarginPix),
                    kMarginPix + (histRows - row - 1) * (kHistHeightPix + kMarginPix))];
            if (row == histRows - 1) {
                [self->hist[level] setXAxisLabel:@"Time (ms)"];
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                [self->hist[level] setNeedsDisplay:YES];
            });
        }
        else {
            [self->hist[level] hide:YES];
        }
    }

    // Set the window to the correct size for the new number of rows and columns, forcing a
    // re-draw of all the exposed histograms.

    self->documentView.frame = NSMakeRect(0, 0, kContentWidthPix, contentHeightPix);
    [super setBaseMaxContentSize:NSMakeSize(kContentWidthPix, contentHeightPix)];
}

- (void) windowDidLoad;
{
    long index, p, h;

    [super windowDidLoad];
    documentView = scrollView.documentView;
    timeLabelArray = [[NSMutableArray alloc] init];
    xAxisContrastLabels = [[NSMutableArray alloc] initWithObjects:@"V", @"V/O0", @"V/O1", @"V/O0/O1", @"V+", nil];

    // Initialize the reaction time plot

    reactTimes = [[NSMutableArray alloc] init];
    for (index = 0; index < kMaxStimuli; index++) {
        [reactTimes addObject:[[LLNormDist alloc] init]];
    }
    reactPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
    [reactPlot addPlot:reactTimes plotColor:nil];
    [reactPlot setXAxisTickLabels:xAxisContrastLabels];
    reactPlot.numPoints = kTrialTypes;
    [reactPlot setXAxisLabel:@"Trial Type"];
    [documentView addSubview:reactPlot];

    // Initialize the detection plot.  We set the color for kEOTFail to clear, because we don't
    // want to see those values.  They simply mirror to the correct data

    perfPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
    for (p = 0; p < kEOTs; p++) {
        performance[p] = [[NSMutableArray alloc] init];
        for (index = 0; index < kMaxStimuli; index++) {
            [performance[p] addObject:[[LLBinomDist alloc] init]];
        }        
        [perfPlot addPlot:performance[p] plotColor:[LLStandardDataEvents eotColor:p]];
    }
    [perfPlot setXAxisTickLabels:xAxisContrastLabels];
    [perfPlot.scale setAutoAdjustYMax:NO];
    perfPlot.scale.height = 1;
    perfPlot.numPoints = kTrialTypes;
    [perfPlot setXAxisLabel:@"Trial Type"];
    [documentView addSubview:perfPlot];

// Initialize the reaction time histogram views
    
    histScaling = [[LLViewScale alloc] init];
    for (h = 0; h < kMaxStimuli; h++) {
        hist[h] = [self initializeHistogram:histScaling data:rtDist[h]];
    }
    [self positionPlots];
    changeHighlightIndex = -1;

    [zoomButton.cell setBordered:NO];
    [zoomButton.cell setBezeled:YES];
    zoomButton.cell.font = [NSFont labelFontOfSize:10.0];

// Work down from the default window max size to a default content max size, which 
// we will use as a reference for setting window max size when the view scaling is changed.

    [self checkParams];
    [self changeReactMS];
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
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long index, p, bin;
        
    [reactTimes makeObjectsPerformSelector:@selector(clear)];
    for (p = 0; p < kEOTs; p++) {
        [performance[p] makeObjectsPerformSelector:@selector(clear)];
    }
    for (index = 0; index < kMaxStimuli; index++) {
        for (bin = 0; bin < kMaxRTMS; bin++) {
            rtDist[index][bin] = 0;
        }
    }
    reactPlot.scale.height = 100;                    // Reset scaling as well
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.window.contentView setNeedsDisplay:YES];
    });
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
    changeHighlightIndex = trial.stimulusIndex;
    if (changeHighlightIndex >= 0) {
        [hist[changeHighlightIndex] setHighlightHist:YES];
    }
    [reactPlot setHighlightXRangeFrom:changeHighlightIndex - 0.25 to:changeHighlightIndex + 0.25];
    [perfPlot setHighlightXRangeFrom:changeHighlightIndex - 0.25 to:changeHighlightIndex + 0.25];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eot, level, minN, eotCode, ignoredValue, wrongValue, brokeValue, levels;
    
    [eventData getBytes:&eotCode length:sizeof(eotCode)];
    levels = kTrialTypes;
    
// Process reaction time on correct trials only

    if ((eotCode == kEOTCorrect) & (reactTimeMS > 0)) {

        [reactTimes[trial.stimulusIndex] addValue:reactTimeMS];
        if (reactTimeMS < kMaxRTMS) {
            rtDist[trial.stimulusIndex][reactTimeMS]++;
                [self->hist[self->trial.stimulusIndex] setNeedsDisplay:YES];
        }
        for (level = (levels > 1) ? 1 : 0, minN = LONG_MAX; level < levels; level++) {
            minN = MIN(minN, [reactTimes[level] n]);
        }
            [self->reactPlot setTitle:[NSString stringWithFormat:@"Reaction Times (n >= %ld)", minN]];
            [self->reactPlot setNeedsDisplay:YES];
    }
    
// For behavior as a function of change increment, we increment the counts of different eots in a customized way.  
// We want corrects and fails to add to 100%, because these are outcomes of completed trials.  Because they are
// perfectly complementary, we only display the corrects.  Ignores, breaks and wrongs (early) are
// computed to be percentages of all trials for change values (but not for times)
// because they occur before a change value is defined.   
    
    ignoredValue = wrongValue = brokeValue = 0;
    switch (eotCode) {
    case kEOTCorrect:
            [performance[kEOTCorrect][trial.stimulusIndex] addValue:1];
        break;
    case kEOTFailed:
            [performance[kEOTCorrect][trial.stimulusIndex] addValue:0];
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
    if (eotCode < kEOTs) {
        for (level = 0; level < levels; level++) {
            [performance[kEOTIgnored][level] addValue:ignoredValue];
            [performance[kEOTBroke][level] addValue:brokeValue];
            [performance[kEOTWrong][level] addValue:wrongValue];
        }
    }
 
    // Figure out the minimum number of counts for each point
    
    for (level = 0, minN = LONG_MAX; level < levels; level++) {
        for (eot = 0; eot < kEOTs; eot++) {
            if (eot != kEOTBroke && eot != kEOTIgnored) {
                minN = MIN(minN, [performance[eot][level] n]);
            }
        }
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [self->perfPlot setTitle:[NSString stringWithFormat:@"Trial Outcomes (n >= %ld)", minN]];
        [self->perfPlot setNeedsDisplay:YES];
    });
}

@end
