//
// IDRSpikeController.m
// IDReadout
//
// Window with summary information about spike responses.
//
// Copyright 2025-2026 All rights reserved.
//

#define NoGlobals

#import "IDRSpikeController.h"
#import "IDR.h"
#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLRDK.h>

//typedef NS_ENUM(unsigned int, ColType) {k0Col, k1Col, kTotalCol, kNumCols};
//typedef NS_ENUM(unsigned int, RowType) {kIncRow, kNullRow, kDecRow, kNumRows};

#define kContentHeightPix   ((kHistHeightPix + kMarginPix) * kNumHistRows + kPlotHeightPix + 2 * kMarginPix)
#define kContentWidthPix    (MAX(kPlotWidthPix, ((kHistWidthPix + kMarginPix) * kHistsPerRow + kMarginPix)))
#define kHistDurMS          (MIN(kMaxHistDurMS, kHistPorchMS + _trial.preStepMS + _trial.stepMS + kHistPorchMS))
#define kHistHeightPix      150
#define kHistPorchMS        250
#define kHistWidthPix       200
#define kHistsPerRow        (MIN(kNumHists, kMaxHistsPerRow))
#define kLabelHeightPix     16
#define kMarginPix          10
#define kMaxHistDurMS       2000
#define kMaxHistsPerRow     kMaxCohStep
#define kMaxTrialDurMS      30000
#define kNumCohData         (100 / kPlotStepCohPC)
#define kNumHists           (_blockStatus.numSteps[kDecChange] + _blockStatus.numSteps[kIncChange])
#define kNumHistRows        (kNumHists / (kMaxHistsPerRow + 1) + 1)
#define kPlotBinsDefault    10
#define kPlotHeightPix      (2 * kHistHeightPix + kMarginPix)
#define kPlotStepCohPC      2
#define kPlotWidthHistCols  3
#define kPlotWidthPix       (kPlotWidthHistCols * (kHistWidthPix + kMarginPix))
#define kSpikeWindowMS      _trial.stepMS
#define kTickSpacingCohPC   10

@interface IDRSpikeController()

@property BlockStatus   blockStatus;
@property long          dotsOnMS;
@property LLHistView    *highlightHist;
@property (nonatomic, assign) long lastPreStepMS;
@property (nonatomic, assign) long lastStepMS;
@property long          reactTimeMS;
@property TrialDesc     trial;
@property long          trialCertify;
@property unsigned long trialStartTimeAbs;

@end

@implementation IDRSpikeController
{
    BlockStatus lastStatus;
    LLPlotView *respCohPlot;
    IBOutlet NSScrollView *scrollView;
    LLHistView *hists[kNumChangeTypes][kMaxCohStep];
    double histData[kNumChangeTypes][kMaxCohStep][kMaxHistDurMS];
    long histN[kNumChangeTypes][kMaxCohStep];
    LLHistView *noStepHists[kNumChangeTypes][kNumCohNoiseTypes];
    double noStepHistData[kNumChangeTypes][kNumCohNoiseTypes][kMaxHistDurMS];
    long noStepHistN[kNumChangeTypes][kNumCohNoiseTypes];
    double trialHist[kMaxTrialDurMS];
    NSMutableArray *respByCoh[kNumChangeTypes][kNumCohNoiseTypes];
}

- (void)checkHistTimes;
{
    if (_trial.preStepMS != self.lastPreStepMS || _trial.stepMS != self.lastStepMS) {
        NSMutableArray *xHistLabels = [[NSMutableArray alloc] init];
        for (long tick = -1; tick * kHistPorchMS <= kHistDurMS; tick++) {
            if (!(tick % 2)) {
                [xHistLabels addObject:[NSString stringWithFormat:@"%ld", tick * kHistPorchMS]];
            }
            else {
                [xHistLabels addObject:@""];
            }
        }
        for (long c = 0; c < kNumChangeTypes; c++) {
            for (long n = 0; n < kNumCohNoiseTypes; n++) {
                [self changeHistTiming:noStepHists[c][n] hidden:NO labels:xHistLabels];
            }
            for (long s = 0; s < kMaxCohStep; s++) {
                LLHistView *theHist = hists[c][s];
                [self changeHistTiming:theHist hidden:s >= _blockStatus.numSteps[c] labels:xHistLabels];
            }
        }
        self.lastPreStepMS = _trial.preStepMS;
        self.lastStepMS = _trial.stepMS;
    }
}

