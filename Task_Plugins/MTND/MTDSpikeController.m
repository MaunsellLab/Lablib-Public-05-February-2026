//
// MTDSpikeController.m
// IDPhys
//
// Window with summary information about spike responses.
//
// Copyright 2006-2026 All rights reserved.
//

#define NoGlobals

#import "MTDSpikeController.h"
#import <Lablib/LLNormDist.h>
#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotView.h>

#define kCenterNullAlone    (stimDesc.centerIndex == kNullStim && stimDesc.offsetIndex == kNoStim)
#define kCenterPrefAlone    (stimDesc.centerIndex == kPrefStim && stimDesc.offsetIndex == kNoStim)
#define kContentHeightPix   ((kHistHeightPix + kMarginPix) * kNumHistRows + kPlotHeightPix + 2 * kMarginPix)
#define kContentWidthPix    MAX(kHistRowWidthPix, kPlotRowWidthPix)
#define kHistHeightPix      150
#define kHistRowWidthPix    ((kHistWidthPix + kMarginPix) * kHistsPerRow + kMarginPix)
#define kHistPorchMS        (mapSetting.stimDurMS / 2)
#define kHistWidthPix       150
#define kMarginPix          10
#define kMaxHistDurMS       2000
#define kMaxHistsPerRow     7
#define kMaxTrialDurMS      30000
#define kMaxXAxisTicks      6
#define kHistsPerRow        MAX(3, (MIN(kMaxHistsPerRow, blockStatus.numOffsets)))
#define kNumHistRows        ((blockStatus.numOffsets <= kMaxHistsPerRow) ? 1 : 2)
#define kNullPrefPair       (stimDesc.centerIndex == kNullStim && stimDesc.offsetIndex == kPrefStim)
#define kOffsetNullAlone    (stimDesc.centerIndex == kNoStim && stimDesc.offsetIndex == kNullStim)
#define kOffsetPrefAlone    (stimDesc.centerIndex == kNoStim && stimDesc.offsetIndex == kPrefStim)
#define kPlotBinsDefault    10
#define kPlotHeightPix      250
#define kPlotRespWidthPix   400
#define kPrefNullPair       (stimDesc.centerIndex == kPrefStim && stimDesc.offsetIndex == kNullStim)
#define kPlotRowWidthPix    (kPlotRespWidthPix + 200 + 3 * kMarginPix)

#define kMTDSpikeWindowVisibleKey   @"MTDSpikeWindowVisible"
#define kMTDSpikeWindowAutosaveKey  @"MTDSpikeWindowAutosave"

typedef NS_ENUM(unsigned int, ResponseType) {kPref, kNull, kPrefNull, kNullPref, kNumResp};

@interface MTDSpikeController()

@end

@implementation MTDSpikeController
{
    BlockStatus blockStatus;
    long histN[kMaxOffsets];
    LLHistView *hists[kMaxOffsets];
    double histData[kMaxOffsets][kMaxHistDurMS];
    MapSetting mapSetting;
    long photodiodeTime;
    NSMutableArray *respData[kNumResp];
    LLPlotView *respPlot;
    NSMutableArray *stimDescs;
    TrialDesc trial;
    long trialCertify;
    double trialHist[kMaxTrialDurMS];
}

- (void)checkHistTimes;
{
    static long lastStimDurMS = -1;

    if (mapSetting.stimDurMS != lastStimDurMS) {
        long histDurMS = MIN(mapSetting.stimDurMS + 2 * kHistPorchMS, kMaxHistDurMS);
        for (long offset = 0; offset < kMaxOffsets; offset++) {
            LLHistView *histView = hists[offset];
            [histView setXTickLabelSpacing:1];
            histView.xTickSpacing = kHistPorchMS;
            NSMutableArray *tickLabels = [[NSMutableArray alloc] init];
            for (long tick = 0; tick < histDurMS / kHistPorchMS; tick++) {
                if (tick == 1 || tick == 3) {
                    [tickLabels addObject:[NSString stringWithFormat:@"%ld",
                                                                (tick == 1) ? 0 : mapSetting.stimDurMS]];
                }
                else {
                    [tickLabels addObject:@""];
                }
            }
            [histView setXTickLabels:tickLabels];
            [histView setDisplayXMin:0 xMax:histDurMS];
            histView.dataLength = histDurMS;
            [histView clearAllFills];
            [histView fillXFrom:kHistPorchMS to:kHistPorchMS + mapSetting.stimDurMS
                                    color:[NSColor colorWithCalibratedRed:0.9 green:0.9 blue:0.9 alpha:1.0]];
            [histView setNeedsDisplay:YES];
        }
        lastStimDurMS = mapSetting.stimDurMS;
    }
}

