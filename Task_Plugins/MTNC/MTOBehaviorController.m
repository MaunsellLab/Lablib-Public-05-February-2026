//
// MTOBehaviorController.m
// MTNC
//
// Window with summary information about behavioral performance.
//
// Copyright 2006-2026 All rights reserved.
//

#define NoGlobals

#import "MTOBehaviorController.h"
#import "MTOUtilities.h"
#import <Lablib/LLBinomDist.h>
#import <Lablib/LLPointDist.h>

#define  A1  (-3.969683028665376e+01)
#define  A2   2.209460984245205e+02
#define  A3  (-2.759285104469687e+02)
#define  A4   1.383577518672690e+02
#define  A5  (-3.066479806614716e+01)
#define  A6   2.506628277459239e+00

#define  B1  (-5.447609879822406e+01)
#define  B2   1.615858368580409e+02
#define  B3  (-1.556989798598866e+02)
#define  B4   6.680131188771972e+01
#define  B5  (-1.328068155288572e+01)

#define  C1  (-7.784894002430293e-03)
#define  C2  (-3.223964580411365e-01)
#define  C3  (-2.400758277161838e+00)
#define  C4  (-2.549732539343734e+00)
#define  C5   4.374664141464968e+00
#define  C6   2.938163982698783e+00

#define  D1   7.784695709041462e-03
#define  D2   3.224671290700398e-01
#define  D3   2.445134137142996e+00
#define  D4   3.754408661907416e+00

#define P_LOW   0.02425
#define P_HIGH  0.97575         // P_high = 1 - p_low
#define kMarginPix          10
#define kMaxTimes           7
#define kPlotBinsDefault    10
#define kPlotHeightPix      250
#define kNumPlots           4
#define kPlotWidthPix       250
#define kViewWidthPix       (kNumPlots * (kPlotWidthPix) + (kNumPlots + 1) * kMarginPix)
#define kXTickSpacing       100

#define contentWidthPix     (kNumPlots * kPlotWidthPix +  (kNumPlots + 1) * kMarginPix)
#define contentHeightPix    (kPlotHeightPix + 2 * kMarginPix)

@interface MTOBehaviorController()

@property BlockStatus   blockStatus;
@property long          timeIndex;
@property TrialDesc     trial;

@end

@implementation MTOBehaviorController {
    NSMutableArray  *c;                                     // an array of LLPointDist
    long            crCount;                                // count of correct rejections
    NSView            *documentView;
    LLPlotView      *dPrimePlot;
    NSMutableArray  *dPrimes;                               // an array of LLPointDist
    NSMutableArray  *faByLoc;                               // an array of LLBinomDist
    long            faCount;                                // count of false alarms
    long            hitCount;                               // count of hits
    long            histHighlightIndex;
    NSMutableArray    *labelArray;
    long            lastMaxTargetTimeMS;
    long            lastMinTargetTimeMS;
    long            maxTargetTimeMS;
    long            minTargetTimeMS;
    long            missCount;                              // count of misses
    long            numReact;
    NSMutableArray  *perfByLoc;                             // an array of LLBinomDist
    NSMutableArray    *performanceByTime[kMaxNumEOTDisplayed];   // an array of LLBinomDist
    LLPlotView      *perfPlot;
    LLPlotView      *perfTimePlot;
    LLPlotView        *reactPlot;
    NSMutableArray    *reactTimes;                            // an array of LLNormDist
    long            reactTimeMS;
    long            responseTimeMS;
    double            rtDist[kMaxRT];
    LLHistView      *rtHist;
    StimDesc        stimDesc;
    long            stimStartTimeMS;
    long            targetOnTimeMS;
    NSMutableArray    *timeLabelArray;
    NSMutableArray    *xAxisLabelArray;
}

- (void)changeResponseTimeMS;
{
    long factors[] = {1, 2, 5};
 
// Find the appropriate spacing for x axis labels
    long index = 0;
    long base = 1;
    while ((responseTimeMS / kXTickSpacing) / (base * factors[index]) > 2) {
        index = (index + 1) % (sizeof(factors) / sizeof(long));
        if (index == 0) {
            base *= 10;
        }
    }
    // Change the ticks and tick label spacing for each histogram
    [rtHist setDataLength:MIN(responseTimeMS, kMaxRT)];
    [rtHist setDisplayXMin:0 xMax:MIN(responseTimeMS, kMaxRT)];
    rtHist.xTickSpacing = kXTickSpacing;
    rtHist.xTickLabelSpacing = base * factors[index];
    [rtHist setNeedsDisplay:YES];
}

