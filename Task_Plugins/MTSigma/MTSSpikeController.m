//
// MTSSpikeController.m
// IDPhys
//
// Window with summary information about spike responses.
//
// Copyright 2006-2026 All rights reserved.
//

#define NoGlobals

#import "MTSSpikeController.h"
#import "MTS.h"
#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLNormDist.h>

#define kContentHeightPix   ((kHistHeightPix + kMarginPix) * kNumHistRows + kPlotHeightPix + 2 * kMarginPix)
#define kContentWidthPix    MAX(kHistRowWidthPix, kPlotRowWidthPix)
#define kHistRowWidthPix    ((kHistWidthPix + kMarginPix) * kHistsPerRow + kMarginPix)
#define kHistHeightPix      150
#define kHistWidthPix       150
#define kHistsPerRow        MAX(1, MIN(kMaxHistsPerRow, blockStatus.numContrasts))
#define kHistPorchMS        (mapSetting.stimDurMS / 2)
#define kMarginPix          10
#define kMaxHistDurMS       2000
#define kMaxHistsPerRow     kMaxContrasts
#define kMaxTrialDurMS      30000
#define kNumHistRows        4
#define kPlotBinsDefault    10
#define kPlotHeightPix      250
#define kPlotRespWidthPix   400
#define kPlotRowWidthPix    (kPlotRespWidthPix + 200 + 3 * kMarginPix)
#define kTypeFromLocDir     (loc * kNumRFLoc + dir)

#define kMTSSpikeWindowVisibleKey   @"MTSSpikeWindowVisible"
#define kMTSSpikeWindowAutosaveKey  @"MTSSpikeWindowAutosave"

typedef NS_ENUM(unsigned int, RespType) {kCentPref, kCentNonPref, kPeriphPref, kPeriphNonPref, kNumResp};

@interface MTSSpikeController()

@end

@implementation MTSSpikeController
{
    BlockStatus     blockStatus;
    double          histData[kNumRFLoc * kNumRFDir][kMaxContrasts][kMaxHistDurMS];
    long            histN[kNumRFLoc * kNumRFDir][kMaxContrasts];
    long            histPorchMS;
    LLHistView      *hists[kNumRFLoc * kNumRFDir][kMaxContrasts];
    MapSetting      mapSetting;
    long            photodiodeTime;
    NSMutableArray  *respData[kNumResp];
    LLPlotView      *respPlot;
    NSMutableArray  *stimDescs;
    TrialDesc       trial;
    long            trialCertify;
    double          trialHist[kMaxTrialDurMS];
}

NSString *dirStrings[kNumRFDir] = {@"Pref", @"NPref"};
NSString *locStrings[kNumRFLoc] = {@"Cent", @"Peri"};

- (void)checkHistTimes;
{
    static long lastStimDurMS = -1;

    if (mapSetting.stimDurMS != lastStimDurMS) {
        long histDurMS = MIN(mapSetting.stimDurMS + 2 * kHistPorchMS, kMaxHistDurMS);
        for (LocType loc = 0; loc < kNumRFLoc; loc++) {
            for (DirType dir = 0; dir < kNumRFDir; dir++) {
                for (long cIndex = 0; cIndex < kMaxContrasts; cIndex++) {
                    LLHistView *histView = hists[kTypeFromLocDir][cIndex];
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
                    histView.needsDisplay = YES;
                }
            }
        }
        lastStimDurMS = mapSetting.stimDurMS;
    }
}

- (instancetype)init;
{
    if ((self = [super initWithWindowNibName:@"MTSSpikeController"]) != nil) {
        [self window];                            // Force the window to load now
    }
    return self;
}