- (void)changeHistTiming:(LLHistView *)theHist hidden:(BOOL)hidden labels:(NSMutableArray *)xHistLabels;
{
    [theHist setDisplayXMin:0 xMax:kHistDurMS];
    theHist.dataLength = kHistDurMS;
    theHist.xTickSpacing = kHistPorchMS;
    theHist.xTickLabels = xHistLabels;
    [theHist clearAllFills];
    [theHist fillXFrom:kHistPorchMS + _trial.preStepMS to:kHistPorchMS + _trial.preStepMS + kSpikeWindowMS
                color:[NSColor colorWithCalibratedRed:0.85 green:0.85 blue:0.85 alpha:1.0]];
    theHist.hidden = hidden;
    theHist.needsDisplay = YES;
}

- (instancetype)init;
{
    if ((self = [super initWithWindowNibName:@"IDRSpikeController"]) != nil) {
        // Most initialization occurs in windowDidLoad
        _lastPreStepMS = -1;
        _lastStepMS = -1;
    }
    return self;
}

// Offset in change/step array for a histogram. Return an offset that puts decrements first in descending order,
// followed by increments in ascending order.
- (long)offsetForChangeIndex:(long)cIndex stepIndex:(long)sIndex;
{
    return _blockStatus.numSteps[kDecChange] + ((cIndex == kDecChange) ? -(1 + sIndex) : sIndex);
}

- (void)setUpHistogram:(LLViewScale *)scale changeIndex:(long)cIndex stepIndex:(long)sIndex noiseIndex:(long)nIndex;
{
    LLHistView *theHist;
    double *theData;

    // Actual frames are set up in reset:, after all parameters have been set
    NSRect histFrame = NSMakeRect(kMarginPix, kMarginPix, kHistWidthPix, kHistHeightPix);
    // The histograms for no coherence step are flagged with a negative sIndex
    if (sIndex < 0) {
        theHist = noStepHists[cIndex][nIndex] = [[LLHistView alloc] initWithFrame:histFrame scaling:scale];
        theData = noStepHistData[cIndex][nIndex];
    }
    else {
        theHist = hists[cIndex][sIndex] = [[LLHistView alloc] initWithFrame:histFrame scaling:scale];
        theData = histData[cIndex][sIndex];
    }
    for (long bin = 0; bin < kMaxHistDurMS; bin++) {
        theData[bin] = 0;
    }
    theHist.hidden = YES;
    [theHist setData:theData length:kMaxHistDurMS color:[NSColor colorWithDeviceRed:0.3 green:0.3 blue:0.7 alpha:1.0]];
    [theHist setScale:scale];
    [theHist setPlotBins:kPlotBinsDefault];
    [theHist setAutoBinWidth:YES];
    [theHist setSumWhenBinning:NO];
    [theHist setXTickLabelSpacing:1];
    [scrollView.documentView addSubview:theHist];
}

// Set the title for one of the histograms
- (NSString *)titleForChange:(long)c step:(long)s nIndex:(long)nIndex;
{
    NSString *title;
    NSString *arrowChangeString[] = {@"\u279a", @"\u2798", @"\u2799"};                  // NE, SE, E
    
    if (s < 0) {        // no-change histograms
        title = [NSString stringWithFormat:@"%@ 0%% (%ld%%%@%ld%%)", nIndex ? @"Noise" : @"",
                 _blockStatus.baseCohs[c], arrowChangeString[2], _blockStatus.baseCohs[c]];
    }
    else {              // increment or decrement histograms
        long arrowIndex = (_blockStatus.stepCohPC[c][s] == _blockStatus.baseCohPC) ? 2 : 1 - c;
        title = [NSString stringWithFormat:@"%@ %+ld%% (%ld%%%@%ld%%)",
                 _blockStatus.cohNoise[c][s] ? @"Noise" : @"",
                 _blockStatus.stepCohPC[c][s] - _blockStatus.baseCohs[c], _blockStatus.baseCohs[c],
                 arrowChangeString[arrowIndex], _blockStatus.stepCohPC[c][s]];
    }
    return title;
}