- (void)checkTimeParams;
{
    if (maxTargetTimeMS != lastMaxTargetTimeMS || minTargetTimeMS != lastMinTargetTimeMS) {
        [self makeTimeLabels];
        lastMaxTargetTimeMS = maxTargetTimeMS;
        lastMinTargetTimeMS = minTargetTimeMS;
        [self reset:[NSData data] eventTime:@0L];   // reset and redraw
    }
}

- (instancetype) init {

    if ((self = [super initWithWindowNibName:@"MTOBehaviorController"]) != nil) {
    }
    return self;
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

- (long double)normsinv:(long double)p;
{
    long double x, q, r, u, e;
    
    x = 0.0;
    if ((0 < p) && (p < P_LOW)) {
        q = sqrt(-2.0 * log(p));
        x = (((((C1 * q + C2) * q + C3) * q + C4) * q + C5) * q + C6) / ((((D1 * q + D2) * q + D3) * q + D4) * q + 1);
    }
    else {
        if ((P_LOW <= p) && (p <= P_HIGH)) {
            q = p - 0.5;
            r = q * q;
            x = (((((A1 * r + A2) * r + A3) * r + A4) * r + A5) * r + A6) * q /
                                (((((B1 * r + B2) * r + B3) * r + B4) * r + B5) * r + 1);
        }
        else {
            if ((P_HIGH < p) && (p < 1)) {
                q = sqrt(-2.0 * log(1.0 - p));
                x = -(((((C1 * q + C2) * q + C3) * q + C4) * q + C5) * q + C6) /
                                ((((D1 * q + D2) * q + D3) * q + D4) * q + 1);
            }
        }
    }
    // If you are compiling this under UNIX OR LINUX, you may uncomment this block for better accuracy.
    if ((0 < p) && (p < 1)) {
        e = 0.5 * erfc(-x / sqrt(2.0)) - p;
        u = e * sqrt(2.0 * M_PI) * exp(x * x / 2.0);
        x = x - u / (1.0 + x * u / 2.0);
    }
    return x;
}

- (void) windowDidLoad;
{
    [super windowDidLoad];
    documentView = scrollView.documentView;
    labelArray = [[NSMutableArray alloc] init];
    timeLabelArray = [[NSMutableArray alloc] init];
    xAxisLabelArray = [[NSMutableArray alloc] init];

    // Initialize the reaction time histogram
    rtHist = [[LLHistView alloc] initWithFrame:NSMakeRect(kMarginPix, kMarginPix, kPlotWidthPix, kPlotHeightPix) scaling:nil];
    [rtHist setData:rtDist length:kMaxRT color:[NSColor colorWithDeviceRed:0.0 green:0.0 blue:1.0 alpha:0.6]];
    [rtHist setPlotBins:kPlotBinsDefault];
    [rtHist setAutoBinWidth:YES];
    [rtHist setSumWhenBinning:YES];
    [rtHist setTitle:@"Reaction Time Distribution"];
    [documentView addSubview:rtHist];
 
    // Initialize the performance-by-time plot.  We set the color for kEOTWrong to clear, because we don't
    // want to see those values.  They are mirror image to the correct data
    perfTimePlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(kMarginPix + (kPlotWidthPix + kMarginPix),
                        kMarginPix, kPlotWidthPix, kPlotHeightPix)];
    for (long p = 0; p < kMaxNumEOTDisplayed; p++) {
        performanceByTime[p] = [[NSMutableArray alloc] init];
        for (long index = 0; index < kMaxTimes; index++) {
            [performanceByTime[p] addObject:[[LLBinomDist alloc] init]];
        }
        [perfTimePlot addPlot:performanceByTime[p] plotColor:[LLStandardDataEvents eotColor:p]];
    }
    [perfTimePlot setXAxisLabel:@"Time (ms)"];
    [perfTimePlot.scale setAutoAdjustYMax:NO];
    perfTimePlot.scale.height = 1;
    [documentView addSubview:perfTimePlot];
    [perfTimePlot setXAxisTickLabels:timeLabelArray];

    // Initialize the performance (by change value) plot.
    NSArray *xLabelArray = [NSArray arrayWithObjects:@"Task Gabor", nil];
    perfPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(kMarginPix + 2 * (kPlotWidthPix + kMarginPix),
            kMarginPix, kPlotWidthPix, kPlotHeightPix)];
    perfByLoc = [[NSMutableArray alloc] initWithObjects:[[LLBinomDist alloc] init], nil];
    faByLoc = [[NSMutableArray alloc] initWithObjects:[[LLBinomDist alloc] init], nil];
    [perfPlot addPlot:perfByLoc plotColor:[[LLStandardDataEvents eotColor:kEOTCorrect] colorWithAlphaComponent:1.0]];
    [perfPlot addPlot:faByLoc plotColor:[[LLStandardDataEvents eotColor:kEOTQuit] colorWithAlphaComponent:1.0]];
    [perfPlot setXAxisTickLabels:xLabelArray];
    [perfPlot.scale setAutoAdjustYMax:NO];
    perfPlot.scale.height = 1;
    [perfPlot setYMin:0.0 yMax:1.0];
    [documentView addSubview:perfPlot];

    // Initialize the performance d-prime plot.  We set the color for kEOTFail to clear, because we don't
    // want to see those values.  They are mirror image to the correct data
    dPrimePlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(kMarginPix + 3 * (kPlotWidthPix + kMarginPix),
            kMarginPix, kPlotWidthPix, kPlotHeightPix)];
    dPrimes = [[NSMutableArray alloc] initWithObjects:[[LLPointDist alloc] init], nil];
    c = [[NSMutableArray alloc] initWithObjects:[[LLPointDist alloc] init], nil];
    [dPrimePlot addPlot:dPrimes plotColor:[[LLStandardDataEvents eotColor:kEOTBroke] colorWithAlphaComponent:1.0]];
    [dPrimePlot addPlot:c plotColor:[[LLStandardDataEvents eotColor:kEOTWrong] colorWithAlphaComponent:1.0]];
    [dPrimePlot setXAxisTickLabels:xLabelArray];
    [dPrimePlot.scale setAutoAdjustYMax:YES];
    [dPrimePlot.scale setAutoAdjustYMin:YES];
    [dPrimePlot setHighlightYRangeFrom:-0.025 to:0.025];
    [documentView addSubview:dPrimePlot];
    
    [zoomButton.cell setBordered:NO];
    [zoomButton.cell setBezeled:YES];
    zoomButton.cell.font = [NSFont labelFontOfSize:10.0];

    self->documentView.frame = NSMakeRect(0, 0, contentWidthPix, contentHeightPix);
    [super setBaseMaxContentSize:NSMakeSize(contentWidthPix, contentHeightPix)];