- (void)setUpHistogram:(LLViewScale *)scale locDir:(long)locDir contrastIndex:(long)cIndex color:(NSColor *)pColor;
{
    NSRect theRect = NSMakeRect(kMarginPix + cIndex * (kHistWidthPix + kMarginPix),
            kMarginPix + (kHistHeightPix + kMarginPix) * (kNumHistRows - locDir - 1), kHistWidthPix, kHistHeightPix);
    LLHistView *theHist = hists[locDir][cIndex] = [[LLHistView alloc] initWithFrame:theRect scaling:scale];
    [theHist setScale:scale];
    double *pBin = histData[locDir][cIndex];
    for (long bin = 0; bin < kMaxHistDurMS; bin++) {
        *pBin++ = 0;
    }
    [theHist setData:histData[locDir][cIndex] length:kMaxHistDurMS color:pColor];
    [theHist setPlotBins:kPlotBinsDefault];
    [theHist setAutoBinWidth:YES];
    [theHist setSumWhenBinning:NO];
 
    long histDurMS = MIN(6 * kHistPorchMS, kMaxHistDurMS);
    [theHist setDisplayXMin:0 xMax:histDurMS];
    theHist.dataLength = histDurMS;
    [theHist clearAllFills];
    [theHist fillXFrom:kHistPorchMS to:kHistPorchMS + mapSetting.stimDurMS
                  color:[NSColor colorWithCalibratedRed:0.9 green:0.9 blue:0.9 alpha:1.0]];
    if (locDir == 0) {
        [theHist setXAxisLabel:@"Time (ms)"];
    }
    [scrollView.documentView addSubview:theHist];
}

- (void)windowDidBecomeKey:(NSNotification *)aNotification;
{
    [[NSUserDefaults standardUserDefaults] setObject:@YES forKey:kMTSSpikeWindowVisibleKey];
}

- (void) windowDidLoad;
{
    NSColor *plotColors[kNumResp] = {[NSColor colorWithCalibratedRed:0.25 green:0.10 blue:0.70 alpha:1.0],
                                    [NSColor colorWithCalibratedRed:0.25 green:0.10 blue:0.70 alpha:0.5],
                                    [NSColor colorWithCalibratedRed:0.40 green:0.60 blue:0.10 alpha:1.0],
                                    [NSColor colorWithCalibratedRed:0.40 green:0.60 blue:0.10 alpha:0.5]};
    [super windowDidLoad];
    self.shouldCascadeWindows = NO;
    self.windowFrameAutosaveName = kMTSSpikeWindowAutosaveKey;
    scrollView.documentView.frame = NSMakeRect(0, 0, kContentWidthPix, kContentHeightPix);
    [super setBaseMaxContentSize:NSMakeSize(kContentWidthPix, kContentHeightPix)];
    [self.window setFrameUsingName:kMTSSpikeWindowAutosaveKey];      // Needed when opened a second time
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kMTSSpikeWindowVisibleKey]) {
        [self.window makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    }

    // Initialize the histogram views
    LLViewScale *histScaling = [[LLViewScale alloc] init];
    for (long locDir = 0; locDir < kNumRFLoc * kNumRFDir; locDir++) {
        for (long cIndex = 0; cIndex < kMaxContrasts; cIndex++) {
            [self setUpHistogram:histScaling locDir:locDir contrastIndex:cIndex color:plotColors[locDir]];
        }
    }
    mapSetting.stimDurMS = 200;
    [self checkHistTimes];
    // Initialize the plot views
    stimDescs = [[NSMutableArray alloc] init];
    respPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(kMarginPix,
                    kMarginPix + (kHistHeightPix + kMarginPix) * kNumHistRows, kPlotRespWidthPix, kPlotHeightPix)];
    // Initialize the response by absolute coherence plot.
    for (long respType = 0; respType < kNumResp; respType++) {
        respData[respType] = [[NSMutableArray alloc] init];
        for (long offset = 0; offset < kMaxContrasts; offset++) {
            [respData[respType] addObject:[[LLNormDist alloc] init]];
        }
        [respPlot addPlot:respData[respType] plotColor:plotColors[respType]];
    }
    [respPlot setXAxisLabel:@"Stimulus Contrast"];
    [respPlot.scale setAutoAdjustYMax:YES];
    [respPlot setXMin:0.0 xMax:2 - 1];
    respPlot.numPoints = 2;
    [scrollView.documentView addSubview:respPlot];
}

