//
// IDKKernelController.m
// IDKernel
//
// Window with summary information about behavioral kernels.
//
// Copyright 2025-2026 All rights reserved.
//

#define NoGlobals

#import "IDKKernelController.h"
#import "IDK.h"
#import <Lablib/LLPlotView.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLPointDist.h>

typedef NS_ENUM(unsigned int, PlotType) {kSinglePlot, kAvgPlot, kNumPlotTypes};
typedef NS_ENUM(unsigned int, KernelType) {kDecKernel, kIncKernel, kAvgDecKernel, kAvgIncKernel, kAvgAllKernel,
    kNumKernelTypes};

#define kHistHeightPix      150
#define kHistWidthPix       200
#define kLabelHeightPix     16
#define kMarginPix          10
#define kMaxHistsPerRow     kMaxCohStep
#define kMaxPlotPoints      300
#define kNumHists           (_blockStatus.numSteps[kDecChange] + _blockStatus.numSteps[kIncChange])
#define kNumHistRows        (kNumHists / (kMaxHistsPerRow + 1) + 1)
#define kPlotHeightPix      (2 * kHistHeightPix + kMarginPix)
#define kPlotStepCohPC      2
#define kPlotWidthHistCols  3
#define kPlotWidthPix       (kPlotWidthHistCols * (kHistWidthPix + kMarginPix))

#define kMaxCohData         250
#define kMaxNoiseValues     1000
#define kXTickSpacing       100
#define kXLabelSpacing      5

#define timeMSToFrame(t)    round(t / 1000.0 * self.frameRateHz)

@interface IDKKernelController()
{
    NSMutableArray<LLPointDist *> *axisData;
    NSMutableArray<LLNormDist *> *kernelData[kNumKernelTypes];
    BlockStatus lastStatus;
    long numKernelPoints;
    LLPlotView *plotPtrs[kNumKernelTypes];
    long trialCohs[kMaxNoiseValues];
    long trialTimes[kMaxNoiseValues];
}

@property BlockStatus   blockStatus;
@property float         frameRateHz;
@property (nonatomic, assign) long lastPreStepMS;
@property (nonatomic, assign) long lastStepMS;
@property long          noiseSide;
@property long          numCohs;
@property long          numTimes;
@property long          preStepMS;
@property long          reactTimeMS;
@property long          stepMS;
@property TrialDesc     trial;
@property long          trialCertify;

@property IBOutlet LLPlotView *allAvgPlot;
@property IBOutlet LLPlotView *decAvgPlot;
@property IBOutlet LLPlotView *incAvgPlot;
@property IBOutlet LLPlotView *singlePlot;

@end

@implementation IDKKernelController

- (void)checkTimes;
{
    if (self.preStepMS < 0 || self.stepMS < 0 || self.frameRateHz < 0) {
        return;
    }
    if (self.preStepMS == self.lastPreStepMS && self.stepMS == self.lastStepMS) {
        return;
    }
    if (!self.isWindowLoaded) {
        return;
    }
    // The plot points are aligned with video frames. Calculate how many are needed and adjust the labels
    long durMS = self.preStepMS + self.stepMS;
    float frameMS = 1000.0 / self.frameRateHz;
    numKernelPoints = timeMSToFrame(durMS) + 1;
    long tickInc = round(kXTickSpacing / frameMS);
    
    // Create new labels for the time axis
    NSMutableArray *labelArray = [[NSMutableArray alloc] init];
    for (long lIndex = 0; lIndex <= durMS / tickInc; lIndex++) {
        if (lIndex % kXLabelSpacing == 0) {
            [labelArray addObject:[NSString stringWithFormat:@"%ld", lIndex * kXTickSpacing]];
        }
        else {
            [labelArray addObject:@""];
        }
    }
    for (long kIndex = kIncKernel; kIndex < kNumKernelTypes; kIndex++) {
        plotPtrs[kIndex].numPoints = numKernelPoints;
        [plotPtrs[kIndex].scale setXOrigin:0 width:numKernelPoints];
        plotPtrs[kIndex].xAxisTickSpacing = tickInc;
        [plotPtrs[kIndex] setXAxisTickLabels:labelArray];
        [plotPtrs[kIndex].xHighlights removeAllObjects];
        [plotPtrs[kIndex] addXHighlightXMin:self.preStepMS / frameMS xMax:(self.preStepMS + self.stepMS) / frameMS];
    }
    [self reset:nil eventTime:nil];
    
    // save the last values on which an update was performed
    self.lastPreStepMS = self.preStepMS;
    self.lastStepMS = self.stepMS;
}

