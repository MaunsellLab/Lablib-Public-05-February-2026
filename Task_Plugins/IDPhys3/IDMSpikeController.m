//
// IDMSpikeController.m
// IDPhys3
//
// Window with summary information about spike responses.
//
// Copyright 2006-2026 All rights reserved.
//

#define NoGlobals

#import "IDMSpikeController.h"
#import "IDM.h"
#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLRDK.h>

typedef NS_ENUM(unsigned int, ColType) {k0Col, k1Col, kTotalCol, kNumCols};
typedef NS_ENUM(unsigned int, RowType) {kIncRow, kNullRow, kDecRow, kNumRows};

#define kContentHeightPix   ((kHistHeightPix + kMarginPix) * kHistRows + kPlotHeightPix + 2 * kMarginPix)
#define kContentWidthPix    (MAX(kPlotWidthPix, ((kHistWidthPix + kMarginPix) * kHistsPerRow + kMarginPix)))
#define kHistDurMS          (MIN(kMaxHistDurMS, kHistPorchMS + _trial.preStepMS + _trial.stepMS + kHistPorchMS))
#define kHistHeightPix      150
#define kHistPorchMS        250
#define kHistsPerDir        (_blockStatus.numSteps[kDecChange] + _blockStatus.numSteps[kIncChange])
#define kHistRows           (kRowsPerDir * kNumDirTypes)
#define kHistWidthPix       200
#define kHistsPerRow        (MIN(kHistsPerDir, kMaxHistsPerRow))
#define kLabelHeightPix     16
#define kLeftMarginPix      125
#define kMarginPix          10
#define kMaxHistDurMS       2000
#define kMaxHistsPerRow     kMaxCohStep
#define kMaxTrialDurMS      30000
#define kNumCohData         (100 / kPlotStepCohPC)
#define kPlotBinsDefault    10
#define kPlotHeightPix      (2 * kHistHeightPix + kMarginPix)
#define kPlotStepCohPC      2
#define kPlotWidthHistCols  3
#define kPlotWidthPix       (kPlotWidthHistCols * (kHistWidthPix + kMarginPix))
#define kRowsPerDir         (kHistsPerDir / (kMaxHistsPerRow + 1) + 1)
#define kSpikeWindowMS      _trial.stepMS
#define kTickSpacingCohPC   10

@interface IDMSpikeController()

@property BlockStatus   blockStatus;
@property long          dotsOnMS;
@property float         frameRateHz;
@property LLHistView    *highlightHist;
@property long          reactTimeMS;
@property TrialDesc     trial;
@property long          trialCertify;
@property unsigned long trialStartTimeAbs;

@end

@implementation IDMSpikeController
{
    LLPlotView *respCohPlot;
    IBOutlet NSScrollView *scrollView;
}
static LLHistView *hists[kNumDirTypes][kNumChangeTypes][kMaxCohStep];
static double histData[kNumDirTypes][kNumChangeTypes][kMaxCohStep][kMaxHistDurMS];
static long histN[kNumDirTypes][kNumChangeTypes][kMaxCohStep];
static LLHistView *noStepHists[kNumDirTypes][kNumChangeTypes];
static double noStepHistData[kNumDirTypes][kNumChangeTypes][kMaxHistDurMS];
static long noStepHistN[kNumDirTypes][kNumChangeTypes];
static double trialHist[kMaxTrialDurMS];
static NSMutableArray *respByCoh[kNumChangeTypes];