// Work down from the default window max size to a default content max size, which 
// we will use as a reference for setting window max size when the view scaling is changed.

    [self checkTimeParams];
    [self changeResponseTimeMS];
}

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_blockStatus length:sizeof(BlockStatus)];
}

- (void)extendedEOT:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    if (self.trial.catchTrial || self.trial.instructTrial) {                // No update on catch trials
        return;
    }
    ExtendedEOTType extEotCode;
    [eventData getBytes:&extEotCode length:sizeof(long)];
    long mapToDisplayedEOT[kExtendedEOTTypes] = {0, 1, 2, 3, 4, -1, 5};
    long mappedCode = mapToDisplayedEOT[extEotCode];
    
    // Process reaction time on correct trials only
    if (targetOnTimeMS == 0) {
        targetOnTimeMS = self.trial.targetOnTimeMS;                         // self.trial.targetOnTimeMS is trial time
    }
    if (((EOTType)extEotCode == kEOTCorrect) & (reactTimeMS > 0)) {
        if (reactTimeMS < kMaxRT) {
            rtDist[reactTimeMS]++;
            [rtHist setNeedsDisplay:YES];
        }
        [reactPlot setTitle:[NSString stringWithFormat:@"Reaction Times (n >= %ld)", ++numReact]];
        [reactPlot setNeedsDisplay:YES];
    }
    long ignoredValue = 0;
    switch ((EOTType)extEotCode) {
    case kEOTCorrect:
        hitCount++;
        [((LLBinomDist *)perfByLoc[0]) addValue:1.0];
        [((LLBinomDist *)faByLoc[0]) addValue:0.0];
        break;
    case kEOTFailed:
        missCount++;
        [((LLBinomDist *)perfByLoc[0]) addValue:0.0];
        [((LLBinomDist *)faByLoc[0]) addValue:0.0];
        break;
    case kEOTEarly:
        crCount--;
        // fall through
    case kEOTWrong:                                 // responding to a distractor counts as a false alarm
        faCount++;
        [((LLBinomDist *)perfByLoc[0]) addValue:0.0];
        [((LLBinomDist *)faByLoc[0]) addValue:1.0];
        break;
    case kEOTIgnored:
        ignoredValue = 1;
        break;
    case kEOTBroke:
    default:
        break;
    }
    if (hitCount >= 3 && faCount >= 3) {
        float hitRate = (float)hitCount / (hitCount + missCount);
        float faRate = (float)faCount / (crCount + faCount);
        if (hitRate > 0.00 && hitRate < 1.00 && faRate > 0.00 && faRate < 1.00) {
            float hitZ = -[self normsinv:(1.0 - hitRate)];
            float faZ = [self normsinv:(1.0 - faRate)];
            [((LLPointDist *)dPrimes[0]) addValue:hitZ + faZ];
            [((LLPointDist *)c[0]) addValue:0.5 * (-hitZ + faZ)];
        }
        else {
            [((LLPointDist *)dPrimes[0]) addValue:0];
            [((LLPointDist *)c[0]) addValue:0];
        }
    }
    [dPrimePlot setTitle:[NSString stringWithFormat:@"d-Prime, Criterion (n <= %ld)",
                          hitCount + faCount]];
    [dPrimePlot setNeedsDisplay:YES];
    [perfPlot setTitle:[NSString stringWithFormat:@"Performance (n <= %ld)",
                        hitCount + faCount]];
    [perfPlot setNeedsDisplay:YES];
    if (stimStartTimeMS > 0) {
        for (long eot = 0; eot < kMaxNumEOTDisplayed; eot++) {
            [performanceByTime[eot][self.timeIndex] addValue:((eot == mappedCode) ? 1 : 0)];
        }
    }
    if (extEotCode < kMaxNumEOTDisplayed) {
        for (long level = 0; level < kMaxTimes; level++) {
            [performanceByTime[kEOTIgnored][level] addValue:ignoredValue];
        }
    }
    long maxN = 0;
    for (long level = 0; level < kMaxTimes; level++) {
        for (long eot = 0; eot < kMaxNumEOTDisplayed; eot++) {
            if (eot != kEOTBroke && eot != kEOTIgnored) {
                maxN = MAX(maxN, [performanceByTime[eot][level] n]);
            }
        }
    }
    [self->perfTimePlot setTitle:[NSString stringWithFormat:@"Trial Outcomes (n <= %ld)", maxN]];
    [self->perfTimePlot setNeedsDisplay:YES];
}