- (BOOL)windowShouldClose:(NSNotification *)aNotification;
{
    [self.window orderOut:self];
    [[NSUserDefaults standardUserDefaults] setObject:@NO forKey:kMTSSpikeWindowVisibleKey];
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
    BOOL needsReset = blockStatus.numContrasts != lastStatus.numContrasts;
    if (needsReset) {
        NSMutableArray *labelArray = [[NSMutableArray alloc] init];
        for (long cIndex = 0; cIndex < blockStatus.numContrasts; cIndex++) {
            [labelArray addObject:[NSString stringWithFormat:@"%.0f%%", blockStatus.contrasts[cIndex] * 100.0]];
        }
        [respPlot setXAxisTickLabels:labelArray];
    }
    // If azimuths, elevations or directions have changed, we'll still need to do a reset
    else {
        for (long locDir = 0; (locDir < kNumRFLoc) && !needsReset; locDir++) {
            needsReset |= lastStatus.azimuthDeg[locDir] != blockStatus.azimuthDeg[locDir];
            needsReset |= lastStatus.elevationDeg[locDir] != blockStatus.elevationDeg[locDir];
            needsReset |= lastStatus.dirDeg[locDir] != blockStatus.dirDeg[locDir];
        }
    }
    if (needsReset) {
        [self reset:nil eventTime:nil];
    }
}

- (void)extendedEOT:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    ExtendedEOTType eotCode;

    if (trialCertify != 0) {
        return;
    }
   [eventData getBytes:&eotCode length:sizeof(long)];
    if (eotCode != (ExtendedEOTType)kEOTCorrect) {
        return;
    }
    for (NSValue *value in stimDescs) {                    // for each RF stimulus presentation
        StimDesc stimDesc;
        [value getValue:&stimDesc];
        if (stimDesc.locType == kTaskLoc || stimDesc.stimType != kValidStim) {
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
        LLNormDist *respDist = respData[stimDesc.locType * kNumRFLoc + stimDesc.dirType][stimDesc.contrastIndex];
        [respDist addValue:spikeCount * 1000.0 / stimDurMS];

        // Update the histograms
        startBinTrialMS -= kHistPorchMS;
        tBin = &trialHist[startBinTrialMS];
        long respType = stimDesc.locType * kNumRFLoc + stimDesc.dirType;
        for (long bin = 0; bin < stimDurMS + 2 * kHistPorchMS; bin++) {
            histData[respType][stimDesc.contrastIndex][bin] += *tBin++;
        }
        LLHistView *histView = hists[respType][stimDesc.contrastIndex];
        [histView setYUnit:1000.0 / ++histN[respType][stimDesc.contrastIndex]];
        [histView setTitle:[NSString stringWithFormat:@"%@ %@ %.0f%%", locStrings[stimDesc.locType],
                            dirStrings[stimDesc.dirType], blockStatus.contrasts[stimDesc.contrastIndex] * 100.0]];
        histView.needsDisplay = YES;
    }
    long minN = LONG_MAX;
    for (long locDir = 0; locDir < kNumRFLoc * kNumRFDir; locDir++) {
        for (long cIndex = 0; cIndex < blockStatus.numContrasts; cIndex++) {
            minN = MIN(minN, histN[locDir][cIndex]);
        }
    }
    respPlot.title = [NSString stringWithFormat:@"n >= %ld", minN];
    respPlot.needsDisplay = YES;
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
    respPlot.numPoints = blockStatus.numContrasts;
    [respPlot setXMin:0.0 xMax:blockStatus.numContrasts - 1];
    for (long resp = 0; resp < kNumResp; resp++) {
        [respData[resp] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
    }
    respPlot.needsDisplay = YES;

    // clear histograms
    for (long resp = 0; resp < kNumResp; resp++) {
        for (long cIndex = 0; cIndex < kMaxContrasts; cIndex++) {
            LLHistView *theHist = hists[resp][cIndex];
            theHist.hidden = cIndex >= blockStatus.numContrasts;
            if (!theHist.hidden) {
                histN[resp][cIndex] = 0;
                double *pBin = histData[resp][cIndex];
                for (long bin = 0; bin < kMaxHistDurMS; bin++) {
                    *pBin++ = 0;
                }
                [theHist setTitle:[NSString stringWithFormat:@"%@ %@ %.0f%%", locStrings[resp / 2],
                                    dirStrings[resp % 2], blockStatus.contrasts[cIndex] * 100.0]];
                [theHist setPlotBins:kPlotBinsDefault];
                theHist.needsDisplay = YES;
            }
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
    if (stimDesc.locType == kRFCenterLoc || stimDesc.locType == kRFPeriphLoc) {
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
    [eventData getBytes:&trial length:sizeof(TrialDesc)];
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

