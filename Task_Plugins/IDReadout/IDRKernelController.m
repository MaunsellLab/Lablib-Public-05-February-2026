//
// IDRKernelController.m
// IDReadout
//
// Window with summary information about behavioral kernels.
//
// Copyright 2025-2026 All rights reserved.
//

#define NoGlobals

#import "IDRKernelController.h"
#import "IDR.h"
#import <Lablib/LLPlotView.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLPointDist.h>

typedef NS_ENUM(unsigned int, KernelType) {kDecKernel, kIncKernel, kBothKernels, kNumKernelTypes};
typedef NS_ENUM(unsigned int, TraceType) {kDecTrace, kIncTrace, kNumTraces};

#define kMaxCohData         250
#define kMaxNoiseValues     1000
#define kMaxPlotPoints      300
#define kXTickSpacing       100
#define kXLabelSpacing      5

#define timeMSToFrame(t)    round(t / 1000.0 * self.frameRateHz)

@interface IDRKernelController()
{
    NSMutableArray<LLPointDist *> *axisData;
    NSMutableArray<LLNormDist *> *traceData[kNumStreamTypes][kNumTraces];
    NSMutableArray<LLNormDist *> *hitKernelData[kNumStreamTypes][kNumKernelTypes];
    NSMutableArray<LLNormDist *> *missKernelData[kNumStreamTypes][kNumKernelTypes];
    NSMutableArray<LLNormDist *> *kernelData[kNumStreamTypes][kNumKernelTypes];
    BlockStatus lastStatus;
    long numKernelPoints;
    LLPlotView *kernelPlotPtrs[kNumKernelTypes];
    long trialCohs[kNumStreamTypes][kMaxNoiseValues];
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
@property IBOutlet LLPlotView *tracePlot;

@end

@implementation IDRKernelController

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
    self.tracePlot.numPoints = numKernelPoints;
    [self.tracePlot.scale setXOrigin:0 width:numKernelPoints];
    self.tracePlot.xAxisTickSpacing = tickInc;
    [self.tracePlot setXAxisTickLabels:labelArray];
    [self.tracePlot.xHighlights removeAllObjects];
    [self.tracePlot addXHighlightXMin:self.preStepMS / frameMS xMax:(self.preStepMS + self.stepMS) / frameMS];
    for (long kIndex = kDecKernel; kIndex < kNumKernelTypes; kIndex++) {
        kernelPlotPtrs[kIndex].numPoints = numKernelPoints;
        [kernelPlotPtrs[kIndex].scale setXOrigin:0 width:numKernelPoints];
        kernelPlotPtrs[kIndex].xAxisTickSpacing = tickInc;
        [kernelPlotPtrs[kIndex] setXAxisTickLabels:labelArray];
        [kernelPlotPtrs[kIndex].xHighlights removeAllObjects];
        [kernelPlotPtrs[kIndex] addXHighlightXMin:self.preStepMS / frameMS xMax:(self.preStepMS + self.stepMS) / frameMS];
    }
    [self reset:nil eventTime:nil];
    
    // save the last values on which an update was performed
    self.lastPreStepMS = self.preStepMS;
    self.lastStepMS = self.stepMS;
}

