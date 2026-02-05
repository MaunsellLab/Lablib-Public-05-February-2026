//
//  MSSignalController.m
//  MemorySaccade
//
//  Window with summary information about behavioral performance.
//
//  Copyright (c) 2013-2020 All rights reserved.
//

#define NoGlobals

#import "MSSignalController.h"

#define P_LOW   0.02425
#define P_HIGH  0.97575         // P_high = 1 - p_low

#define kMarginPix            10
//#define kPlotsPerRow        1 // kLocations
#define kPlotHeightPix      250
#define kPlotWidthPix        250

#define contentWidthPix        (kPlotWidthPix + 2 * kMarginPix)
//#define contentHeightPix    (2 * kPlotHeightPix + 3 * kMarginPix)
#define contentHeightPix    (1 * kPlotHeightPix + 3 * kMarginPix)

@implementation MSSignalController

- (void)checkParams;
{
    long index;
    double stimValue;
    NSString *string;
    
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
    for (index = 0; index < pCurrent->numPositions; index++) {
        if (pCurrent->polarDeg[index] != pLast->polarDeg[index]) {
            dirty = YES;
            pLast->polarDeg[index] = pCurrent->polarDeg[index];
        }
        if (pCurrent->azimuthDeg[index] != pLast->azimuthDeg[index]) {
            dirty = YES;
            pLast->azimuthDeg[index] = pCurrent->azimuthDeg[index];
        }
        if (pCurrent->elevationDeg[index] != pLast->elevationDeg[index]) {
            dirty = YES;
            pLast->elevationDeg[index] = pCurrent->elevationDeg[index];
        }
    }
    if (!dirty) {
        return;
    }
    [labelArray removeAllObjects];
    [xAxisLabelArray removeAllObjects];
    hitPlot[0].points = blockStatus.numPositions;
    for (index = 0; index < blockStatus.numPositions; index++) {
        if (index % 2) {
            [xAxisLabelArray addObject: @""];
        }
        else {
            stimValue = blockStatus.polarDeg[index];
            string = [NSString stringWithFormat:@"%.*f%@",
                      [LLTextUtil precisionForValue:stimValue significantDigits:2],
                      stimValue, @"\xC2\xB0"];
            [labelArray addObject:string];
            [xAxisLabelArray addObject:string];
        }
    }
    [hitPlot[0] setTitle:@"Behavioral Performance"];
    [self reset:[NSData data] eventTime:@0L];
}

//- (void)dealloc;
//{
//    [labelArray release];
//    [timeLabelArray release];
//    [xAxisLabelArray release];
//    [super dealloc];
//}

- (instancetype)init;
{
    long index, p, x, y;

    NSColor *outcomeColors[kOutcomePlots] = {
            [NSColor colorWithDeviceRed:0.0 green:0.6 blue:0.2 alpha:1.0],  // correct (green)
            [NSColor colorWithDeviceRed:0.8 green:0.1 blue:0.0 alpha:1.0],  // wrong/misdirected (red)
            [NSColor colorWithDeviceRed:0.6 green:0.3 blue:0.0 alpha:1.0],  // failed (brown)
            [NSColor blueColor]};                                            // broke trials
    
    if ((self = [super initWithWindowNibName:@"MSSignalController" defaults:[NSUserDefaults standardUserDefaults]]) == nil) {
        return self;
    }
    highlightedPlotIndex = highlightedPointIndex = -1;
    [self.window setTitle:NSLocalizedString(@"Behavioral Performance", @"Behavioral Performance")];
    [self.window setFrameAutosaveName:NSLocalizedString(@"MSSignalWindow", @"MSSignalWindow")];
    documentView = scrollView.documentView;
    labelArray = [[NSMutableArray alloc] init];
    timeLabelArray = [[NSMutableArray alloc] init];
    xAxisLabelArray = [[NSMutableArray alloc] init];
    highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];
    
    // Initialize the hit/FA by change value plot

    x = kMarginPix;
    y = kMarginPix;
    hitPlot[0] = [[LLPlotView alloc] initWithFrame:NSMakeRect(x, y, kPlotWidthPix, kPlotHeightPix)];
    for (p = 0; p < kOutcomePlots; p++) {
        hits[p] = [[NSMutableArray alloc] init];
        for (index = 0; index < kMaxPositions; index++) {
            [hits[p] addObject:[[LLBinomDist alloc] init]];
        }
        [hitPlot[0] addPlot:hits[p] plotColor:outcomeColors[p]];
//        [hits[p] release];
    }
    [hitPlot[0] setXAxisLabel:@"Polar Angle"];
    [hitPlot[0] setYAxisLabel:@"Fraction"];
    [hitPlot[0] setXAxisTickLabels:xAxisLabelArray];
    [hitPlot[0].scale setAutoAdjustYMax:NO];
    hitPlot[0].scale.height = 1;
    [hitPlot[0] setHighlightXRangeColor:highlightColor];
    [hitPlot[0] setPoints:kMaxPositions];
    [documentView addSubview:hitPlot[0]];
    
    [zoomButton.cell setBordered:NO];
    [zoomButton.cell setBezeled:YES];
    zoomButton.cell.font = [NSFont labelFontOfSize:10.0];
    documentView.frame = NSMakeRect(0, 0, contentWidthPix, contentHeightPix);
    [super setBaseMaxContentSize:NSMakeSize(contentWidthPix, contentHeightPix)];
    
    [self checkParams];
    [super windowDidLoad];
    
    return self;
}

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
    [self checkParams];
}

