//
//  MSSpikeController.m
//  MemorySaccade
//
//  Window with summary information about behavioral performance.
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#define NoGlobals

#import "MS.h"
#import "MSSpikeController.h"

#define kSpikeCountPeriodMS    150
#define kSpikeCountDelayMS    50
#define kHistsPerRow        4
#define kHistHeightPix        150
#define kHistWidthPix        ((kContentWidthPix - (kHistsPerRow + 1) * kMarginPix) / kHistsPerRow)
#define kMarginPix            10
#define kPlotBinsDefault    10
#define kPlotHeightPix        250
#define kPlots                3
#define kPlotWidthPix        250
#define kContentWidthPix        (kPlots * kPlotWidthPix + (kPlots + 1) * kMarginPix)
#define    kXTickSpacing        100

//#define contentWidthPix        (kHistsPerRow  * kHistWidthPix + (kHistsPerRow + 1) * kMarginPix)
#define displayedHists        self->blockStatus.numPositions
#define contentHeightPix    (kPlotHeightPix + kHistHeightPix * histRows + (histRows + 2) * kMarginPix)
#define histRows            (ceil(displayedHists / (double)kHistsPerRow))

@implementation MSSpikeController


- (void)changeHistTimeMS;
{
    long h, index, base, labelSpacing, histDurMS;
    LLHistView *hist;
    long factors[] = {1, 2, 5};
 
// Find the appropriate spacing for x axis labels

    histDurMS = MIN(interstimDurMS + stimDurMS + interstimDurMS, kMaxSpikeMS);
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

    for (h = 0; h < kMaxPositions; h++) {
        hist = histViews[h];
        [hist setDataLength:MIN(histDurMS, kMaxSpikeMS)];
        [hist setDisplayXMin:0 xMax:MIN(histDurMS, kMaxSpikeMS)];
        [hist setXAxisTickSpacing:kXTickSpacing];
        [hist setXAxisTickLabelSpacing:labelSpacing];
        [hist clearAllFills]; 
        [hist fillXFrom:interstimDurMS to:(interstimDurMS + stimDurMS) 
                color:[NSColor colorWithCalibratedRed:0.75 green:0.75 blue:0.75 alpha:1.0]];
        dispatch_async(dispatch_get_main_queue(), ^{
            [hist setNeedsDisplay:YES];
        });
    }
}

- (void)checkParams;
{
    long spikeIndex;
    BlockStatus *pCurrent, *pLast;
    BOOL dirty = NO;
    
    pCurrent = &blockStatus;
    pLast = &lastBlockStatus;
    
    if (pCurrent->numPositions == 0) {                                // not initialized yet
        return;
    }
    if (pCurrent->numPositions != pLast->numPositions) {
        dirty = YES;
        pLast->numPositions = pCurrent->numPositions;
    }
    for (spikeIndex = 0; spikeIndex < pCurrent->numPositions; spikeIndex++) {
        if (pCurrent->polarDeg[spikeIndex] != pLast->polarDeg[spikeIndex]) {
            dirty = YES;
            pLast->polarDeg[spikeIndex] = pCurrent->polarDeg[spikeIndex];
        }
        if (pCurrent->azimuthDeg[spikeIndex] != pLast->azimuthDeg[spikeIndex]) {
            dirty = YES;
            pLast->azimuthDeg[spikeIndex] = pCurrent->azimuthDeg[spikeIndex];
        }
        if (pCurrent->elevationDeg[spikeIndex] != pLast->elevationDeg[spikeIndex]) {
            dirty = YES;
            pLast->elevationDeg[spikeIndex] = pCurrent->elevationDeg[spikeIndex];
        }
    }
    if (!dirty) {
        return;
    }
    [self makeLabels];
    ratePlot.points = pCurrent->numPositions;
    [ratePlot setXAxisLabel:@"Polar Angle (deg)"];
    [self positionPlots];


// If settings have changed (number of stimulus levels, type of stim, etc.  we reset and redraw

    //[self reset:[NSData data] eventTime:[NSNumber numberWithLong:0L]];
    [self reset:[NSData data] eventTime:@0L];
}

- (void)dataParam:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    DataParam *pParam = (DataParam *)eventData.bytes;
    
    if (strcmp((char *)&pParam->dataName, "spike0") == 0) {
        spikePeriodMS = pParam->timing;
    }
}

//- (void)dealloc {
//
//    [histViews release];
//    [labelArray release];
//    [xAxisLabelArray release];
//    [trialSpikes release];
//    [super dealloc];
//}

- (instancetype) init;
{
    if ((self = [super initWithWindowNibName:@"MSSpikeController" defaults:[NSUserDefaults standardUserDefaults]]) != nil) {
        spikePeriodMS = 1.0;
    }
    return self;
}