- (void) windowDidLoad;
{
    [super windowDidLoad];
        
    // Initialize the histogram views. Histograms are a 2D array by change and step
    LLViewScale *histScaling = [[LLViewScale alloc] init];
    for (long c = 0; c < kNumChangeTypes; c++) {        // increment and decrements
        for (long n = 0; n < kNumCohNoiseTypes; n++) {
            [self setUpHistogram:histScaling changeIndex:c stepIndex:-1 noiseIndex:n];
        }
        for (long s = 0; s < kMaxCohStep; s++) {
            [self setUpHistogram:histScaling changeIndex:c stepIndex:s noiseIndex:0];
        }
    }
    [self checkHistTimes];
    
    NSColor *baseColors[kNumChangeTypes][kNumCohNoiseTypes] = {
        {[NSColor colorWithCalibratedRed:0.25 green:0.0 blue:0.25 alpha:1.0],
            [NSColor colorWithCalibratedRed:0.75 green:0.0 blue:0.75 alpha:1.0]},
        {[NSColor colorWithCalibratedRed:0.15 green:0.10 blue:0.05 alpha:1.0],
            [NSColor colorWithCalibratedRed:0.60 green:0.40 blue:0.20 alpha:1.0]},
    };
    respCohPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(kMarginPix,
                    kMarginPix + (kHistHeightPix + kMarginPix) * kNumHistRows, kPlotWidthPix, kPlotHeightPix)];
    for (long cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {
        for (NoiseType nIndex = kNoCohNoise; nIndex < kNumCohNoiseTypes; nIndex++) {
            respByCoh[cIndex][nIndex] = [[NSMutableArray alloc] init];
            for (long coh = 0; coh < kNumCohData + 1; coh++) {
                [respByCoh[cIndex][nIndex] addObject:[[LLNormDist alloc] init]];
            }
            [respCohPlot addPlot:respByCoh[cIndex][nIndex] plotColor:baseColors[cIndex][nIndex]];
        }
    }
    NSMutableArray *labelArray = [[NSMutableArray alloc] init];
    long tickLimit = 100;
    respCohPlot.xAxisTickSpacing = kTickSpacingCohPC;
    for (long tickValue = 0; tickValue <= tickLimit; tickValue += respCohPlot.xAxisTickSpacing) {
        if ((tickValue % (2 * (long)respCohPlot.xAxisTickSpacing) == 0)) {
            [labelArray addObject:[NSString stringWithFormat:@"%ld%%", tickValue]];
        }
        else {
            [labelArray addObject:@""];
        }
    }
    [respCohPlot setXAxisTickLabels:labelArray];
    [respCohPlot setXAxisLabel:@"Coherence Endpoint"];
    [respCohPlot.scale setAutoAdjustYMax:YES];
    [respCohPlot setXMin:0.0 xMax:100];
    [scrollView.documentView addSubview:respCohPlot];
    scrollView.documentView.frame = NSMakeRect(0, 0, kContentWidthPix, kContentHeightPix);
    [super setBaseMaxContentSize:NSMakeSize(kContentWidthPix, kContentHeightPix)];
}

//============================================================================================
// Posted events
//============================================================================================

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_blockStatus length:sizeof(BlockStatus)];
    // If the number of step coherences has changed, we have to reset to reposition the histograms
    BOOL needsReset = NO;
    for (long cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {
        needsReset |= _blockStatus.numSteps[cIndex] != lastStatus.numSteps[cIndex];
        for (long s = 0; s < _blockStatus.numSteps[cIndex]; s++) {
            needsReset |= _blockStatus.stepCohPC[cIndex][s] != lastStatus.stepCohPC[cIndex][s];
        }
    }
    if (needsReset || _blockStatus.baseCohs[kDecChange] != lastStatus.baseCohs[kDecChange] ||
                                _blockStatus.baseCohs[kIncChange] != lastStatus.baseCohs[kIncChange]) {
        [self reset:nil eventTime:nil];
    }
    lastStatus = _blockStatus;
}

