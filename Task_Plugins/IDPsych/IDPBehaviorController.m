//
// IDPBehaviorController.m
// IDPsych
//
// Window with summary information about behavioral performance.
//
// Copyright 2006-2026 All rights reserved.
//

#define NoGlobals

#import "IDPBehaviorController.h"
#import "IDPUtilities.h"
#import <Lablib/LLBinomDist.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLPointDist.h>
#import <Lablib/LLTextUtil.h>

#define kMarginPix          10
#define kMaxTimes           7
#define kPlotBinsDefault    10
#define kPlotHeightPix      250
#define kNumPlots           2
#define kPlotWidthPix       600
#define kXTickSpacing       100

#define contentWidthPix     (kNumPlots * kPlotWidthPix + (kNumPlots + 1) * kMarginPix)
#define contentHeightPix    (kPlotHeightPix + 2 * kMarginPix)

@interface IDPBehaviorController()

@property (retain)      LLPointDist *emptyPoint;
@property (retain)      NSMutableArray *stairData;
@property (retain)      NSArray *stairPlots;
@property TrialDesc     trial;
@property long          trialCertify;
@property long          trialPlotType;

@end

@implementation IDPBehaviorController {

    NSMutableArray  *xAxisLabelArray;
    long            numTrials[kStairTypes][kTrialTypes];
    float           thresholds[kStairTypes][kTrialTypes];
    float           threshSteps[kStairTypes][kTrialTypes];
}

- (instancetype)init;
{
   if ((self = [super initWithWindowNibName:@"IDPBehaviorController"]) != nil) {
    }
    return self;
}

- (LLPlotView *)initializePlot:(long)index;
{
    NSRect plotRect = NSMakeRect((index == kRStair) ? 2 * kMarginPix + kPlotWidthPix: kMarginPix, kMarginPix,
                (index == kLRStair) ? 2 * kPlotWidthPix + kMarginPix : kPlotWidthPix, kPlotHeightPix);
    LLPlotView *thePlot = [[LLPlotView alloc] initWithFrame:plotRect];
    thePlot.numPoints = 0;
    for (long p = 0; p < 4; p++) {
        [thePlot addPlot:self.stairData[index][p] plotColor:[LLStandardDataEvents eotColor:p % 2]];
    }
    [thePlot setXAxisLabel:@"Trial Number"];
    [thePlot setYAxisLabel:@"Step Coherence (%)"];
    thePlot.scale.height = 100;
    [thePlot.scale setAutoAdjustYMax:NO];
    [thePlot setYMin:0.0 yMax:100];
    thePlot.noLines = YES;
    [scrollView.documentView addSubview:thePlot];
    return thePlot;
}

- (void) windowDidLoad;
{
    [super windowDidLoad];
    xAxisLabelArray = [[NSMutableArray alloc] init];
    // StairData contains an NSArray for each plot type (LR, L, R).  Each of those NSArrays contains 4 arrays, one
    // for inc correct, inc wrong, dec correct, dec wrong
    self.stairData = [[NSMutableArray alloc] init];
    for (long s = 0; s < kStairTypes; s++) {
        [self.stairData addObject:[[NSMutableArray alloc] init]];
        for (long index = 0; index < 4; index++) {
            [self.stairData[s] addObject:[[NSMutableArray alloc] init]];
        }
    }

    // Initialize the staircase plots.
    self.stairPlots = [NSArray arrayWithObjects:[self initializePlot:0], [self initializePlot:1],
                       [self initializePlot:2], nil];
    _emptyPoint = [[LLPointDist alloc] init];
    [self reset:nil eventTime:nil];
    scrollView.documentView.frame = NSMakeRect(0, 0, contentWidthPix, contentHeightPix);
    [super setBaseMaxContentSize:NSMakeSize(contentWidthPix, contentHeightPix)];

    [zoomButton.cell setBordered:NO];
    [zoomButton.cell setBezeled:YES];
    zoomButton.cell.font = [NSFont labelFontOfSize:10.0];

}

// MARK: - Lablib Event Handlers

- (int)precisionForCoh:(float)coherencePC;
{
    int precision = -log10(fabsf(coherencePC));
    return MAX(0, precision + 1);
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    for (long s = 0; s < kStairTypes; s++) {
        for (long index = 0; index < 4; index++) {
            [((NSMutableArray *)self.stairData[s][index]) removeAllObjects];
        }
        numTrials[s][kDecTrial] = numTrials[s][kIncTrial] = 0;
        thresholds[s][kDecTrial] = thresholds[s][kIncTrial] = 0;
        threshSteps[s][kDecTrial] = threshSteps[s][kIncTrial] = 0;
        LLPlotView *thePlot = self.stairPlots[s];
        thePlot.numPoints = 0;
        thePlot.title = @"";
        [thePlot setXMin:0 xMax:0];
        thePlot.needsDisplay = YES;
    }
}