- (LLHistView *)initializeHistogram:(LLViewScale *)scale data0:(double *)data0 data1:(double *)data1;
{
    LLHistView *h;
    
    h = [[LLHistView alloc] initWithFrame:NSMakeRect(0, 0, kHistWidthPix, kHistHeightPix) scaling:scale];
    [h setScale:scale];
    [h setData:data0 length:kMaxSpikeMS color:[NSColor colorWithDeviceRed:0.0 green:0.7 blue:0.0 alpha:0.6]];
    [h setData:data1 length:kMaxSpikeMS color:[NSColor colorWithDeviceRed:0.6 green:0.4 blue:0.2 alpha:0.6]];
    [h setPlotBins:kPlotBinsDefault];
    [h setAutoBinWidth:NO];
    [h setSumWhenBinning:NO];
    [h hide:YES];
    [documentView addSubview:h];
    return h;
}

- (void)makeLabels;
{
    long index, levels;
    double stimValue;
    NSString *string;
    
    levels = blockStatus.numPositions;
    [labelArray removeAllObjects];
    [xAxisLabelArray removeAllObjects];
    for (index = 0; index < levels; index++) {
        stimValue = blockStatus.polarDeg[index];
        string = [NSString stringWithFormat:@"%.*f",  
                    [LLTextUtil precisionForValue:stimValue significantDigits:2], 
                    stimValue];
        [labelArray addObject:string];
        if ((levels >= 6) && ((index % 2) == (levels % 2))) {
            [xAxisLabelArray addObject:@""];
        }
        else {
            [xAxisLabelArray addObject:string];
        }
    }
}

- (void)mouseDown:(NSEvent *)theEvent;
{
    [histViews makeObjectsPerformSelector:@selector(mouseDown:) withObject:theEvent];
    [ratePlot mouseDown:theEvent];
}

- (void)positionPlots;
{
    dispatch_async(dispatch_get_main_queue(), ^{
        long level, row, column;
        LLHistView *hist;

    // Position the plots

        [self->ratePlot setFrameOrigin:NSMakePoint(kMarginPix,
                        histRows * (kHistHeightPix + kMarginPix) + kMarginPix)];

    // Position and hide/show the individual histograms

        for (level = column = 0; level < kMaxPositions; level++) {
            hist = self->histViews[level];
            if (level < displayedHists) {
                row = level / kHistsPerRow;
                column = (level % kHistsPerRow);
                [hist setFrameOrigin:NSMakePoint(kMarginPix + column * (kHistWidthPix + kMarginPix),
                        kMarginPix + (histRows - row - 1) * (kHistHeightPix + kMarginPix))];
                [hist setTitle:[NSString stringWithFormat: @"%@ %@ deg",
                                @"Dir. Change ", self->labelArray[level]]];
                if (row == histRows - 1) {
                    [hist setXAxisLabel:@"time (ms)"];
                }
                [hist hide:NO];
                [hist setNeedsDisplay:YES];
            }
            else {
                [hist setFrameOrigin:NSMakePoint(-(kMarginPix + column * (kHistWidthPix + kMarginPix)),
                        kMarginPix + (histRows - 1) * (kHistHeightPix + kMarginPix))];
                [hist hide:YES];
            }
        }

    // Set the window to the correct size for the new number of rows and columns, forcing a
    // re-draw of all the exposed histograms.

        self->documentView.frame = NSMakeRect(0, 0, kContentWidthPix, contentHeightPix);
        [super setBaseMaxContentSize:NSMakeSize(kContentWidthPix, contentHeightPix)];
    });
}

- (void) windowDidLoad {

    long index, h;
//    NSColor *redColor = [NSColor colorWithCalibratedRed:1.0 green:0.0 blue:0.0 alpha:1.0];
//    NSColor *blueColor = [NSColor colorWithCalibratedRed:0.0 green:0.0 blue:1.0 alpha:1.0];
//    NSColor *grayColor = [NSColor colorWithCalibratedRed:0.7 green:0.7 blue:0.7 alpha:1.0];
    NSColor *greenColor = [NSColor colorWithCalibratedRed:0.0 green:0.7 blue:0.0 alpha:1.0];
//    NSColor *brownColor = [NSColor colorWithCalibratedRed:0.6 green:0.4 blue:0.2 alpha:1.0];
//    NSColor *plotColors = {greenColor, brownColor, grayColor};
    
    [super windowDidLoad];
    histViews = [[NSMutableArray alloc] init];
    labelArray = [[NSMutableArray alloc] init];
    xAxisLabelArray = [[NSMutableArray alloc] init];
    trialSpikes = [[NSMutableData alloc] init];
    documentView = scrollView.documentView;
    [self makeLabels];

    highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];

// Initialize the spike rate plot

    ratePlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
    [ratePlot setXAxisLabel:@"Direction Change (deg)"];
    [ratePlot setXAxisTickLabels:xAxisLabelArray];
    [ratePlot setHighlightXRangeColor:highlightColor];
    [ratePlot setYAxisLabel:@"Spike per second"];
    [documentView addSubview:ratePlot];
    rates = [[NSMutableArray alloc] init];
    for (index = 0; index < kMaxPositions; index++) {
        [rates addObject:[[LLNormDist alloc] init]];
        [ratePlot addPlot:rates plotColor:greenColor];
    }
    