// Update a kernel plot. Kernels displayed online are based on the noise on the change side for each
// trial. We do not process any of the noise on the noChange side.
- (void)doOneKernelPlot:(KernelType)kernelType eot:(long)eotCode;
{
    if ((eotCode != kEOTCorrect) && (eotCode != kEOTWrong)) {       // only correct of wrong trials
        return;
    }
    [kernelPlotPtrs[kernelType].yHighlights removeAllObjects];
    // When we're doing the combined kernel, we will invert the decrement noise
    float hitMean, missMean;
    float factor = (kernelType == kBothKernels && self.trial.changeIndex == kDecChange) ? -1 : 1;
    for (long sIndex = 0; sIndex < kNumStreamTypes; sIndex++) {
        [kernelData[sIndex][kernelType] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
        for (long index = 0; index < self.numTimes; index++) {
            long thisPoint = timeMSToFrame(trialTimes[index]);
            long nextPoint = (index < self.numTimes - 1) ? timeMSToFrame(trialTimes[index + 1]) : numKernelPoints;
            NSAssert(nextPoint < kMaxPlotPoints, @"IDReadoutController: array overflow");
            for (long kIndex = thisPoint; kIndex < nextPoint; kIndex++) {
                if (eotCode == kEOTCorrect) {
                    [hitKernelData[sIndex][kernelType][kIndex] addValue:trialCohs[sIndex][index] * factor];
                    hitMean = hitKernelData[sIndex][kernelType][kIndex].mean;
                    missMean = missKernelData[sIndex][kernelType][kIndex].mean; // prevent miss mean nan
                    missMean = isnan(missMean) ? 0 : missMean;
                }
                else {
                    [missKernelData[sIndex][kernelType][kIndex] addValue:trialCohs[sIndex][index] * factor];
                    missMean = missKernelData[sIndex][kernelType][kIndex].mean;
                    hitMean = hitKernelData[sIndex][kernelType][kIndex].mean;   // prevent hit mean nan
                    hitMean = isnan(hitMean) ? 0 : hitMean;
                }
                [kernelData[sIndex][kernelType][kIndex] addValue:hitMean - missMean];
             }
        }
        // The SEM is the same for all kernel time bins.  It is the variance of the noise times sum of the
        // hit and miss count reciprocals. The variance of the binary noise is simply the square of its amplitude.
        // The hits and misses come into play because the variance of a binary value varies with p. Because the
        // null kernel is equal to zero, we just plot bands at ±2 kernel SEM.
        float noisePC = (sIndex == kPrefType) ? self.trial.prefCohNoisePC : self.trial.probeCohNoisePC;
        double kernelSEM = noisePC * noisePC *
            (1.0 / hitKernelData[sIndex][kernelType][0].n + 1 / missKernelData[sIndex][kernelType][0].n);
        [kernelPlotPtrs[kernelType] addYHighlightYMin:-2.0 * kernelSEM yMax:2.0 * kernelSEM];
    }
    [self titleForKernelPlot:kernelType];
    kernelPlotPtrs[kernelType].needsDisplay = YES;
}

- (instancetype)init;
{
    if ((self = [super initWithWindowNibName:@"IDRKernelController"]) != nil) {
        // Most initialization occurs in windowDidLoad
        _lastPreStepMS = -1;
        _lastStepMS = -1;
    }
    return self;
}

- (void)titleForKernelPlot:(KernelType)kType;
{
    NSString *typeLabels[kNumKernelTypes] = {@"Dec", @"Inc", @"Combined"};
    float nHit = hitKernelData[kPrefType][kType][0].n;
    float nTrials = nHit + missKernelData[kPrefType][kType][0].n;
    if (nTrials > 0) {
        kernelPlotPtrs[kType].title =
                            [NSString stringWithFormat:@"%@ Change-Side Means-Based Kernel (n=%.0f, %.0f%%, ±2 SEM)",
                            typeLabels[kType], nTrials, nHit / (nTrials) * 100];
    }
    else {
        kernelPlotPtrs[kType].title = [NSString stringWithFormat:@"%@ Kernel (n=%.0f)", typeLabels[kType], nTrials];
    }
}

- (void) windowDidLoad;
{
    NSColor *baseColors[kNumKernelTypes] = {
        [NSColor colorWithCalibratedRed:0.75 green:0.00 blue:0.75 alpha:1.0],
        [NSColor colorWithCalibratedRed:0.60 green:0.40 blue:0.20 alpha:1.0],
        [NSColor colorWithCalibratedRed:0.00 green:0.00 blue:0.00 alpha:1.0]};
    float plotWidths[kNumStreamTypes] = {1.75, 1.1};
    
    self.tracePlot.name = @"tracePlot";
    self.incAvgPlot.name = @"incAvgPlot";
    self.decAvgPlot.name = @"decAvgPlot";
    self.allAvgPlot.name = @"allAvgPlot";

    kernelPlotPtrs[kDecKernel] = self.decAvgPlot;          // average traces have their own plot
    kernelPlotPtrs[kIncKernel] = self.incAvgPlot;
    kernelPlotPtrs[kBothKernels] = self.allAvgPlot;

    [super windowDidLoad];
    // First create an NSArray of LLPointDists that will serve to plot the y=0 line
    axisData = [[NSMutableArray alloc] init];
    LLPointDist *theDist = [[LLPointDist alloc] init];
    [theDist addValue:0.0];
    for (long dIndex = 0; dIndex < kMaxPlotPoints; dIndex++) {
        [axisData addObject:theDist];
    }
    for (TraceType tIndex = 0; tIndex < kNumTraces; tIndex++) {
        for (long sIndex = 0; sIndex < kNumStreamTypes; sIndex++) {
            traceData[sIndex][tIndex] = [[NSMutableArray alloc] init];
            for (long distIndex = 0; distIndex < kMaxPlotPoints; distIndex++) {
                [traceData[sIndex][tIndex] addObject:[[LLNormDist alloc] init]];
            }
            [self.tracePlot addPlot:traceData[sIndex][tIndex] plotColor:baseColors[tIndex]
                          plotWidth:plotWidths[sIndex]];
        }
        self.tracePlot.yHighlightColor = [baseColors[tIndex] colorWithAlphaComponent:0.10];
    }
    self.tracePlot.scale.autoAdjustYMin = self.tracePlot.scale.autoAdjustYMax = YES;
    [self.tracePlot setXAxisLabel:@"Time from Stimulus On (ms)"];
    self.tracePlot.noMarkers = self.tracePlot.noErrorBars = YES;
    [self.tracePlot addPlot:axisData plotColor:[NSColor blackColor]];

    LLViewScale *avgScale = [[LLViewScale alloc] init];
    for (KernelType kIndex = 0; kIndex < kNumKernelTypes; kIndex++) {
        for (long sIndex = 0; sIndex < kNumStreamTypes; sIndex++) {
            kernelData[sIndex][kIndex] = [[NSMutableArray alloc] init];
            hitKernelData[sIndex][kIndex] = [[NSMutableArray alloc] init];
            missKernelData[sIndex][kIndex] = [[NSMutableArray alloc] init];
            for (long distIndex = 0; distIndex < kMaxPlotPoints; distIndex++) {
                [kernelData[sIndex][kIndex] addObject:[[LLNormDist alloc] init]];
                [hitKernelData[sIndex][kIndex] addObject:[[LLNormDist alloc] init]];
                [missKernelData[sIndex][kIndex] addObject:[[LLNormDist alloc] init]];
            }
            [kernelPlotPtrs[kIndex] addPlot:kernelData[sIndex][kIndex] plotColor:baseColors[kIndex]
                                  plotWidth:plotWidths[sIndex]];
        }
        if (kIndex >= kDecKernel) {
            kernelPlotPtrs[kIndex].scale = avgScale;
        }
        kernelPlotPtrs[kIndex].scale.autoAdjustYMin = kernelPlotPtrs[kIndex].scale.autoAdjustYMax = YES;
        [kernelPlotPtrs[kIndex] setXAxisLabel:@"Time from Stimulus On (ms)"];
        kernelPlotPtrs[kIndex].noMarkers = kernelPlotPtrs[kIndex].noErrorBars = YES;
        kernelPlotPtrs[kIndex].yHighlightColor = [baseColors[kIndex] colorWithAlphaComponent:0.10];
        [kernelPlotPtrs[kIndex] addPlot:axisData plotColor:[NSColor blackColor]];
        [self titleForKernelPlot:kIndex];
    }
    _preStepMS = _stepMS = _frameRateHz = -1;
    [self checkTimes];                                  // in case checkTimes got deferred for lack of a window
}

// MARK: - Lablib Event Handlers

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_blockStatus length:sizeof(BlockStatus)];
    BOOL needsReset = NO;
    for (long cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {
        needsReset |= _blockStatus.numSteps[cIndex] != lastStatus.numSteps[cIndex];
        for (long s = 0; s < _blockStatus.numSteps[cIndex]; s++) {
            needsReset |= _blockStatus.stepCohPC[cIndex][s] != lastStatus.stepCohPC[cIndex][s];
        }
    }
    if (needsReset || _blockStatus.baseCohs[kDecChange] != lastStatus.baseCohs[kDecChange] ||
                      _blockStatus.baseCohs[kIncChange] != lastStatus.baseCohs[kIncChange] ||
                      _blockStatus.prefCohNoisePC != lastStatus.prefCohNoisePC ||
                      _blockStatus.probeCohNoisePC != lastStatus.probeCohNoisePC ||
                      _blockStatus.cohNoiseFrameMS != lastStatus.cohNoiseFrameMS) {
        [self reset:nil eventTime:nil];
    }
    lastStatus = _blockStatus;
}

