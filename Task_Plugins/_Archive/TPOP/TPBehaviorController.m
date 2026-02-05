//
//  TPBehaviorController.m
//  TPOP
//
//  Window with summary information about behavioral performance.
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#define NoGlobals

#import "TP.h"
#import "TPBehaviorController.h"
#import "TPUtilities.h"

#define kContentWidthPix    (kPlots * kPlotWidthPix + (kPlots + 1) * kMarginPix)
#define kHistHeightPix        150
#define kHistsPerRow        6
#define kHistWidthPix        ((kContentWidthPix - (kHistsPerRow + 1) * kMarginPix) / kHistsPerRow)
#define kMarginPix            10
#define kPlotBinsDefault    10
#define kPlotHeightPix        250
#define kPlots                3
#define kPlotWidthPix        300
#define    kXTickSpacing        100

#define contentHeightPix    (kPlotHeightPix + kHistHeightPix * histRows + (histRows + 2) * kMarginPix)
#define displayedHists      (MIN(self->blockStatus.numStim, kMaxStimuli))
#define histRows            (ceil(displayedHists / (double)kHistsPerRow))

@implementation TPBehaviorController

- (void)changeResponseTimeMS;
{
    long index, base, labelSpacing;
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

    dispatch_async(dispatch_get_main_queue(), ^{
        long h;

        for (h = 0; h < kMaxStimuli; h++) {
            [self->hist[h] setDataLength:MIN(self->responseLimitMS, kMaxRTMS)];
            [self->hist[h] setDisplayXMin:0 xMax:MAX(1, MIN(self->responseLimitMS, kMaxRTMS))];
            [self->hist[h] setXAxisTickSpacing:kXTickSpacing];
            [self->hist[h] setXAxisTickLabelSpacing:labelSpacing];
            [self->hist[h] setNeedsDisplay:YES];
        }
    });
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
        if (pCurrent->stimValues[index] != pLast->stimValues[index]) {
            dirty = YES;
            pLast->stimValues[index] = pCurrent->stimValues[index];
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
    reactPlot.points = pCurrent->numStim;
    perfPlot.points = pCurrent->numStim;
    [self positionPlots];

// If settings have changed (number of stimulus levels, type of stim, etc.  we reset and redraw

//    [self reset:[NSData data] eventTime:[NSNumber numberWithLong:0L]]; 
}

// Don't need to release the hists or plots, because they are owned by the window that is being released.

//- (void)dealloc;
//{
//    [labelArray release];
//    [timeLabelArray release];
//    [xAxisContrastLabels release];
//    [xAxisDelayLabels release];
//    [super dealloc];
//}

- (instancetype)init;
{
    self = [super initWithWindowNibName:@"TPBehaviorController" defaults:[NSUserDefaults standardUserDefaults]];
    return self;
}

- (LLHistView *)initializeHistogram:(LLViewScale *)scale data:(double *)data {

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

- (void)makeLabels;        // make X labels for contrast and delays
{
    long index;
    double stimValue;
    NSString *string;

    [labelArray removeAllObjects];
    [xAxisContrastLabels removeAllObjects];
    [xAxisDelayLabels removeAllObjects];
    for (index = 0; index < blockStatus.numStim; index++) {
        stimValue = blockStatus.stimValues[index];
        string = [NSString stringWithFormat:@"%.*f",
                  [LLTextUtil precisionForValue:stimValue significantDigits:2],  stimValue];
        [labelArray addObject:string];
        if ((blockStatus.numStim >= 6) && ((index % 2) == (blockStatus.numStim % 2))) {
            [xAxisContrastLabels addObject:@""];
        }
        else {
            [xAxisContrastLabels addObject:string];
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
    dispatch_async(dispatch_get_main_queue(), ^{
        long level, row, column;

        [self->reactPlot setFrameOrigin:NSMakePoint(kMarginPix, histRows * (kHistHeightPix + kMarginPix) + kMarginPix)];
        [self->perfPlot setFrameOrigin:NSMakePoint(kMarginPix + (kPlotWidthPix + kMarginPix),
                                             histRows * (kHistHeightPix + kMarginPix) + kMarginPix)];

    // Position and hide/show the individual histograms

        for (level = 0; level < kMaxStimuli; level++) {
            if (level < displayedHists) {
                [self->hist[level] hide:NO];
                row = level / kHistsPerRow;
                column = (level % kHistsPerRow);
                [self->hist[level] setFrameOrigin:NSMakePoint(kMarginPix + column * (kHistWidthPix + kMarginPix),
                        kMarginPix + (histRows - row - 1) * (kHistHeightPix + kMarginPix))];
                [self->hist[level] setTitle:[NSString stringWithFormat: @"Contrast %@%%", self->labelArray[level]]];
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
    });
}

- (void) windowDidLoad;
{
    long index, p, h;

    [super windowDidLoad];
    documentView = scrollView.documentView;
    labelArray = [[NSMutableArray alloc] init];
    timeLabelArray = [[NSMutableArray alloc] init];
    xAxisContrastLabels = [[NSMutableArray alloc] init];
    xAxisDelayLabels = [[NSMutableArray alloc] init];
    [self makeLabels];
    highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];

    // Initialize the reaction time plot

    reactTimes = [[NSMutableArray alloc] init];
    for (index = 0; index < kMaxStimuli; index++) {
        [reactTimes addObject:[[LLNormDist alloc] init]];
    }
    reactPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
    [reactPlot addPlot:reactTimes plotColor:nil];
    [reactPlot setXAxisLabel:@"Contrast (%)"];
    [reactPlot setXAxisTickLabels:xAxisContrastLabels];
    [reactPlot setHighlightXRangeColor:highlightColor];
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
    [perfPlot setXAxisLabel:@"Contrast (%)"];
    [perfPlot setXAxisTickLabels:xAxisContrastLabels];
    [perfPlot.scale setAutoAdjustYMax:NO];
    perfPlot.scale.height = 1;
    [perfPlot setHighlightXRangeColor:highlightColor];
    [documentView addSubview:perfPlot];

// Initialize the reaction time histogram views
    
    histScaling = [[LLViewScale alloc] init];
    for (h = 0; h < kMaxStimuli; h++) {
        hist[h] = [self initializeHistogram:histScaling data:rtDist[h]];
    }
    changeHighlightIndex = -1;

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
    changeHighlightIndex = trial.primaryStimIndex;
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
    levels = blockStatus.numStim;
    
// Process reaction time on correct trials only

    if ((eotCode == kEOTCorrect) & (reactTimeMS > 0)) {

        [reactTimes[trial.primaryStimIndex] addValue:reactTimeMS];
        if (reactTimeMS < kMaxRTMS) {
            rtDist[trial.primaryStimIndex][reactTimeMS]++;
            dispatch_async(dispatch_get_main_queue(), ^{
                [self->hist[self->trial.primaryStimIndex] setNeedsDisplay:YES];
            });
        }
        for (level = (levels > 1) ? 1 : 0, minN = LONG_MAX; level < levels; level++) {
            minN = MIN(minN, [reactTimes[level] n]);
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [self->reactPlot setTitle:[NSString stringWithFormat:@"Reaction Times (n >= %ld)", minN]];
            [self->reactPlot setNeedsDisplay:YES];
        });
    }
    
// For behavior as a function of change increment, we increment the counts of different eots in a customized way.  
// We want corrects and fails to add to 100%, because these are outcomes of completed trials.  Because they are
// perfectly complementary, we only display the corrects.  Ignores, breaks and wrongs (early) are
// computed to be percentages of all trials for change values (but not for times)
// because they occur before a change value is defined.   
    
    ignoredValue = wrongValue = brokeValue = 0;
    switch (eotCode) {
    case kEOTCorrect:
            [performance[kEOTCorrect][trial.primaryStimIndex] addValue:1];
        break;
    case kEOTFailed:
            [performance[kEOTCorrect][trial.primaryStimIndex] addValue:0];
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
