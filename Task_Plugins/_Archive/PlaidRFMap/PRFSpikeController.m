//
// PRFSpikeController.m
// PlaidRFMap
//
// Window with summary information about spike rates.
//
// Copyright 2018-2025 All rights reserved.
//

#define NoGlobals

#import "PRFSpikeController.h"

#define kContentHeightPix   ((kPlotHeightPix + kMarginPix) * kRows + kMarginPix)
#define kContentWidthPix    ((kPlotHeightPix + kMarginPix) * kColumns + kMarginPix)
#define kHistHeightPix      kPlotHeightPix
#define kHistWidthPix       kPlotWidthPix
#define kMarginPix          10
#define kColumns            3
#define kPlotBinsDefault    20
#define kPlotHeightPix      250
#define kPlotWidthPix       250
#define kRows               2
#define kXTickSpacing       200

@implementation PRFSpikeController

- (void)changeHistTimeMS;
{
    long h, index, base, labelSpacing, histDurMS;
    long factors[] = {1, 2, 5};

    // Find the appropriate spacing for x axis labels

    histDurMS = MIN(prestimMS + stimDurMS + poststimMS, kMaxSpikeMS);
    if (histDurMS == 0) {                               // uninitialized?
        return;
    }
    index = 0;
    base = 1;
    while ((histDurMS / kXTickSpacing) / (base * factors[index]) > 2) {
        index = (index + 1) % (sizeof(factors) / sizeof(long));
        if (index == 0) {
            base *= 10;
        }
    }
    labelSpacing = base * factors[index];

    // Change the ticks and tick label spacing for each histogram

    for (h = 0; h < kHists; h++) {
        LLHistView *hist = self.histViews[h];
        [hist setDataLength:histDurMS];
        [hist setDisplayXMin:0 xMax:histDurMS];
        [hist setXAxisTickSpacing:kXTickSpacing];
        [hist setXAxisTickLabelSpacing:labelSpacing];
        [hist clearAllFills];
        [hist fillXFrom:prestimMS to:prestimMS + stimDurMS color:highlightColor];
        [hist setNeedsDisplay:YES];
    }
}

- (void)checkParams;
{
    long index;
    float c0, c1;
    LLHistView *h;

    if (blockStatus.contrasts != self.heatMaps.plotXPoints) {
        [self changeTickLabels];
        self.heatMaps.plotXPoints = self.heatMaps.plotYPoints = blockStatus.contrasts;
        self.heatMaps.xMaxValue = blockStatus.contrasts - 1;
        self.heatMaps.xMinValue = 0;
        self.ratePlots.points = blockStatus.contrasts;
        [self.ratePlots setXMin:0 xMax:blockStatus.contrasts - 1];

        for (index = 0; index < kHists; index++) {
            h = self.histViews[index];
            c0 = (index % 2) ? blockStatus.maxContrast * 100.0 : 0.0;
            c1 = (1 - index / 2) ? blockStatus.maxContrast * 100.0 : 0.0;
            h.title = [NSString stringWithFormat:@"%.0f%%, %.0f%%", c0, c1];
        }
        [self reset:[NSData data] eventTime:@0L];
    }
}

- (void)changeTickLabels;
{
    long index, c0;
    double stimValue;

    [self.contrastTickLabels removeAllObjects];
    for (index = 0; index < blockStatus.contrasts; index++) {
        if ((blockStatus.contrasts >= 6) && ((index % 2) == (blockStatus.contrasts % 2))) {
            [self.contrastTickLabels addObject:@""];
        }
        else {
            if (index == 0) {
                stimValue = 0.0;
            }
            else {
                for (c0 = 0, stimValue = blockStatus.maxContrast; c0 < blockStatus.contrasts - index - 1; c0++) {
                    stimValue *= blockStatus.contrastFraction;
                }
            }
            [self.contrastTickLabels addObject:[NSString stringWithFormat:@"%.0f%%", stimValue * 100.0]];
        }
    }
    [self.yContrastTickLabels removeAllObjects];
    for (index = 0; index < blockStatus.contrasts; index++) {
        [self.yContrastTickLabels addObject:self.contrastTickLabels[blockStatus.contrasts - 1 - index]];
    }
}

- (instancetype)init;
{
    return (self = [super initWithWindowNibName:@"PRFSpikeController" defaults:[NSUserDefaults standardUserDefaults]]);
}

- (void)mouseDown:(NSEvent *)theEvent;
{
}

- (LLHistView *)initializeHistogram:(LLViewScale *)scale data:(double *)data index:(long)index;
{
    LLHistView *h;

    h = [[LLHistView alloc] initWithFrame:NSMakeRect(kMarginPix + (kPlotWidthPix + kMarginPix) * (1 + (index % 2)),
        kMarginPix + (kPlotHeightPix + kMarginPix) * (index / 2), kHistWidthPix, kHistHeightPix) scaling:scale];
    [h setScale:scale];
    [h setData:data length:kMaxSpikeMS color:[NSColor colorWithDeviceRed:0.0 green:0.0 blue:1.0 alpha:1.0]];
    h.plotBins = kPlotBinsDefault;
    h.autoBinWidth = YES;
    h.sumWhenBinning = NO;               // divide down rate when binning histogram
    [h setDisplayXMin:0 xMax:1];
    [h hide:NO];
        h.xAxisLabel = (index < 2) ? @"Time (ms)" : @" ";
    [documentView addSubview:h];
    return h;
}

