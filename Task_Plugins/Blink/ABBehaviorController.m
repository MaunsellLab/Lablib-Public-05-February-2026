//
// ABBehaviorController.m
// Blink
//
// Window with summary information about behavioral performance.
//
// Copyright 2006-2026 All rights reserved.
//

#define NoGlobals

#import "ABBehaviorController.h"
#import "ABUtilities.h"
#import <Lablib/LLBinomDist.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLPointDist.h>
#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotView.h>

#define kMarginPix          10
#define kMaxRT              1000
#define kPlotBinsDefault    10
#define kPlotHeightPix      250
#define kPlotWidthPix       250
#define kXTickSpacing       100
#define contentWidthPix     (2 * (kPlotWidthPix + kMarginPix) + kMarginPix)
#define contentHeightPix    (4 * (kPlotWidthPix + kMarginPix) + kMarginPix)

//typedef NS_ENUM (short, OutcomePlots) {kHitPlot, kCRFAPlot, kNumOutcomes};

@interface ABBehaviorController()
{
    NSMutableArray  *avgRTArrays[kNumTargets];              // arrays of LLNormDist for RTs at delays
    LLPlotView      *avgRTPlots[kNumTargets];
    NSMutableArray  *faCounts[kNumTargets];                 // arrays of LLBinomDist, H-M/CR-FA x delays
    LLPlotView      *faPlots[kNumTargets];
    NSMutableArray  *hitCounts[kNumTargets];                // arrays of LLBinomDist, H-M/CR-FA x delays
    LLPlotView      *hitPlots[kNumTargets];
    BlockStatus     lastBlockStatus;
    long            lastReactMS;
    long            numReact[kNumTargets];                  // number of RTs in count
    NSColor         *plotColors[kNumTargets];
    double          rtDist[kNumTargets][kMaxRT];            // data for rtHists
    LLHistView      *rtHistViews[kNumTargets];              // histograms eaction times
    char            targetChars[kNumTargets];
    TrialDesc       trial;
}

@end

@implementation ABBehaviorController

- (instancetype)init;
{
    if ((self = [super initWithWindowNibName:@"ABBehaviorController"]) != nil) {
    }
    return self;
}

- (void)RTDistTitle:(TargetType)targetType numRTs:(long)numRTs;
{
    NSString *targetStrings[kNumTargets] = {@"Right", @"Left"};
    NSString *numString = (numRTs > 0) ? [NSString stringWithFormat:@"(n >= %ld)", numRTs] : @"";
    rtHistViews[targetType].title = [NSString stringWithFormat:@"%@ Target (%c) RTs %@",
                                     targetStrings[targetType], targetChars[targetType], numString];
    rtHistViews[targetType].needsDisplay = YES;
}

- (LLHistView *)setupRTHistWithIndex:(TargetType)index;
{
    // Initialize a reaction time histogram
    LLHistView *hist = [[LLHistView alloc] initWithFrame:NSMakeRect(kMarginPix + (1 - index) *
                    (kPlotWidthPix + kMarginPix), kMarginPix , kPlotWidthPix, kPlotHeightPix) scaling:nil];
    [hist setData:rtDist[index] length:kMaxRT color:plotColors[index]];
    [hist setPlotBins:kPlotBinsDefault];
    [hist setAutoBinWidth:YES];
    [hist setSumWhenBinning:YES];
    hist.xAxisLabel = @"Time After Target Onset (ms)";
    [scrollView.documentView addSubview:hist];
    return hist;
}