- (void)doOneAveragePlot:(KernelType)kernelType eot:(long)eotCode;
{
    NSString *typeLabels[kNumKernelTypes] = {@"", @"", @"Decrement", @"Increment", @"All"};
    long factor = (eotCode == kEOTCorrect) ? 1 : -1;
    if (kernelType == kAvgAllKernel) {
        factor *= ((self.trial.changeIndex == kIncChange) ? 1 : -1);
    }
    double sumSEM = 0.0;
    for (long index = 0; index < self.numTimes; index++) {
        long thisPoint = timeMSToFrame(trialTimes[index]);
        long nextPoint = (index < self.numTimes - 1) ? timeMSToFrame(trialTimes[index + 1]) : numKernelPoints;
        NSAssert(nextPoint < kMaxPlotPoints, @"IDKernelController: array overflow");
        for (long kIndex = thisPoint; kIndex < nextPoint; kIndex++) {
            [kernelData[kernelType][kIndex] addValue:trialCohs[index] * factor];
            sumSEM += kernelData[kernelType][kIndex].se;
        }
    }
    if (sumSEM > 0) {
        double twiceSEM = 2.0 * sumSEM / numKernelPoints;
        [plotPtrs[kernelType].yHighlights removeAllObjects];
        [plotPtrs[kernelType] addYHighlightYMin:-twiceSEM yMax:twiceSEM];
    }
    long n = kernelData[kernelType][0].n;
    plotPtrs[kernelType].title = [NSString stringWithFormat:@"Average of %@ Trials %@", typeLabels[kernelType],
                                        (n < 2) ? @"" : [NSString stringWithFormat:@"(n=%ld, ±2 SEM)", n]];
    plotPtrs[kernelType].needsDisplay = YES;
}

- (instancetype)init;
{
    if ((self = [super initWithWindowNibName:@"IDKKernelController"]) != nil) {
        // Most initialization occurs in windowDidLoad
        _lastPreStepMS = -1;
        _lastStepMS = -1;
    }
    return self;
}

- (void)titleForPlotType:(KernelType)kType;
{
    NSString *typeLabels[kNumKernelTypes] = {@"Decrement", @"Increment", @"Decrement", @"Increment", @"All"};
    long n = kernelData[kType][0].n;
    plotPtrs[kType].title = [NSString stringWithFormat:@"%@ %@ Trial%@%@",
        (kType <= kIncKernel) ? @"Most Recent" : @"Average of",
        typeLabels[kType],
        (kType <= kIncKernel) ? @"" : @"s",
        (kType <= kIncKernel || n < 2) ? @"" : [NSString stringWithFormat:@" (n=%ld, ±2 SEM)", n]];
}

- (void) windowDidLoad;
{
    NSColor *baseColors[kNumKernelTypes] = {
        [NSColor colorWithCalibratedRed:0.75 green:0.00 blue:0.75 alpha:1.0],
        [NSColor colorWithCalibratedRed:0.60 green:0.40 blue:0.20 alpha:1.0],
        [NSColor colorWithCalibratedRed:0.75 green:0.00 blue:0.75 alpha:1.0],
        [NSColor colorWithCalibratedRed:0.60 green:0.40 blue:0.20 alpha:1.0],
        [NSColor colorWithCalibratedRed:0.00 green:0.00 blue:0.00 alpha:1.0]};
    
    plotPtrs[kDecKernel] = self.singlePlot;             // both single traces share the same plot
    plotPtrs[kIncKernel]= self.singlePlot;
    plotPtrs[kAvgDecKernel] = self.decAvgPlot;          // average traces have their own plot
    plotPtrs[kAvgIncKernel] = self.incAvgPlot;
    plotPtrs[kAvgAllKernel] = self.allAvgPlot;

    [super windowDidLoad];
    // First create an NSArray of LLPointDists that will serve to plot the y=0 line
    axisData = [[NSMutableArray alloc] init];
    LLPointDist *theDist = [[LLPointDist alloc] init];
    [theDist addValue:0.0];
    for (long dIndex = 0; dIndex < kMaxPlotPoints; dIndex++) {
        [axisData addObject:theDist];
    }
    LLViewScale *avgScale = [[LLViewScale alloc] init];
    for (KernelType kIndex = 0; kIndex < kNumKernelTypes; kIndex++) {
        kernelData[kIndex] = [[NSMutableArray alloc] init];
        for (long distIndex = 0; distIndex < kMaxPlotPoints; distIndex++) {
            [kernelData[kIndex] addObject:[[LLNormDist alloc] init]];
        }
        [plotPtrs[kIndex] addPlot:kernelData[kIndex] plotColor:baseColors[kIndex]];
        if (kIndex >= kAvgDecKernel) {
            plotPtrs[kIndex].scale = avgScale;
        }
        plotPtrs[kIndex].scale.autoAdjustYMin = plotPtrs[kIndex].scale.autoAdjustYMax = YES;
        [plotPtrs[kIndex] setXAxisLabel:@"Time from Stimulus On (ms)"];
        plotPtrs[kIndex].noMarkers = plotPtrs[kIndex].noErrorBars = YES;
        plotPtrs[kIndex].yHighlightColor = [baseColors[kIndex] colorWithAlphaComponent:0.10];
        [plotPtrs[kIndex] addPlot:axisData plotColor:[NSColor blackColor]];
        [self titleForPlotType:kIndex];
    }
    _preStepMS = _stepMS = _frameRateHz = -1;
    [self checkTimes];                                  // in case checkTimes got deferred for lack of a window
}