- (void)dotsOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    _dotsOnMS = [eventTime unsignedLongValue] - _trialStartTimeAbs;
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    // update the x-axis highlighting on the response plot
    [respCohPlot.xHighlights removeAllObjects];
    long step = kPlotStepCohPC;
    for (long c = kDecChange; c < kNumChangeTypes; c++) {
        long baseStep = _blockStatus.baseCohs[c] / step;
        [respCohPlot addXHighlightXMin:baseStep - 1 xMax:baseStep + 1];
    }
    // clear all the data
    for (long c = 0; c < kNumChangeTypes; c++) {
        for (NoiseType n = kNoCohNoise; n < kNumCohNoiseTypes; n++) {
            [respByCoh[c][n] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
        }
    }
    // position and display the plot
    respCohPlot.frame = NSMakeRect(kMarginPix, kMarginPix + (kHistHeightPix + kMarginPix) * kNumHistRows,
                                     kPlotWidthPix, kPlotHeightPix);
    respCohPlot.needsDisplay = YES;
    
    // clear and reposition the histograms
    for (long c = 0; c < kNumChangeTypes; c++) {
        for (long n = 0; n < kNumCohNoiseTypes; n++) {
            // set up the no-step histograms
            noStepHistN[c][n] = 0;
            for (long bin = 0; bin < kMaxHistDurMS; bin++) {
                noStepHistData[c][n][bin] = 0;
            }
            noStepHists[c][n].plotBins = kPlotBinsDefault;
            noStepHists[c][n].title = [self titleForChange:c step:-1 nIndex:n];
            long histCol = kPlotWidthHistCols + c;
            long histRow = (kNumHistRows - 1) + kNumCohNoiseTypes - (1 - n);
            noStepHists[c][n].frame = NSMakeRect(kMarginPix + histCol * (kHistWidthPix + kMarginPix),
                                              kMarginPix + histRow * (kHistHeightPix + kMarginPix), kHistWidthPix, kHistHeightPix);
            [noStepHists[c][n] replaceColorIndex:0 withColor:n == kCohNoise ?
                        [NSColor colorWithDeviceRed:0.3 green:0.3 blue:0.7 alpha:1.0] :
                        [NSColor colorWithDeviceRed:0.0 green:0.0 blue:0.0 alpha:1.0]];
            noStepHists[c][n].needsDisplay = YES;
        }
        // set up the step histograms
        for (long s = 0; s < _blockStatus.numSteps[c]; s++) {
            if (s < _blockStatus.numSteps[c]) {
                histN[c][s] = 0;
                for (long bin = 0; bin < kMaxHistDurMS; bin++) {
                    histData[c][s][bin] = 0;
                }
                hists[c][s].plotBins = kPlotBinsDefault;
                long offset = [self offsetForChangeIndex:c stepIndex:s];
                long histRow = (kNumHistRows - 1) - offset / kMaxHistsPerRow;
                long histCol = offset % kMaxHistsPerRow;
                hists[c][s].frame = NSMakeRect(kMarginPix + histCol * (kHistWidthPix + kMarginPix),
                            kMarginPix + histRow * (kHistHeightPix + kMarginPix), kHistWidthPix, kHistHeightPix);
                hists[c][s].title = [self titleForChange:c step:s nIndex:-1];
                hists[c][s].hidden = NO;
                [hists[c][s] setXAxisLabel:(histRow == 0) ? @"Time (ms)" :@""];
                [hists[c][s] replaceColorIndex:0 withColor:_blockStatus.cohNoise[c][s] ?
                            [NSColor colorWithDeviceRed:0.3 green:0.3 blue:0.7 alpha:1.0] :
                            [NSColor colorWithDeviceRed:0.0 green:0.0 blue:0.0 alpha:1.0]];
            }
            else {
                hists[c][s].hidden = YES;
            }
            hists[c][s].needsDisplay = YES;
        }
    }

    scrollView.documentView.frame = NSMakeRect(0, 0, kContentWidthPix, kContentHeightPix);
    [super setBaseMaxContentSize:NSMakeSize(kContentWidthPix, kContentHeightPix)];
    NSRect windowFrameRect = [NSWindow frameRectForContentRect:scrollView.documentView.frame
                                                     styleMask:[self.window styleMask]];
    windowFrameRect.origin = self.window.frame.origin;
    [self.window setMaxSize:windowFrameRect.size];
    [self.window setFrame:windowFrameRect display:YES];
}