- (void)changePrefCohsPC:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    self.numCohs = eventData.length / sizeof(long);
    long *ptr = (long *)eventData.bytes;
    for (long index = 0; index < self.numCohs; index++) {
        trialCohs[kPrefType][index] = *ptr++;
    }
}

- (void)changeProbeCohsPC:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long *ptr = (long *)eventData.bytes;
    for (long index = 0; index < self.numCohs; index++) {
        trialCohs[kProbeType][index] = *ptr++;
    }
}

// changeTimesMS always come after the changePrefCohsPC and changeProbeCohsPC. When changeTimesMS arrive,
// we load the traceData that show the noise that will be used during the trial.
- (void)changeTimesMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    self.numTimes = eventData.length / sizeof(long);
    long *ptr = (long *)eventData.bytes;
    for (long index = 0; index < self.numTimes; index++) {
        trialTimes[index] = *ptr++;
    }
    // Clear the previous single traces
    for (long sIndex = 0; sIndex < kNumStreamTypes; sIndex++) {
        [traceData[sIndex][kDecTrace] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
        [traceData[sIndex][kIncTrace] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
    }
    // Load the current single traces
    long cIndex = self.trial.changeIndex;
    for (long timeIndex = 0; timeIndex < self.numTimes; timeIndex++) {
        long thisPoint = timeMSToFrame(trialTimes[timeIndex]);
        long nextPoint = (timeIndex < self.numTimes - 1) ? timeMSToFrame(trialTimes[timeIndex + 1]) : numKernelPoints;
        NSAssert(nextPoint < kMaxPlotPoints, @"IDReadoutController: array overflow");
        for (long sIndex = 0; sIndex < kNumStreamTypes; sIndex++) {
            for (long tIndex = thisPoint; tIndex < nextPoint; tIndex++) {
                [traceData[sIndex][cIndex][tIndex] addValue:trialCohs[sIndex][timeIndex]];
            }
        }
    }
    // Update plot display
    self.tracePlot.title = [NSString stringWithFormat:@"Coherence %@ %@",
                            (cIndex == kDecChange) ? @"Decrement" : @"Increment",
                            (self.trial.cohNoise) ? @"Noise" : @"(no noise)"];
    self.tracePlot.needsDisplay = YES;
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
    long minNoisePC = MIN(self.blockStatus.prefCohNoisePC, self.blockStatus.probeCohNoisePC);
    long maxNoisePC = MAX(self.blockStatus.prefCohNoisePC, self.blockStatus.probeCohNoisePC);
    if (minNoisePC > 0 && maxNoisePC <= 100) {
        [self.tracePlot.scale setYOrigin:floor(-maxNoisePC) - 1 height:2 * (ceil(maxNoisePC) + 1)];
    }
    else {
        [self.tracePlot.scale setYOrigin:-1 height:2];
    }
    self.tracePlot.needsDisplay = YES;
    for (long sIndex = 0; sIndex < kNumStreamTypes; sIndex++) {
        [traceData[sIndex][kDecTrace] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
        [traceData[sIndex][kIncTrace] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
        for (KernelType kIndex = 0; kIndex < kNumKernelTypes; kIndex++) {
            [kernelData[sIndex][kIndex] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
            [hitKernelData[sIndex][kIndex] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
            [missKernelData[sIndex][kIndex] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
            [kernelPlotPtrs[kIndex].yHighlights removeAllObjects];
            if (minNoisePC > 0 && maxNoisePC <= 100) {
                [kernelPlotPtrs[kIndex].scale setYOrigin:floor(-maxNoisePC) - 1 height:2 * (ceil(maxNoisePC) + 1)];
            }
            else {
                [kernelPlotPtrs[kIndex].scale setYOrigin:-1 height:2];
            }
            kernelPlotPtrs[kIndex].needsDisplay = YES;
            [self titleForKernelPlot:kIndex];
        }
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
    EOTType eotCode;
    
    if (self.trial.instructTrial || self.trialCertify != 0 || !self.trial.cohNoise) {
        return;
    }
    if (self.numCohs <= 0 || self.numTimes <= 0) {
        return;
    }
    if (self.numCohs != self.numTimes) {
        return;
    }
    [eventData getBytes:&eotCode length:sizeof(long)];
    if ((eotCode == kEOTCorrect) || (eotCode == kEOTWrong)) {
        [self doOneKernelPlot:(self.trial.changeIndex == kDecChange) ? kDecKernel : kIncKernel eot:(long)eotCode];
        [self doOneKernelPlot:kBothKernels eot:(long)eotCode];
    }
}

@end