- (void)maxTargetTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&maxTargetTimeMS length:sizeof(long)];
    [self checkTimeParams];
}

- (void)minTargetTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&minTargetTimeMS length:sizeof(long)];
    [self checkTimeParams];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [reactTimes makeObjectsPerformSelector:@selector(clear)];
    numReact = 0;
    for (long p = 0; p < kMaxNumEOTDisplayed; p++) {
        [performanceByTime[p] makeObjectsPerformSelector:@selector(clear)];
    }
    crCount = faCount = hitCount = missCount = 0;
    [dPrimes makeObjectsPerformSelector:@selector(clear)];
    [c makeObjectsPerformSelector:@selector(clear)];
    [perfByLoc makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
    [faByLoc makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
    [self.window.contentView setNeedsDisplay:YES];
}

- (void)reactMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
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

- (void)stimDesc:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&stimDesc length:sizeof(StimDesc)];
}

- (void)stimulusOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    crCount++;                  // overall count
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
        histHighlightIndex = -1;
        [reactPlot setHighlightXRangeFrom:0 to:0];
        [perfTimePlot setHighlightXRangeFrom:0 to:0];
        [perfPlot setHighlightXRangeFrom:0 to:0];
        [dPrimePlot setHighlightXRangeFrom:0 to:0];
    }
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_trial length:sizeof(TrialDesc)];
    reactTimeMS = stimStartTimeMS = targetOnTimeMS = 0;
    self.timeIndex = (self.trial.targetOnTimeMS == 0) ? kMaxTimes - 1 :
        ((float)self.trial.targetOnTimeMS - minTargetTimeMS) / (maxTargetTimeMS - minTargetTimeMS) * kMaxTimes;
    self.timeIndex = MAX(0, MIN(self.timeIndex, kMaxTimes - 1));
    [perfTimePlot setHighlightXRangeFrom:self.timeIndex - 0.25 to:self.timeIndex + 0.25];
    [perfPlot setHighlightXRangeFrom:self.trial.targetLoc - 0.25 to:self.trial.targetLoc + 0.25];
    [dPrimePlot setHighlightXRangeFrom:self.trial.targetLoc - 0.25 to:self.trial.targetLoc + 0.25];
}

@end