- (void)windowDidLoad;
{
    [super windowDidLoad];
    lastBlockStatus.numDelays = -1;
    plotColors[kRightTarget] = [NSColor redColor];      // must initialize here, not in init method
    plotColors[kLeftTarget] = [NSColor blueColor];

    for (long t = kRightTarget; t < kNumTargets; t++) {
        // Initialize the reaction time histograms
        rtHistViews[t] = [self setupRTHistWithIndex:t];
        
        // Initialize the average RT by delay plots.
        avgRTPlots[t] = [[LLPlotView alloc] initWithFrame:
            NSMakeRect(kMarginPix + (1 - t) * (kMarginPix + kPlotHeightPix), 2 * kMarginPix + kPlotHeightPix,
                       kPlotWidthPix, kPlotHeightPix)];
        avgRTArrays[t] = [[NSMutableArray alloc] init];
        for (long d = 0; d < kMaxDelays; d++) {
            [avgRTArrays[t] addObject:[[LLNormDist alloc] init]];
        }
        [avgRTPlots[t] addPlot:avgRTArrays[t] plotColor:plotColors[t]];
        [avgRTPlots[t] setXAxisLabel:@"Delay (stim cycles)"];
        [avgRTPlots[t].scale setAutoAdjustYMax:YES];
        [scrollView.documentView addSubview:avgRTPlots[t]];
        
        // Initialize the performance-by-delay hit plot.
        hitPlots[t] = [[LLPlotView alloc] initWithFrame:NSMakeRect(kMarginPix + (1 - t) * (kMarginPix + kPlotHeightPix),
                        kMarginPix + 3 * (kMarginPix + kPlotHeightPix), kPlotWidthPix, kPlotHeightPix)];
        hitCounts[t] = [[NSMutableArray alloc] init];
        for (long index = 0; index < kMaxDelays; index++) {
            [hitCounts[t] addObject:[[LLBinomDist alloc] init]];
        }
        [hitPlots[t] addPlot:hitCounts[t] plotColor:plotColors[t]];
        [hitPlots[t] setXAxisLabel:@"Delay (stim cycles)"];
        [hitPlots[t].scale setAutoAdjustYMax:NO];
        hitPlots[t].scale.height = 1;
        [scrollView.documentView addSubview:hitPlots[t]];
        
        // Initialize the performance-by-delay FA plot.
        faPlots[t] = [[LLPlotView alloc] initWithFrame:NSMakeRect(kMarginPix + (1 - t) * (kMarginPix + kPlotHeightPix),
                        kMarginPix + 2 * (kMarginPix + kPlotHeightPix), kPlotWidthPix, kPlotHeightPix)];
        faCounts[t] = [[NSMutableArray alloc] init];
        for (long index = 0; index < kMaxDelays; index++) {
            [faCounts[t] addObject:[[LLBinomDist alloc] init]];
        }
        [faPlots[t] addPlot:faCounts[t] plotColor:plotColors[t]];
        [faPlots[t] setXAxisLabel:@"Delay (stim cycles)"];
        [faPlots[t].scale setAutoAdjustYMax:NO];
        faPlots[t].scale.height = 1;
        [scrollView.documentView addSubview:faPlots[t]];
    }

    [zoomButton.cell setBordered:NO];
    [zoomButton.cell setBezeled:YES];
    zoomButton.cell.font = [NSFont labelFontOfSize:10.0];

    scrollView.documentView.frame = NSMakeRect(0, 0, contentWidthPix, contentHeightPix);
    [super setBaseMaxContentSize:NSMakeSize(contentWidthPix, contentHeightPix)];
}

#pragma mark Data Events

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    BlockStatus blockStatus;

    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
    BOOL mustAdjust = 0;
    mustAdjust = (blockStatus.numDelays != lastBlockStatus.numDelays);
    for (long d = 0; d < blockStatus.numDelays; d++) {
        mustAdjust |= blockStatus.delayStim[d] != lastBlockStatus.delayStim[d];
    }
    if (mustAdjust) {
        NSMutableArray *array = [[NSMutableArray alloc] init];
        [array addObject:@"0"];
        for (long d = 1; d < blockStatus.numDelays; d++) {
            [array addObject:[NSString stringWithFormat:@"%ld", blockStatus.delayStim[d]]];
        }
        for (long t = kRightTarget; t < kNumTargets; t++) {
            [avgRTPlots[t] setXAxisTickLabels:array];
            [hitPlots[t] setXAxisTickLabels:array];
            [faPlots[t] setXAxisTickLabels:array];
            avgRTPlots[t].numPoints = hitPlots[t].numPoints = faPlots[t].numPoints = blockStatus.numDelays;
        }
        lastBlockStatus = blockStatus;
        [self reset:nil eventTime:nil];
    }
    for (long t = kRightTarget; t < kNumTargets; t++) {
        avgRTPlots[t].title = [NSString stringWithFormat:@"Average Reaction Times (%ld blocks)", blockStatus.blocksDone];
        hitPlots[t].title = [NSString stringWithFormat:@"Hits (%ld blocks)", blockStatus.blocksDone];
        faPlots[t].title = [NSString stringWithFormat:@"False Alarms (%ld blocks)", blockStatus.blocksDone];
        avgRTPlots[t].needsDisplay = hitPlots[t].needsDisplay = faPlots[t].needsDisplay = YES;
    }
}