- (void)signalDetectResult:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&MSResult length:sizeof(long)];
}

- (void)incompleteCode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&incompleteCode length:sizeof(long)];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long outcome;
    
    for (outcome = 0; outcome < kOutcomePlots; outcome++) {
        [hits[outcome] makeObjectsPerformSelector:@selector(clear)];
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.window.contentView setNeedsDisplay:YES];
    });
}

- (void)taskSetting:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&taskSetting length:sizeof(TaskSetting)];
    [self checkParams];
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long taskMode;
    
    [eventData getBytes:&taskMode length:sizeof(long)];
    if (taskMode == kTaskIdle) {
        [hitPlot[0] setHighlightXRangeFrom:0 to:0];
    }
}

// Called by the trial event, which occurs at the start of each trial

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    if (highlightedPointIndex >= 0) {        // Clear any existing highlighting
        [hitPlot[0] setHighlightXRangeFrom:0 to:0];
        highlightedPointIndex = -1;
    }
    
    // Decide whether we need to do anything
    
    [eventData getBytes:&trial length:sizeof(TrialDesc)];
    
    // Highlight the appropriate performance time plot
    highlightedPlotIndex = trial.positionIndex;
    highlightedPointIndex = trial.positionIndex;
    [hitPlot[0] setHighlightXRangeFrom:highlightedPointIndex - 0.25 to:highlightedPointIndex + 0.25];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode;
    [eventData getBytes:&eotCode length:sizeof(long)];
    
    // No update of ignored
    if (eotCode == kEOTIgnored) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self->hitPlot[0] setNeedsDisplay:YES];
        });
        return;
    }
    
    // No update of H, FA, c, d' if redoing error
    if (trial.redoingError || trial.visuallyGuided) {
//        dispatch_async(dispatch_get_main_queue(), ^{
            [self->hitPlot[0] setNeedsDisplay:YES];
//        });
        return;
    }
    
    // For behavior as a function of orientation change, we need to convert the EOT code into an outcome

    switch (eotCode) {
        case kEOTCorrect:
            [hits[kCorrect][trial.positionIndex] addValue:1];
            [hits[kWrong][trial.positionIndex] addValue:0];
            [hits[kFailed][trial.positionIndex] addValue:0];
            [hits[kBroke][trial.positionIndex] addValue:0];
            break;
        case kEOTWrong:
            [hits[kCorrect][trial.positionIndex] addValue:0];
            [hits[kWrong][trial.positionIndex] addValue:1];
            [hits[kMiss][trial.positionIndex] addValue:0];
            [hits[kBroke][trial.positionIndex] addValue:0];
            break;
        case kEOTFailed:
            [hits[kHit][trial.positionIndex] addValue:0];
            [hits[kWrong][trial.positionIndex] addValue:0];
            [hits[kMiss][trial.positionIndex] addValue:1];
            [hits[kBroke][trial.positionIndex] addValue:0];
            break;
        case kEOTBroke:
            [hits[kBroke][trial.positionIndex] addValue:1];
            break;
        default:                                                // do nothing for ignores
            break;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [self->hitPlot[0] setTitle:@"Behavioral Performance"];
        [self->hitPlot[0] setNeedsDisplay:YES];
    });
}

@end