- (void) windowDidLoad;
{
    long h, c0, c1, index, line;
    LLViewScale *plotScaling;
    NSMutableArray *theArray;
    NSColor *grayColor = [NSColor colorWithCalibratedRed:0.7 green:0.7 blue:0.7 alpha:1.0];
    NSColor *greenColor = [NSColor colorWithCalibratedRed:0.0 green:0.7 blue:0.0 alpha:1.0];
    NSColor *brownColor = [NSColor colorWithCalibratedRed:0.6 green:0.4 blue:0.2 alpha:1.0];
    NSColor *plotColors[] = {greenColor, grayColor, brownColor};

    [super windowDidLoad];
    documentView = scrollView.documentView;
    documentView.frame = NSMakeRect(0, 0, kContentWidthPix, kContentHeightPix);
    [super setBaseMaxContentSize:NSMakeSize(kContentWidthPix, kContentHeightPix)];
    highlightColor = [NSColor colorWithDeviceRed:0.75 green:0.75 blue:0.75 alpha:1.0];

    // Initialize the histogram views

    self.histScaling = [[LLViewScale alloc] init];
    self.histScaling.autoAdjustYMin = NO;
    self.histViews = [[NSMutableArray alloc] init];
    for (h = 0; h < kHists; h++) {
        [self.histViews addObject:[self initializeHistogram:self.histScaling data:spikeHists[h] index:h]];
    }
    [self checkParams];
    [self changeHistTimeMS];

    // Initialize the spike rate plots

    plotScaling = [[LLViewScale alloc] init];
    self.contrastTickLabels = [[NSMutableArray alloc] init];
    self.yContrastTickLabels = [[NSMutableArray alloc] init];
    self.heatMaps = [[LLHeatMapView alloc] initWithFrame:NSMakeRect(kMarginPix,
                            kMarginPix + (kMarginPix + kPlotHeightPix), kPlotWidthPix, kPlotHeightPix)];
    self.heatMapRates = [[NSMutableArray alloc] init];
    for (c0 = 0; c0 < kMaxContrasts; c0++) {
        theArray = [[NSMutableArray alloc] init];
        for (c1 = 0; c1 < kMaxContrasts; c1++) {
            [theArray addObject:[[LLNormDist alloc] init]];
        }
        [self.heatMapRates addObject:theArray];
    }
    self.heatMaps.plotValues = self.heatMapRates;
    self.heatMaps.xTickLabels = self.contrastTickLabels;
    self.heatMaps.yTickLabels = self.yContrastTickLabels;
    self.heatMaps.xAxisLabel = @"Contrast 0";
    self.heatMaps.yAxisLabel = @"Contrast 1";
    [documentView addSubview:self.heatMaps];

    self.ratePlots = [[LLPlotView alloc] initWithFrame:NSMakeRect(kMarginPix, kMarginPix, kPlotWidthPix, kPlotHeightPix)
                                                                            scaling:plotScaling];
    self.xAxisLabels = [[NSMutableArray alloc] init];
    [self.ratePlots setXAxisTickLabels:self.contrastTickLabels];
    [self.ratePlots setXAxisLabel:@"Contrast"];
    for (line = 0; line < kNumLines; line++) {
        rates[line] = [[NSMutableArray alloc] init];
        for (index = 0; index < kMaxContrasts; index++) {
            [rates[line] addObject:[[LLNormDist alloc] init]];
        }
        [self.ratePlots addPlot:rates[line] plotColor:plotColors[line]];
    }
    [documentView addSubview:self.ratePlots];
    [self checkParams];
}

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
    [self checkParams];
}

- (void)prestimMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&prestimMS length:sizeof(long)];
    [self changeHistTimeMS];
}

- (void)poststimMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&poststimMS length:sizeof(long)];
    [self changeHistTimeMS];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long hist, spike, c0, line;
    LLHistView *h;

    self.heatMaps.scale.height = 10;                    // Reset scaling as well
    for (c0 = 0; c0 < kMaxContrasts; c0++ ) {
        [self.heatMapRates[c0] makeObjectsPerformSelector:@selector(clear)];
    }
    for (line = 0; line < kNumLines; line++) {
        [rates[line] makeObjectsPerformSelector:@selector(clear)];
    }
    self.ratePlots.scale.height = 10;    // Reset scaling as well

    for (hist = 0; hist < kHists; hist++) {
        spikeN[hist] = 0;
        h = self.histViews[hist];
        h.plotBins = kPlotBinsDefault;
        for (spike = 0; spike < kMaxSpikeMS; spike++) {
            spikeHists[hist][spike] = 0;
        }
    }
    [self.window.contentView setNeedsDisplay:YES];
}