- (void)spike:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    TimestampData spikeData;
    
    [eventData getBytes:&spikeData length:sizeof(TimestampData)];
    if (spikeData.time >= 0 && spikeData.time < kMaxTrialDurMS) {
        trialHist[spikeData.time]++;
    }
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long taskMode;
    
    [eventData getBytes:&taskMode length:sizeof(taskMode)];
    if (taskMode == kTaskIdle) {
        if (_highlightHist != nil) {
            _highlightHist.highlightHist = NO;
            _highlightHist = nil;
        }
    }
}
- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_trial length:sizeof(TrialDesc)];
    _trialStartTimeAbs = eventTime.longValue;

    // Highlight the appropriate histogram
    _highlightHist.highlightHist = NO;
    if (!_trial.instructTrial) {
        _highlightHist = (_trial.changeSide == kRFDots) ? hists[_trial.changeIndex][_trial.stepIndex] :
                        noStepHists[_trial.changeIndex][_trial.cohNoise];
        _highlightHist.highlightHist = YES;
    }
    [self checkHistTimes];
    for (long bin = 0; bin < kMaxTrialDurMS; bin++) {
        trialHist[bin] = 0;
    }
    _dotsOnMS = _reactTimeMS = -1;
}

- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_trialCertify length:sizeof(long)];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    EOTType eotCode;
    LLNormDist *theDist;
    
    if (_trial.instructTrial || _trialCertify != 0) {
        return;
    }
    [eventData getBytes:&eotCode length:sizeof(long)];
    if ((eotCode != kEOTCorrect) && (eotCode != kEOTWrong)) {
        return;
    }
    long cIndex = _trial.changeIndex;
    long sIndex = (_trial.changeSide == kRFDots) ? _trial.stepIndex : -1;
    NSMutableArray __strong *theResp = respByCoh[_trial.changeIndex][_trial.cohNoise];
    long stepSize = kPlotStepCohPC;
    double *theData = (_trial.changeSide == kRFDots) ?
                                    &histData[cIndex][sIndex][0] : &noStepHistData[cIndex][_trial.cohNoise][0];
    long trialBin = _dotsOnMS - kHistPorchMS;
    long startCountBin = _dotsOnMS + _trial.preStepMS;
    long stopCountBin = _dotsOnMS + _trial.preStepMS + kSpikeWindowMS;
    double spikeCount = 0;
    for (long histBin = 0; histBin < kHistDurMS && trialBin < kMaxTrialDurMS; histBin++, trialBin++) {
        theData[histBin] += trialHist[trialBin];
        if (trialBin >= startCountBin && trialBin < stopCountBin) {
            spikeCount += trialHist[trialBin];
        }
    }
    spikeCount *= 1000.0 / kSpikeWindowMS;
    theDist = (_trial.changeSide == kRFDots) ? theResp[(long)(_trial.stepCohPC / stepSize)] :
            theResp[(long)(_trial.baseCohPC / stepSize)];
    [theDist addValue:spikeCount];
    LLHistView *theHist = (_trial.changeSide == kRFDots) ? hists[cIndex][sIndex] : noStepHists[cIndex][_trial.cohNoise];
    long *pN = (_trial.changeSide == kRFDots) ? &histN[cIndex][sIndex] : &noStepHistN[cIndex][_trial.cohNoise];
    [theHist setYUnit:1000.0 / ++(*pN)];
    [theHist setTitle:[NSString stringWithFormat:@"%@ n=%ld", [self titleForChange:cIndex step:sIndex
                                                                            nIndex:_trial.cohNoise], *pN]];
    theHist.needsDisplay = YES;
    long minN = LONG_MAX;
    long maxN = LONG_MIN;
    for (long c = 0; c < kNumChangeTypes; c++) {
        for (long s = 0; s < _blockStatus.numSteps[c]; s++) {
            long arrayIndex = _blockStatus.stepCohPC[c][s] / stepSize;
            minN = MIN(minN, ((LLNormDist *)theResp[arrayIndex]).n);
            if (((LLNormDist *)theResp[arrayIndex]).n > 0) {
                maxN = MAX(maxN, ((LLNormDist *)theResp[arrayIndex]).n);
            }
        }
    }
    NSString *titleString = [NSString stringWithFormat:@"%ld >= n <= %ld", minN, maxN];
    LLPlotView *thePlot = respCohPlot;
    thePlot.title = titleString;
    thePlot.needsDisplay = YES;
}

@end