- (void)checkHistTimes;
{
    static long lastPreStepMS = -1;
    static long lastStepMS = -1;

    if (_trial.preStepMS != lastPreStepMS || _trial.stepMS != lastStepMS) {
        NSMutableArray *xHistLabels = [[NSMutableArray alloc] init];
        for (long tick = -1; tick * kHistPorchMS <= kHistDurMS; tick++) {
            if (!(tick % 2)) {
                [xHistLabels addObject:[NSString stringWithFormat:@"%ld", tick * kHistPorchMS]];
            }
            else {
                [xHistLabels addObject:@""];
            }
        }
        for (long d = 0; d < kNumDirTypes; d++) {
            for (long c = 0; c < kNumChangeTypes; c++) {
                [self changeHistTiming:noStepHists[d][c] hidden:NO labels:xHistLabels];
                for (long s = 0; s < kMaxCohStep; s++) {
                    LLHistView *theHist = hists[d][c][s];
                    [self changeHistTiming:theHist hidden:s >= _blockStatus.numSteps[c] labels:xHistLabels];
                }
            }
        }
        lastPreStepMS = _trial.preStepMS;
        lastStepMS = _trial.stepMS;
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
    if ((self = [super initWithWindowNibName:@"IDMSpikeController"]) != nil) {
        // Most initialization occurs in windowDidLoad
    }
    return self;
}

// Offset in change/step array for a histogram.  Return an offset that puts decrements first in descending order,
// followed by increments in ascending order.
- (long)offsetForChangeIndex:(long)cIndex stepIndex:(long)sIndex;
{
    return _blockStatus.numSteps[kDecChange] + ((cIndex == kDecChange) ? -(1 + sIndex) : sIndex);
}

- (void)setUpHistogram:(LLViewScale *)scale dirIndex:(long)dIndex changeIndex:(long)cIndex stepIndex:(long)sIndex;
{
    LLHistView *theHist;
    double *theData;

    // Actual frames are set up in reseet:, after all parameters have been set
    NSRect histFrame = NSMakeRect(kMarginPix, kMarginPix, kHistWidthPix, kHistHeightPix);
    // The histograms for no coherence step are flagged with a negative sIndex
    if (sIndex < 0) {
        theHist = noStepHists[dIndex][cIndex] = [[LLHistView alloc] initWithFrame:histFrame scaling:scale];
        theData = noStepHistData[dIndex][cIndex];
    }
    else {
        theHist = hists[dIndex][cIndex][sIndex] = [[LLHistView alloc] initWithFrame:histFrame scaling:scale];
        theData = histData[dIndex][cIndex][sIndex];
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

- (NSString *)titleForDir:(long)d change:(long)c step:(long)s;
{
    NSString *title;
    static NSString *arrowChangeString[] = {@"\u279a", @"\u2798", @"\u2799"};                  // NE, SE, E
    
    if (s < 0) {
        title = [NSString stringWithFormat:@"%@ %ld%%%@%ld%%", (d == kPrefDir) ? @"Pref" : @"Null",
                 _blockStatus.baseValues[c], arrowChangeString[2], _blockStatus.baseValues[c]];
    }
    else {
        long arrowIndex = (_blockStatus.stepValue[c][s] == _blockStatus.baseValue) ? 2 : 1 - c;
        title = [NSString stringWithFormat:@"%@ %ld%%%@%ld%%, %+ld%%", (d == kPrefDir) ? @"Pref" : @"Null",
                 _blockStatus.baseValues[c], arrowChangeString[arrowIndex], _blockStatus.stepValue[c][s],
                 _blockStatus.stepValue[c][s] - _blockStatus.baseValues[c]];
    }
    return title;
}

- (void) windowDidLoad;
{
    [super windowDidLoad];
        
    // Initialize the histogram views. Histograms are a 3D array by direction, change and step
    LLViewScale *histScaling = [[LLViewScale alloc] init];
    for (long d = 0; d < kNumDirTypes; d++) {               // pref and null directions
        for (long c = 0; c < kNumChangeTypes; c++) {        // increment and decrements
            [self setUpHistogram:histScaling dirIndex:d changeIndex:c stepIndex:-1];
            for (long s = 0; s < kMaxCohStep; s++) {
                [self setUpHistogram:histScaling dirIndex:d changeIndex:c stepIndex:s];
            }
        }
    }
    [self checkHistTimes];
    
    NSColor *baseColors[kNumChangeTypes] = {[NSColor colorWithCalibratedRed:0.75 green:0.0 blue:0.75 alpha:1.0],
                        [NSColor colorWithCalibratedRed:0.6 green:0.4 blue:0.2 alpha:1.0]};
    respCohPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(kMarginPix,
                    kMarginPix + (kHistHeightPix + kMarginPix) * kHistRows, kPlotWidthPix, kPlotHeightPix)];
    for (long cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {
        respByCoh[cIndex] = [[NSMutableArray alloc] init];
        for (long coh = 0; coh < kNumCohData + 1; coh++) {
            [respByCoh[cIndex] addObject:[[LLNormDist alloc] init]];
        }
        [respCohPlot addPlot:respByCoh[cIndex] plotColor:baseColors[cIndex]];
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
    static BlockStatus lastStatus = {};

    [eventData getBytes:&_blockStatus length:sizeof(BlockStatus)];
    // If the number of step coherences has changed, we have to reset to reposition the histograms
    BOOL needsReset = NO;
    for (long cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {
        needsReset |= _blockStatus.numSteps[cIndex] != lastStatus.numSteps[cIndex];
        for (long s = 0; s < _blockStatus.numSteps[cIndex]; s++) {
            needsReset |= _blockStatus.stepValue[cIndex][s] != lastStatus.stepValue[cIndex][s];
        }
    }
    if (needsReset || _blockStatus.baseValues[kDecChange] != lastStatus.baseValues[kDecChange] ||
                                _blockStatus.baseValues[kIncChange] != lastStatus.baseValues[kIncChange]) {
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
    [respCohPlot.xHighlights removeAllObjects];
    long step = kPlotStepCohPC;
    for (long c = kDecChange; c < kNumChangeTypes; c++) {
        long baseStep = _blockStatus.baseValues[c] / step;
        [respCohPlot addXHighlightXMin:baseStep - 1 xMax:baseStep + 1];
    }
    for (long c = 0; c < kNumChangeTypes; c++) {
        [respByCoh[c] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
    }
    respCohPlot.frame = NSMakeRect(kMarginPix, kMarginPix + (kHistHeightPix + kMarginPix) * kHistRows,
                                     kPlotWidthPix, kPlotHeightPix);
    respCohPlot.needsDisplay = YES;
    
    // reposition the histograms
    for (long d = 0; d < kNumDirTypes; d++) {
        for (long c = 0; c < kNumChangeTypes; c++) {
            noStepHistN[d][c] = 0;
            for (long bin = 0; bin < kMaxHistDurMS; bin++) {
                noStepHistData[d][c][bin] = 0;
            }
            noStepHists[d][c].plotBins = kPlotBinsDefault;
            noStepHists[d][c].title = [self titleForDir:d change:c step:-1];
            long histCol = kPlotWidthHistCols + c;
            long histRow = kHistRows + kNumDirTypes - d - 1;
            noStepHists[d][c].frame = NSMakeRect(kMarginPix + histCol * (kHistWidthPix + kMarginPix),
                        kMarginPix + histRow * (kHistHeightPix + kMarginPix), kHistWidthPix, kHistHeightPix);
            noStepHists[d][c].needsDisplay = YES;
            for (long s = 0; s < _blockStatus.numSteps[c]; s++) {
                if (s < _blockStatus.numSteps[c]) {
                    histN[d][c][s] = 0;
                    for (long bin = 0; bin < kMaxHistDurMS; bin++) {
                        histData[d][c][s][bin] = 0;
                    }
                    hists[d][c][s].plotBins = kPlotBinsDefault;
                    long offset = [self offsetForChangeIndex:c stepIndex:s];
                    histRow = kRowsPerDir + kRowsPerDir / kNumDirTypes - d * kRowsPerDir -
                                offset / kMaxHistsPerRow;
                    histCol = offset % kMaxHistsPerRow;
                    hists[d][c][s].frame = NSMakeRect(kMarginPix + histCol * (kHistWidthPix + kMarginPix),
                                kMarginPix + histRow * (kHistHeightPix + kMarginPix), kHistWidthPix, kHistHeightPix);
                    hists[d][c][s].title = [self titleForDir:d change:c step:s];
                    hists[d][c][s].hidden = NO;
                    [hists[d][c][s] setXAxisLabel:(histRow == 0) ? @"Time (ms)" :@""];
                }
                else {
                    hists[d][c][s].hidden = YES;
                }
                hists[d][c][s].needsDisplay = YES;
            }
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
        _highlightHist = (_trial.changeSide == kRFDots) ?
                hists[_trial.driftDirIndex][_trial.changeIndex][_trial.stepIndex] : 
                noStepHists[_trial.driftDirIndex][_trial.changeIndex];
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
    long dIndex = _trial.driftDirIndex;
    long cIndex = _trial.changeIndex;
    long sIndex = (_trial.changeSide == kRFDots) ? _trial.stepIndex : -1;
    NSMutableArray __strong **theResp = respByCoh;
    long stepSize = kPlotStepCohPC;
    double *theData = (_trial.changeSide == kRFDots) ?
                                    &histData[dIndex][cIndex][sIndex][0] : &noStepHistData[dIndex][cIndex][0];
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
    theDist = (_trial.changeSide == kRFDots) ? theResp[dIndex][(long)(_trial.stepValue / stepSize)] :
            theResp[dIndex][(long)(_trial.baseValue / stepSize)];
    [theDist addValue:spikeCount];
    LLHistView *theHist = (_trial.changeSide == kRFDots) ? hists[dIndex][cIndex][sIndex] : noStepHists[dIndex][cIndex];
    long *pN = (_trial.changeSide == kRFDots) ? &histN[dIndex][cIndex][sIndex] : &noStepHistN[dIndex][cIndex];
    [theHist setYUnit:1000.0 / ++(*pN)];
    [theHist setTitle:[NSString stringWithFormat:@"%@, n=%ld", [self titleForDir:dIndex change:cIndex
                                                                            step:sIndex], *pN]];
    theHist.needsDisplay = YES;
    long minN = LONG_MAX;
    long maxN = LONG_MIN;
    for (long d = 0; d < kNumDirTypes; d++) {
        for (long c = 0; c < kNumChangeTypes; c++) {
            for (long s = 0; s < _blockStatus.numSteps[c]; s++) {
                long arrayIndex = _blockStatus.stepValue[c][s] / stepSize;
                minN = MIN(minN, ((LLNormDist *)theResp[d][arrayIndex]).n);
                if (((LLNormDist *)theResp[d][arrayIndex]).n > 0) {
                    maxN = MAX(maxN, ((LLNormDist *)theResp[d][arrayIndex]).n);
                }
            }
        }
    }
    NSString *titleString = [NSString stringWithFormat:@"%ld >= n <= %ld", minN, maxN];
    LLPlotView *thePlot = respCohPlot;
    thePlot.title = titleString;
    thePlot.needsDisplay = YES;
}

@end