- (void)spike:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    TimestampData spikeData;

    [eventData getBytes:&spikeData length:sizeof(TimestampData)];
    if (spikeData.channel == 0 && spikeData.time >= 0 && spikeData.time < kMaxSpikeMS) {
        trialSpikes[spikeData.time]++;
    }
}

- (void)stimDurationMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&stimDurMS length:sizeof(long)];
    [self changeHistTimeMS];
}

- (void)stimulusOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    stimOnTimeMS = [eventTime unsignedLongValue] - trialStartTimeAbs;
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long bin;

    [eventData getBytes:&trial length:sizeof(TrialDesc)];
    trialStartTimeAbs = eventTime.longValue;
    for (bin = 0; bin < kMaxSpikeMS; bin++) {
        trialSpikes[bin] = 0;
    }
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    BOOL dirty = NO;
    long c0, c1, eotCode, startBin, stopBin, countStartBin, countStopBin, spikeCount, bin, hBin, minN, line, histIndex;
    float meanRate, maxRate, minRate, spikeRate;
    NSArray *theArray;

// Update only for correct trials

    [eventData getBytes:&eotCode length:sizeof(long)];
    if (eotCode != kEOTCorrect || stimDurMS >= kMaxSpikeMS) {
        return;
    }

    // update the histograms
    c0 = trial.contrast0Index;
    c1 = trial.contrast1Index;
    if ((c0 == 0) && (c1 == blockStatus.contrasts - 1)) {
        histIndex = 0;
    }
    else if ((c0 == blockStatus.contrasts - 1) && (c1 == blockStatus.contrasts - 1)) {
        histIndex = 1;
    }
    else if ((c0 == 0) && (c1 == 0)) {
        histIndex = 2;
    }
    else if ((c0 == blockStatus.contrasts - 1) && (c1 == 0)) {
        histIndex = 3;
    }
    else {
        histIndex = -1;
    }
    startBin = MAX(0, stimOnTimeMS - prestimMS);
    countStartBin = stimOnTimeMS;
    countStopBin = stimOnTimeMS + stimDurMS;
    stopBin = MIN(kMaxSpikeMS, stimOnTimeMS + stimDurMS + poststimMS);
    for (bin = startBin, hBin = spikeCount = 0; bin < stopBin; bin++, hBin++) {
        if (histIndex >= 0) {
            spikeHists[histIndex][hBin] += trialSpikes[bin];
        }
        if (bin >= countStartBin && bin < countStopBin) {
            spikeCount += trialSpikes[bin];
        }
    }
    if (histIndex >= 0) {
        [self.histViews[histIndex] setYUnit:1000.0 / ++spikeN[histIndex]];
        [self.histViews[histIndex] setNeedsDisplay:YES];
    }

    // Update the spike rate plots

    spikeRate = spikeCount * 1000.0 / stimDurMS;
    if (trial.contrast1Index == 0) {                                // Stimulus 0 alone
        [rates[0][trial.contrast0Index] addValue:spikeRate];
        dirty = YES;
    }
    if (trial.contrast0Index == 0) {                                // Stimulus 1 alone
        [rates[2][trial.contrast1Index] addValue:spikeRate];
        dirty = YES;
    }
    if (trial.contrast0Index == trial.contrast1Index) {             // Stimuli 0 & 1 at same contrast
        [rates[1][trial.contrast1Index] addValue:spikeRate];
        dirty = YES;
    }
    if (dirty) {
        minN = LONG_MAX;
        for (line = 0; line < kNumLines; line++) {
            for (c0 = 0; c0 < blockStatus.contrasts; c0++)
                minN = MIN(minN, [rates[line][c0] n]);
        }
        [self.ratePlots setTitle:[NSString stringWithFormat:@"(n >= %ld)", minN]];
        [self.ratePlots setNeedsDisplay:YES];
    }

    // Update the heatmap

    [self.heatMapRates[trial.contrast0Index][blockStatus.contrasts - trial.contrast1Index - 1] addValue:spikeRate];
    minN = LONG_MAX;
    minRate = FLT_MAX;
    maxRate = FLT_MIN;
    for (c0 = 0; c0 < blockStatus.contrasts; c0++) {
        theArray = self.heatMapRates[c0];
        for (c1 = 0; c1 < blockStatus.contrasts; c1++) {
            minN = MIN(minN, [theArray[c1] n]);
            meanRate = [theArray[c1] mean];
            minRate = MIN(minRate, meanRate);
            maxRate = MAX(maxRate, meanRate);
        }
    }
    self.heatMaps.title = [NSString stringWithFormat:@"Rates %.1f-%.1f (n >= %ld)", minRate, maxRate, minN];
    [self.heatMaps setNeedsDisplay:YES];
}

@end