- (NSRect)frameForHist:(long)stepIndex;
{
    long histIndex;
    long numSteps = (blockStatus.numOffsets - 1) / 2;
    if (stepIndex > numSteps) {                     // mapping position
        histIndex = 2 * numSteps - stepIndex;
    }
    else if (stepIndex > 0) {                       // test positions
        histIndex = numSteps + stepIndex;
    }
    else {                                          // center position
        histIndex = numSteps;
    }
    return NSMakeRect(kMarginPix + (histIndex % kMaxHistsPerRow) * (kHistWidthPix + kMarginPix),
                   kMarginPix + (kHistHeightPix + kMarginPix) * (kNumHistRows > 1 && histIndex < kMaxHistsPerRow),
                   kHistWidthPix, kHistHeightPix);
}

- (instancetype)init;
{
    if ((self = [super initWithWindowNibName:@"MTDSpikeController"]) != nil) {
        [self window];                            // Force the window to load now
        self.shouldCascadeWindows = NO;
        self.windowFrameAutosaveName = kMTDSpikeWindowAutosaveKey;
    }
    return self;
}

- (void)setUpHistogram:(LLViewScale *)scale stepIndex:(long)stepIndex;
{
    hists[stepIndex] = [[LLHistView alloc] initWithFrame:[self frameForHist:stepIndex] scaling:scale];
    [hists[stepIndex] setScale:scale];
    double *pBin = histData[stepIndex];
    for (long bin = 0; bin < kMaxHistDurMS; bin++) {
        *pBin++ = 0;
    }
    [hists[stepIndex] setData:histData[stepIndex] length:kMaxHistDurMS
                                color:[NSColor colorWithDeviceRed:0.3 green:0.3 blue:0.7 alpha:1.0]];
    [hists[stepIndex] setPlotBins:kPlotBinsDefault];
    [hists[stepIndex] setAutoBinWidth:YES];
    [hists[stepIndex] setSumWhenBinning:NO];
 
    long histDurMS = MIN(6 * kHistPorchMS, kMaxHistDurMS);
    for (long offset = 0; offset < kMaxOffsets; offset++) {
        LLHistView *histView = hists[offset];
        [histView setDisplayXMin:0 xMax:histDurMS];
        histView.dataLength = histDurMS;
        [histView clearAllFills];
        [histView fillXFrom:kHistPorchMS to:kHistPorchMS + mapSetting.stimDurMS
                      color:[NSColor colorWithCalibratedRed:0.9 green:0.9 blue:0.9 alpha:1.0]];
    }
    if (kNumHistRows == 1 || stepIndex > kMaxHistsPerRow) {
        [hists[stepIndex] setXAxisLabel:@"Time (ms)"];
    }
    [scrollView.documentView addSubview:hists[stepIndex]];
}

- (void)windowDidBecomeKey:(NSNotification *)aNotification;
{
    [[NSUserDefaults standardUserDefaults] setObject:@YES forKey:kMTDSpikeWindowVisibleKey];
}

- (void) windowDidLoad;
{
    [super windowDidLoad];
    scrollView.documentView.frame = NSMakeRect(0, 0, kContentWidthPix, kContentHeightPix);
    [super setBaseMaxContentSize:NSMakeSize(kContentWidthPix, kContentHeightPix)];
    [self.window setFrameUsingName:kMTDSpikeWindowAutosaveKey];      // Needed when opened a second time
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kMTDSpikeWindowVisibleKey]) {
        [self.window makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    }

    // Initialize the histogram views
     LLViewScale *histScaling = [[LLViewScale alloc] init];
    for (long offset = 0; offset < kMaxOffsets; offset++) {
        [self setUpHistogram:histScaling stepIndex:offset];
    }
    mapSetting.stimDurMS = 200;
    [self checkHistTimes];
    // Initialize the plot views
    stimDescs = [[NSMutableArray alloc] init];
    respPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(kMarginPix,
                    kMarginPix + (kHistHeightPix + kMarginPix) * kNumHistRows, kPlotRespWidthPix, kPlotHeightPix)];
    // Initialize the response by absolute coherence plot.
    NSColor *baseColors[kNumResp] = {   [NSColor colorWithCalibratedRed:0.75 green:0.00 blue:0.75 alpha:1.0],
                                        [NSColor colorWithCalibratedRed:0.60 green:0.40 blue:0.20 alpha:1.0],
                                        [NSColor colorWithCalibratedRed:0.25 green:0.10 blue:0.70 alpha:1.0],
                                        [NSColor colorWithCalibratedRed:0.40 green:0.60 blue:0.10 alpha:1.0]};
    for (long respType = 0; respType < kNumResp; respType++) {
        respData[respType] = [[NSMutableArray alloc] init];
        for (long offset = 0; offset < kMaxOffsets; offset++) {
            [respData[respType] addObject:[[LLNormDist alloc] init]];
        }
        [respPlot addPlot:respData[respType] plotColor:baseColors[respType]];
    }
    [respPlot setXAxisLabel:@"Stimulus Offset"];
    [respPlot.scale setAutoAdjustYMax:YES];
    [respPlot setXMin:0.0 xMax:blockStatus.numOffsets - 1];
    respPlot.numPoints = blockStatus.numOffsets;
    [scrollView.documentView addSubview:respPlot];
}