// Initialize the histogram views
    
    histScaling = [[LLViewScale alloc] init];
    for (h = 0; h < kMaxPositions; h++) {
        [histViews addObject:[self initializeHistogram:histScaling data0:&spikeHists[0][h] data1:&spikeHists[1][h]]];
    }
    [self checkParams];
    [self changeHistTimeMS];
}

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
    [self checkParams];
}

- (void)interstimMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&interstimDurMS length:sizeof(long)];
    [self changeHistTimeMS];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long index, bin;
        
    [rates makeObjectsPerformSelector:@selector(clear)];
    for (index = 0; index < kMaxPositions; index++) {
        spikeHistsN[index] = 0;
        for (bin = 0; bin < kMaxSpikeMS; bin++) {
            spikeHists[index][bin] = 0;
        }
    }
    ratePlot.scale.height = 10;                    // Reset scaling as well
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.window.contentView setNeedsDisplay:YES];
    });
}

- (void)spike:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [trialSpikes appendData:eventData];
}


- (void)stimDurationMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&stimDurMS length:sizeof(long)];
    [self changeHistTimeMS];
}


//
//- (void)stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
//{
//    StimDesc stimDesc;
//    
//    [eventData getBytes:&stimDesc length:sizeof(StimDesc)];
//}


- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    [eventData getBytes:&trial length:sizeof(TrialDesc)];
    trialStartTime = eventTime.unsignedLongValue;
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
//    long spikes;
    //long eotCode, startTime, loc, dirChangeIndex, updateIndex;
    //long spike, spikes, spikeCount, bin, histDurMS, level, minN;
    //long referenceStartTime, referenceBin, referenceSpikeCount;
    //short *pSpike;
    //LLHistView *hist;
    
// Update only for correct trials
// Think about if there is any reason to update for other trials.
// Maybe separate superimposed histograms for failed trials

    //[eventData getBytes:&eotCode];
    //[eventData getBytes:&eotCode length:sizeof(long)];
//    if ((eotCode != kEOTCorrect) && (eotCode != kEOTFailed)) {
//        return;
//    }
//
//    spikes = [trialSpikes length] / sizeof(short);
    
    return;
    
    
    
//    
//    histDurMS = MIN(interstimDurMS + stimDurMS + interstimDurMS, kMaxSpikeMS);
//    spikes = [trialSpikes length] / sizeof(short);
//
//
////    update spikes for target
//    updateIndex = (eotCode / 2);    // either correct or failed trials
//
//    dirChangeIndex = trial.sampleOriIndex;
 //   startTime = 0;  //************
//    
//    referenceStartTime = referenceOnTimeMS - trialStartTime;
//    referenceSpikeCount = 0;
//    for (spike = spikeCount = 0, pSpike = (short *)[trialSpikes bytes]; spike < spikes; spike++, pSpike++) {
//        bin = *pSpike * spikePeriodMS - startTime;
//        referenceBin = *pSpike * spikePeriodMS - referenceStartTime;
        
//        if (bin >= 0 && bin < histDurMS) {
//            spikeHists[updateIndex][dirChangeIndex][bin]++;
//        }
        
//        bin -= interstimDurMS;                    // get rid of preresponse offset
//        if (bin >= kSpikeCountDelayMS && bin < kSpikeCountDelayMS + kSpikeCountPeriodMS) {
//            spikeCount++;
//        }
        
//        if (referenceBin >= kSpikeCountDelayMS && referenceBin < kSpikeCountDelayMS + kSpikeCountPeriodMS) {
//           referenceSpikeCount++;
//        }
//    }
//    hist = [histViews objectAtIndex:dirChangeIndex];
//    [hist setYUnit:(1000.0 / ++spikeHistsN[updateIndex][dirChangeIndex]) index:updateIndex];
//    [hist setNeedsDisplay:YES];
//    [[rates[updateIndex] objectAtIndex:dirChangeIndex]
//                            addValue:(spikeCount * 1000.0 / kSpikeCountPeriodMS)];

//    for (level = 0; level < blockStatus.numOri; level++) {
//        [[rates[2] objectAtIndex:level]
//                            addValue:(referenceSpikeCount * 1000.0 / kSpikeCountPeriodMS)];
//    }


//    for (loc = 0, minN = LONG_MAX; loc < kLocations; loc++) {
//        for (level = 0; level < blockStatus.numOri; level++) {
//            minN = MIN(minN, [[rates[loc] objectAtIndex:level] n]);
//        }
//    }
//    [ratePlot setTitle:[NSString stringWithFormat:@"Average Firing Rate (n >= %ld)", minN]];
//    [ratePlot setNeedsDisplay:YES];
}


@end