// MARK: - Lablib Event Handlers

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
                      _blockStatus.baseCohs[kIncChange] != lastStatus.baseCohs[kIncChange] ||
                      _blockStatus.cohNoisePC != lastStatus.cohNoisePC ||
                      _blockStatus.cohNoiseFrameMS != lastStatus.cohNoiseFrameMS) {
        [self reset:nil eventTime:nil];
    }
    lastStatus = _blockStatus;
}

- (void)changeCohsPC:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    self.numCohs = eventData.length / sizeof(long);
    long *ptr = (long *)eventData.bytes;
    for (long index = 0; index < self.numCohs; index++) {
        trialCohs[index] = *ptr++;
    }
}

// changeTimesMS always come after the changeCohsPC
- (void)changeTimesMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    self.numTimes = eventData.length / sizeof(long);
    long *ptr = (long *)eventData.bytes;
    for (long index = 0; index < self.numTimes; index++) {
        trialTimes[index] = *ptr++;
    }
    [kernelData[kDecKernel] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
    [kernelData[kIncChange] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
    long cIndex = self.trial.changeIndex;
    for (long timeIndex = 0; timeIndex < self.numTimes; timeIndex++) {
        long thisPoint = timeMSToFrame(trialTimes[timeIndex]);
        long nextPoint = (timeIndex < self.numTimes - 1) ? timeMSToFrame(trialTimes[timeIndex + 1]) : numKernelPoints;
        NSAssert(nextPoint < kMaxPlotPoints, @"IDKernelController: array overflow");
        for (long kIndex = thisPoint; kIndex < nextPoint; kIndex++) {
            [kernelData[cIndex][kIndex] addValue:trialCohs[timeIndex]];
        }
    }
    plotPtrs[cIndex].title = [NSString stringWithFormat:@"Coherence %@ %@",
                            (cIndex == kDecChange) ? @"Decrement" : @"Increment",
                            (self.trial.cohNoise) ? @"" : @"(no noise)"];
    plotPtrs[cIndex].needsDisplay = YES;
}

// frameRateHz should get posted before preStepMS and stepMS, but it seems like sometimes it doesn't,
// so call checkTimes to make sure that gets handled at least once at the start of the file.

- (void)frameRateHz:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_frameRateHz length:sizeof(float)];
    [self checkTimes];
}

- (void)preStepMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_preStepMS length:sizeof(long)];
    [self checkTimes];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    // clear all the data
    for (KernelType kIndex = 0; kIndex < kNumKernelTypes; kIndex++) {
        [kernelData[kIndex] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
        if (kIndex == kDecKernel) {
            continue;
        }
        [plotPtrs[kIndex].yHighlights removeAllObjects];
        if (self.blockStatus.cohNoisePC > 0 && self.blockStatus.cohNoisePC <= 100) {
            [plotPtrs[kIndex].scale setYOrigin:floor(-self.blockStatus.cohNoisePC) - 1
                                                 height:2 * (ceil(self.blockStatus.cohNoisePC) + 1)];
        }
        else {
            [plotPtrs[kIndex].scale setYOrigin:-1 height:2];
        }
        plotPtrs[kIndex].needsDisplay = YES;
        [self titleForPlotType:kIndex];
    }
}

- (void)stepMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_stepMS length:sizeof(long)];
    [self checkTimes];
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long taskMode;
    
    [eventData getBytes:&taskMode length:sizeof(taskMode)];
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_trial length:sizeof(TrialDesc)];
    self.numCohs = self.numTimes = 0;
}

- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_trialCertify length:sizeof(long)];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    if (self.trial.instructTrial || self.trialCertify != 0 || !self.trial.cohNoise) {
        return;
    }
    if (self.numCohs <= 0 || self.numTimes <= 0) {
        return;
    }
    if (self.numCohs != self.numTimes) {
        NSLog(@"Mis-match numCohs and numTimes (%ld and %ld)", self.numCohs, self.numTimes);
        return;
    }
    
    EOTType eotCode;
    [eventData getBytes:&eotCode length:sizeof(long)];
    if ((eotCode != kEOTCorrect) && (eotCode != kEOTWrong)) {
        return;
    }

    long cIndex = self.trial.changeIndex;
    [self doOneAveragePlot:(cIndex == kDecChange) ? kAvgDecKernel : kAvgIncKernel eot:(long)eotCode];
    [self doOneAveragePlot:kAvgAllKernel eot:(long)eotCode];
}

@end