- (void)leftReactMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long reactMS;

    [eventData getBytes:&reactMS length:sizeof(long)];
    if (reactMS > 0) {
        if (trial.type == kLeftDelayTrial) {
            [avgRTArrays[kLeftTarget][trial.delayIndex] addValue:reactMS];      // update RT by delay plot
            avgRTPlots[kLeftTarget].needsDisplay = YES;
        }
        else if (trial.type == kLeftTrial || trial.type == kRightDelayTrial) {
            [avgRTArrays[kLeftTarget][0] addValue:reactMS];                     // no right, no delay
            avgRTPlots[kLeftTarget].needsDisplay = YES;
        }
        // update the reaction time histogram
        if (reactMS < kMaxRT) {
            rtDist[kLeftTarget][reactMS]++;
            [self RTDistTitle:kLeftTarget numRTs:++numReact[kLeftTarget]];
        }
    }
}

- (void)leftRespEOT:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    MyEOTTypes eotCode;

    [hitPlots[kLeftTarget] setHighlightXRangeFrom:0.0 to:0.0];
    [faPlots[kLeftTarget] setHighlightXRangeFrom:0.0 to:0.0];
    [avgRTPlots[kLeftTarget] setHighlightXRangeFrom:0.0 to:0.0];
    [eventData getBytes:&eotCode length:sizeof(long)];
    if (eotCode >= kMyEOTHit && eotCode <= kMyEOTFalseAlarm) {
        long delayIndex = (trial.type == kLeftTrial || trial.type == kRightDelayTrial) ? 0 : trial.delayIndex;
        [faCounts[kLeftTarget][delayIndex] addValue:(eotCode == kMyEOTFalseAlarm) ? 1 : 0];
        if (eotCode == kMyEOTHit || eotCode == kMyEOTMiss) {
            [hitCounts[kLeftTarget][delayIndex] addValue:(eotCode == kMyEOTHit) ? 1 : 0];
        }
        hitPlots[kLeftTarget].needsDisplay = YES;
    }
}

- (void)leftTargetChar:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&targetChars[kLeftTarget] length:sizeof(char)];
}

- (void)rightReactMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long reactMS;

    [eventData getBytes:&reactMS length:sizeof(long)];
    if (reactMS > 0) {
        if (trial.type == kRightDelayTrial) {
            [avgRTArrays[kRightTarget][trial.delayIndex] addValue:reactMS];            // update RT by delay plot
            avgRTPlots[kRightTarget].needsDisplay = YES;
        }
        else if (trial.type == kRightTrial || trial.type == kLeftDelayTrial) {
            [avgRTArrays[kRightTarget][0] addValue:reactMS];             // no left, no delay
            avgRTPlots[kRightTarget].needsDisplay = YES;
        }
        
        // update the reaction time histogram
        if (reactMS < kMaxRT) {
            rtDist[kRightTarget][reactMS]++;
            [self RTDistTitle:kRightTarget numRTs:++numReact[kRightTarget]];
        }
    }
}

- (void)rightRespEOT:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    MyEOTTypes eotCode;

    [faPlots[kRightTarget] setHighlightXRangeFrom:0.0 to:0.0];
    [hitPlots[kRightTarget] setHighlightXRangeFrom:0.0 to:0.0];
    [avgRTPlots[kRightTarget] setHighlightXRangeFrom:0.0 to:0.0];
    [eventData getBytes:&eotCode length:sizeof(long)];
    if (eotCode >= kMyEOTHit && eotCode <= kMyEOTFalseAlarm) {
        long delayIndex = (trial.type == kRightTrial || trial.type == kLeftDelayTrial) ? 0 : trial.delayIndex;
        [faCounts[kRightTarget][delayIndex] addValue:(eotCode == kMyEOTFalseAlarm) ? 1 : 0];
        if (eotCode == kMyEOTHit || eotCode == kMyEOTMiss) {
            [hitCounts[kRightTarget][delayIndex] addValue:(eotCode == kMyEOTHit) ? 1 : 0];
        }
        hitPlots[kRightTarget].needsDisplay = YES;
    }
}

- (void)rightTargetChar:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&targetChars[kRightTarget] length:sizeof(char)];
}