- (void)stairType:(NSData *)eventData eventTime:(NSNumber *)eventTime;      // users changes stair type (joint/LR
{
    StairType type;
    
    [eventData getBytes:&type length:sizeof(StairType)];
    BOOL plotLR = (type == kLRStair);
    ((LLPlotView *)self.stairPlots[kLRStair]).hidden = !plotLR;
    ((LLPlotView *)self.stairPlots[kLStair]).hidden = ((LLPlotView *)self.stairPlots[kRStair]).hidden = plotLR;
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_trial length:sizeof(TrialDesc)];
}

- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_trialCertify length:sizeof(long)];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    EOTType eotCode;
    
    [eventData getBytes:&eotCode length:sizeof(long)];
    if (((eotCode != kEOTCorrect) && (eotCode != kEOTWrong)) || self.trialCertify != 0) {
        return;
    }
    short activeLine = eotCode + self.trial.stepDir * 2;     // combination of inc/dec and correct/wrong
    for (long plotLine = 0; plotLine < 4; plotLine++) {
        if (plotLine == activeLine) {
            LLPointDist *thePoint = [[LLPointDist alloc] init];
            [thePoint addValue:self.trial.stepCohPC];
            [self.stairData[self.trial.stairType][plotLine] addObject:thePoint];
        }
        else {
            [self.stairData[self.trial.stairType][plotLine] addObject:self.emptyPoint];
        }
    }
    thresholds[self.trial.stairType][self.trial.stepDir] = self.trial.stepCohPC;
    threshSteps[self.trial.stairType][self.trial.stepDir] = self.trial.threshStepsPC;
    numTrials[self.trial.stairType][self.trial.stepDir]++;
    long plotTrials = numTrials[self.trial.stairType][kDecTrial] + numTrials[self.trial.stairType][kIncTrial];
    LLPlotView *thePlot = self.stairPlots[self.trial.stairType];
    thePlot.numPoints = plotTrials;
    [thePlot setXMin:0 xMax:plotTrials - 1];
    thePlot.xAxisTickSpacing = plotTrials - 1;
    [thePlot setHighlightYRangeFrom:self.trial.baseCohPC - 1.0 to:self.trial.baseCohPC + 1.0];
    if (numTrials[self.trial.stairType][kDecTrial] > 0 && numTrials[self.trial.stairType][kIncTrial] > 0) {
        thePlot.title = [NSString stringWithFormat:
            @"    Incs: n=%ld, thresh %.*f%% (%.0f\u279a%.0f%%), %.*f%% steps; Decs: n= %ld, thresh %.*f%% (%.0f\u2798%.0f%%), %.*f%% steps",
            numTrials[self.trial.stairType][kIncTrial],
            [self precisionForCoh:self.trial.baseCohPC - thresholds[self.trial.stairType][kIncTrial]],
            thresholds[self.trial.stairType][kIncTrial] - self.trial.baseCohPC, self.trial.baseCohPC,
            thresholds[self.trial.stairType][kIncTrial],
            [self precisionForCoh:threshSteps[self.trial.stairType][kIncTrial]],
            threshSteps[self.trial.stairType][kIncTrial],
            numTrials[self.trial.stairType][kDecTrial],
            [self precisionForCoh:self.trial.baseCohPC - thresholds[self.trial.stairType][kDecTrial]],
            self.trial.baseCohPC - thresholds[self.trial.stairType][kDecTrial], self.trial.baseCohPC,
            thresholds[self.trial.stairType][kDecTrial],
            [self precisionForCoh:threshSteps[self.trial.stairType][kDecTrial]],
            threshSteps[self.trial.stairType][kDecTrial]];
    }
    else if (numTrials[self.trial.stairType][kDecTrial] > 0) {
        thePlot.title = [NSString stringWithFormat:@"Decs: n=%ld, thresh %.*f%% (%.0f\u2798%.0f%%), %.*f%% steps",
            numTrials[self.trial.stairType][kDecTrial],
            [self precisionForCoh:self.trial.baseCohPC - thresholds[self.trial.stairType][kDecTrial]],
            fabsf(self.trial.baseCohPC - thresholds[self.trial.stairType][kDecTrial]), self.trial.baseCohPC,
            thresholds[self.trial.stairType][kDecTrial],
            [self precisionForCoh:threshSteps[self.trial.stairType][kDecTrial]],
            threshSteps[self.trial.stairType][kDecTrial]];
    }
    else if (numTrials[self.trial.stairType][kIncTrial] > 0) {
        thePlot.title = [NSString stringWithFormat:@"Incs: n=%ld, thresh %.*f%% (%.0f\u279a%.0f%%), %.*f%% steps",
            numTrials[self.trial.stairType][kIncTrial],
            [self precisionForCoh:self.trial.baseCohPC - thresholds[self.trial.stairType][kIncTrial]],
            fabsf(self.trial.baseCohPC - thresholds[self.trial.stairType][kIncTrial]), self.trial.baseCohPC,
            thresholds[self.trial.stairType][kIncTrial],
            [self precisionForCoh:threshSteps[self.trial.stairType][kIncTrial]],
            threshSteps[self.trial.stairType][kIncTrial]];
    }
    thePlot.needsDisplay = YES;
}

@end