- (BOOL)windowShouldClose:(NSNotification *)aNotification;
{
    [self.window orderOut:self];
    [[NSUserDefaults standardUserDefaults] setObject:@NO forKey:kMTDSpikeWindowVisibleKey];
    [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    return NO;
}

//============================================================================================
// Posted events
//============================================================================================

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    BlockStatus lastStatus = blockStatus;
    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
    BOOL needsReset = blockStatus.numOffsets != lastStatus.numOffsets;
    if (needsReset) {
        for (long offset = 0; offset < blockStatus.numOffsets; offset++) {
            hists[offset].frame = [self frameForHist:offset];
        }
        long stepIndex;
        long numSteps = (blockStatus.numOffsets - 1) / 2;
        long numTicks = blockStatus.numOffsets;
        long xLabelInterval =  1 + ceil(numTicks / kMaxXAxisTicks);
        NSMutableArray *labelArray = [[NSMutableArray alloc] init];
        for (long tick = 0; tick < numTicks; tick++) {
            if (tick % xLabelInterval != 0) {
                [labelArray addObject:@""];
            }
            else {
                stepIndex = (tick < numSteps) ? blockStatus.numOffsets - tick - 1 : tick - numSteps;
                [labelArray addObject:[NSString stringWithFormat:@"%.1f", blockStatus.offsetsDeg[stepIndex]]];
            }
        }
        [respPlot setXAxisTickLabels:labelArray];
        respPlot.frame = NSMakeRect(kMarginPix, kMarginPix + (kHistHeightPix + kMarginPix) * kNumHistRows,
                                         kPlotRespWidthPix, kPlotHeightPix);
    }
    // If anything else critical has changed, we'll still need to do a reset
    else {
        for (long offset = 0; offset < blockStatus.numOffsets; offset++) {
            needsReset |= lastStatus.offsetsDeg[offset] != blockStatus.offsetsDeg[offset];
            needsReset |= lastStatus.azimuthDeg[offset] != blockStatus.azimuthDeg[offset];
            needsReset |= lastStatus.elevationDeg[offset] != blockStatus.elevationDeg[offset];
            if (needsReset) {
                break;
            }
        }
    }
    if (needsReset) {
        [self reset:nil eventTime:nil];
    }
}