- (void)reactMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long reactMS;

    [eventData getBytes:&reactMS length:sizeof(long)];
    if (reactMS == lastReactMS) {
        return;
    }
    // Find the appropriate spacing for x axis labels
    long factors[] = {1, 2, 5};
    long index = 0;
    long base = 1;
    while ((reactMS / kXTickSpacing) / (base * factors[index]) > 2) {
        index = (index + 1) % (sizeof(factors) / sizeof(long));
        if (index == 0) {
            base *= 10;
        }
    }
    // Change the ticks and tick label spacing for each histogram
    for (long h = kRightTarget; h < kNumTargets; h++) {
        [rtHistViews[h] setDataLength:MIN(reactMS, kMaxRT)];
        [rtHistViews[h] setDisplayXMin:0 xMax:MIN(reactMS, kMaxRT)];
        rtHistViews[h].xTickSpacing = kXTickSpacing;
        rtHistViews[h].xTickLabelSpacing = base * factors[index];
        rtHistViews[h].needsDisplay = YES;
    }
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    for (long t = kRightTarget; t < kNumTargets; t++) {
        numReact[t] = 0;
        [hitCounts[t] makeObjectsPerformSelector:@selector(clear)];
        [faCounts[t] makeObjectsPerformSelector:@selector(clear)];
        [avgRTArrays[t] makeObjectsPerformSelector:@selector(clear)];
        avgRTPlots[t].needsDisplay = YES;
        [self RTDistTitle:t numRTs:0];
        for (long bin = 0; bin < kMaxRT; bin++) {
            rtDist[t][bin] = 0;
        }
    }
    hitPlots[kRightTarget].needsDisplay = hitPlots[kLeftTarget].needsDisplay = YES;
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long taskMode;
    
    [eventData getBytes:&taskMode length:sizeof(long)];
    if (taskMode == kTaskIdle) {
        for (long t = kRightTarget; t < kNumTargets; t++) {
            [faPlots[t] setHighlightXRangeFrom:0 to:0];
            [hitPlots[t] setHighlightXRangeFrom:0 to:0];
            [avgRTPlots[t] setHighlightXRangeFrom:0 to:0];
        }
    }
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&trial length:sizeof(TrialDesc)];
    switch (trial.type) {
        case kRightTrial:
            [faPlots[kRightTarget] setHighlightXRangeFrom:-0.125 to:0.125];
            [hitPlots[kRightTarget] setHighlightXRangeFrom:-0.125 to:0.125];
            [avgRTPlots[kRightTarget] setHighlightXRangeFrom:-0.125 to:0.125];
            break;
        case kLeftTrial:
            [faPlots[kLeftTarget] setHighlightXRangeFrom:-0.125 to:0.125];
            [hitPlots[kLeftTarget] setHighlightXRangeFrom:-0.125 to:0.125];
            [avgRTPlots[kLeftTarget] setHighlightXRangeFrom:-0.125 to:0.125];
            break;
        case kRightDelayTrial:
            [faPlots[kLeftTarget] setHighlightXRangeFrom:-0.125 to:0.125];
            [hitPlots[kLeftTarget] setHighlightXRangeFrom:-0.125 to:0.125];
            [avgRTPlots[kLeftTarget] setHighlightXRangeFrom:-0.125 to:0.125];
            [faPlots[kRightTarget] setHighlightXRangeFrom:trial.delayIndex - 0.125 to:trial.delayIndex + 0.125];
            [hitPlots[kRightTarget] setHighlightXRangeFrom:trial.delayIndex - 0.125 to:trial.delayIndex + 0.125];
            [avgRTPlots[kRightTarget] setHighlightXRangeFrom:trial.delayIndex - 0.125 to:trial.delayIndex + 0.125];
            break;
        case kLeftDelayTrial:
            [faPlots[kRightTarget] setHighlightXRangeFrom:-0.125 to:0.125];
            [hitPlots[kRightTarget] setHighlightXRangeFrom:-0.125 to:0.125];
            [avgRTPlots[kRightTarget] setHighlightXRangeFrom:-0.125 to:0.125];
            [faPlots[kLeftTarget] setHighlightXRangeFrom:trial.delayIndex - 0.125 to:trial.delayIndex + 0.125];
            [hitPlots[kLeftTarget] setHighlightXRangeFrom:trial.delayIndex - 0.125 to:trial.delayIndex + 0.125];
            [avgRTPlots[kLeftTrial] setHighlightXRangeFrom:trial.delayIndex - 0.125 to:trial.delayIndex + 0.125];
            break;
        case kNumTrialTypes:
        default:
            break;
    }
}

@end