- (void)extendedEOT:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    ExtendedEOTType eotCode;
    
    [eventData getBytes:&eotCode length:sizeof(long)];
    if (((EOTType)eotCode != kEOTCorrect) || trialCertify != 0) {
        return;
    }
    for (NSValue *value in stimDescs) {                         // for each RF stimulus presentation
        StimDesc stimDesc;
        [value getValue:&stimDesc];
        if (stimDesc.listType != kValidStim) {                  // ignore invalid stimuli
            continue;
        }
        long stimDurMS = (stimDesc.stimOffFrame - stimDesc.stimOnFrame) * 1000.0 / stimDesc.frameRateHz;
        long startBinTrialMS = photodiodeTime + stimDesc.frameRendered * 1000.0 / stimDesc.frameRateHz;
        if (startBinTrialMS - kHistPorchMS < 0 || startBinTrialMS + stimDurMS + kHistPorchMS >= kMaxTrialDurMS) {
            continue;
        }
        long spikeCount = 0;
        double *tBin = &trialHist[startBinTrialMS];
        for (long bin = 0; bin < stimDurMS; bin++) {
            spikeCount += *tBin++;
        }
        // Update the spike rate plots
        long stepIndex = stimDesc.stepIndex;
        if (kCenterPrefAlone || kOffsetPrefAlone) {
            startBinTrialMS -= kHistPorchMS;
            tBin = &trialHist[startBinTrialMS];
            for (long bin = 0; bin < stimDurMS + 2 * kHistPorchMS; bin++) {
                histData[stepIndex][bin] += *tBin++;
            }
            LLHistView *histView = hists[stepIndex];
            [histView setYUnit:1000.0 / ++histN[stepIndex]];
            [histView setTitle:[NSString stringWithFormat:@"%.1f°: A %.1f° E %.1f°",
                                blockStatus.offsetsDeg[stepIndex], blockStatus.azimuthDeg[stepIndex],
                                blockStatus.elevationDeg[stepIndex]]];
            [histView setNeedsDisplay:YES];
        }
        
        LLNormDist *respDist = nil;
        long numSteps = (blockStatus.numOffsets - 1) / 2;
        long respIndex = stepIndex + numSteps;
        if (respIndex > 2 * numSteps) {
            respIndex = 3 * numSteps - respIndex;
        }
        if (kCenterPrefAlone || kOffsetPrefAlone) {
            respDist = respData[kPref][respIndex];
        }
        else if (kCenterNullAlone || kOffsetNullAlone) {
            respDist = respData[kNull][respIndex];
        }
        else if (kPrefNullPair) {
            respDist = respData[kPrefNull][respIndex];
        }
        else if (kNullPrefPair) {
            respDist = respData[kNullPref][respIndex];
        }
        if (respDist != nil) {
            [respDist addValue:spikeCount * 1000.0 / stimDurMS];
            respPlot.needsDisplay = YES;
        }
    }
    long minN = LONG_MAX;
    long maxN = LONG_MIN;
    for (long offset = 0; offset < blockStatus.numOffsets; offset++) {
        minN = MIN(minN, histN[offset]);
        maxN = MAX(maxN, histN[offset]);
    }
    if (maxN > 0) {
        [respPlot setTitle:[NSString stringWithFormat:@"n >= %ld", minN]];
    }
}

- (void)photodiodeTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&photodiodeTime length:sizeof(long)];
}

- (void)mapSetting:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&mapSetting length:sizeof(long)];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long halfPoints = (blockStatus.numOffsets - 1) / 2 + 1;
    
    respPlot.numPoints = blockStatus.numOffsets;
    [respPlot setXMin:0.0 xMax:blockStatus.numOffsets - 1];
    [respPlot.xHighlights removeAllObjects];
    [respPlot addXHighlightXMin:halfPoints - 1.1 xMax:halfPoints - 0.9];
    for (long resp = kPref; resp < kNumResp; resp++) {
        [respData[resp] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
    }
    [respPlot setNeedsDisplay:YES];

    // clear histograms
    for (long offset = 0; offset < kMaxOffsets; offset++) {
        hists[offset].hidden = offset >= blockStatus.numOffsets;
        if (!hists[offset].hidden) {
            histN[offset] = 0;
            double *pBin = histData[offset];
            for (long bin = 0; bin < kMaxHistDurMS; bin++) {
                *pBin++ = 0;
            }
            [hists[offset] setTitle:[NSString stringWithFormat:@"%.1f°", blockStatus.offsetsDeg[offset]]];
            [hists[offset] setPlotBins:kPlotBinsDefault];
            [hists[offset] setNeedsDisplay:YES];
        }
    }
    [self checkHistTimes];
    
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
    if (spikeData.channel == 0 && spikeData.time >= 0 && spikeData.time < kMaxTrialDurMS) {
        trialHist[spikeData.time]++;
    }
}

- (void)stimDesc:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    StimDesc stimDesc;
    
    [eventData getBytes:&stimDesc length:sizeof(StimDesc)];
    if (stimDesc.stimLoc == kRFGabor0) {
        [stimDescs addObject:[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]];
    }
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long taskMode;
    
    [eventData getBytes:&taskMode length:sizeof(taskMode)];
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self checkHistTimes];
    [stimDescs removeAllObjects];
    for (long bin = 0; bin < kMaxTrialDurMS; bin++) {
        trialHist[bin] = 0;
    }
    photodiodeTime = -1;
}

- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&trialCertify length:sizeof(long)];
}
@end

