//
// OMBehaviorController.m
// OptoMap
//
// Window with summary information about behavioral performance.
//
// Copyright 2006-2025 All rights reserved.
//

#define NoGlobals

#import "OM.h"
#import "OMBehaviorController.h"
#import "OMUtilities.h"
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLBinomDist.h>

#define kContentWidthPix    (kPlots * kPlotWidthPix + (kPlots + 1) * kMarginPix)
#define kHistHeightPix      150
#define kHistsPerRow        6
#define kHistWidthPix       ((kContentWidthPix - (kHistsPerRow + 1) * kMarginPix) / kHistsPerRow)
#define kMarginPix          10
#define kPlotBinsDefault    10
#define kPlotHeightPix      250
#define kPlots              3
#define kPlotWidthPix       300
#define kXTickSpacing       100

#define contentHeightPix    (kPlotHeightPix + kHistHeightPix * histRows + (histRows + 2) * kMarginPix)
#define displayedHists      (MIN(self->blockStatus.numStim, kMaxStimuli))
#define histRows            (ceil(displayedHists / (double)kHistsPerRow))

@interface OMBehaviorController()
@property long reactMS;
@end

@implementation OMBehaviorController

- (void)changeReactMS;
{
    long index, base, labelSpacing;
    long factors[] = {1, 2, 5};
 
// Find the appropriate spacing for x axis labels

    index = 0;
    base = 1;
    while ((self.reactMS / kXTickSpacing) / (base * factors[index]) > 2) {
        index = (index + 1) % (sizeof(factors) / sizeof(long));
        if (index == 0) {
            base *= 10;
        }
    }
    labelSpacing = base * factors[index];

    // Change the ticks and tick label spacing for each histogram
    long h;
    for (h = 0; h < kMaxStimuli; h++) {
        [self->hist[h] setDataLength:MIN(self.reactMS, kMaxRTMS)];
        [self->hist[h] setDisplayXMin:0 xMax:MAX(1, MIN(self.reactMS, kMaxRTMS))];
        hist[h].xTickSpacing = kXTickSpacing;
        hist[h].xTickLabelSpacing = labelSpacing;
        [self->hist[h] setNeedsDisplay:YES];
    }
}

- (void)checkParams;
{
}

- (instancetype)init;
{
    self = [super initWithWindowNibName:@"OMBehaviorController"];
    return self;
}

- (LLHistView *)initializeHistogram:(LLViewScale *)scale data:(double *)data;
{
    LLHistView *h;
    
    h = [[LLHistView alloc] initWithFrame:NSMakeRect(0, 0, kHistWidthPix, kHistHeightPix) scaling:scale];
    [h setData:data length:kMaxRTMS color:[NSColor colorWithDeviceRed:0.0 green:0.0 blue:1.0 alpha:0.6]];
    [h setPlotBins:kPlotBinsDefault];
    [h setAutoBinWidth:YES];
    [h setSumWhenBinning:YES];
    [h hide:YES];
    [documentView addSubview:h];
    return h;
}

- (void)makeLabels;        // make X labels for contrast and delays
{
}

- (void)makeTimeLabels;
{
    long index;
    
    [timeLabelArray removeAllObjects];
    for (index = 0; index < targetTimeIndices; index++) {
        if (index % 2) {
            [timeLabelArray addObject:@""];
        }
        else {
            [timeLabelArray addObject:[NSString stringWithFormat:@"%ld", index]];
        }
    }
}

- (void)positionPlots;                              // Position the plots and histograms
{
}

- (void) windowDidLoad;
{
    long index, p, h;

    [super windowDidLoad];
    documentView = scrollView.documentView;
    labelArray = [[NSMutableArray alloc] init];
    timeLabelArray = [[NSMutableArray alloc] init];
    xAxisContrastLabels = [[NSMutableArray alloc] init];
    [self makeLabels];

    // Initialize the reaction time plot

    reactTimes = [[NSMutableArray alloc] init];
    for (index = 0; index < kMaxStimuli; index++) {
        [reactTimes addObject:[[LLNormDist alloc] init]];
    }
    reactPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
    [reactPlot addPlot:reactTimes plotColor:nil];
    [reactPlot setXAxisTickLabels:xAxisContrastLabels];
    [documentView addSubview:reactPlot];

    // Initialize the detection plot.  We set the color for kEOTFail to clear, because we don't
    // want to see those values.  They simply mirror to the correct data

    perfPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
    for (p = 0; p < kEOTs; p++) {
        performance[p] = [[NSMutableArray alloc] init];
        for (index = 0; index < kMaxStimuli; index++) {
            [performance[p] addObject:[[LLBinomDist alloc] init]];
        }        
        [perfPlot addPlot:performance[p] plotColor:[LLStandardDataEvents eotColor:p]];
    }
    [perfPlot setXAxisTickLabels:xAxisContrastLabels];
    [perfPlot.scale setAutoAdjustYMax:NO];
    perfPlot.scale.height = 1;
    [documentView addSubview:perfPlot];

// Initialize the reaction time histogram views
    
    histScaling = [[LLViewScale alloc] init];
    for (h = 0; h < kMaxStimuli; h++) {
        hist[h] = [self initializeHistogram:histScaling data:rtDist[h]];
    }
    changeHighlightIndex = -1;

    [zoomButton.cell setBordered:NO];
    [zoomButton.cell setBezeled:YES];
    zoomButton.cell.font = [NSFont labelFontOfSize:10.0];

// Work down from the default window max size to a default content max size, which 
// we will use as a reference for setting window max size when the view scaling is changed.

    [self checkParams];
    [self changeReactMS];
}

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
    [self checkParams];
}

// Time of the response on a given trial

- (void)reactTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&reactTimeMS length:sizeof(reactTimeMS)];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long index, p, bin;
        
    [reactTimes makeObjectsPerformSelector:@selector(clear)];
    for (p = 0; p < kEOTs; p++) {
        [performance[p] makeObjectsPerformSelector:@selector(clear)];
    }
    for (index = 0; index < kMaxStimuli; index++) {
        for (bin = 0; bin < kMaxRTMS; bin++) {
            rtDist[index][bin] = 0;
        }
    }
    reactPlot.scale.height = 100;                    // Reset scaling as well
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.window.contentView setNeedsDisplay:YES];
    });
}

// Response time limit

- (void)reactMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long newReactMS;
    
    [eventData getBytes:&newReactMS length:sizeof(long)];
    if (self.reactMS != newReactMS) {
        self.reactMS = newReactMS;
        [self changeReactMS];
    }
}

- (void)stimulusOnTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    stimStartTimeMS = eventTime.unsignedLongValue;
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long taskMode;
    
    [eventData getBytes:&taskMode length:sizeof(taskMode)];
    if (taskMode == kTaskIdle) {
        if (changeHighlightIndex >= 0) {
            [hist[changeHighlightIndex] setHighlightHist:NO];
            changeHighlightIndex = -1;
        }
        [reactPlot setHighlightXRangeFrom:0 to:0];
        [perfPlot setHighlightXRangeFrom:0 to:0];
    }
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{    
    [eventData getBytes:&trial length:sizeof(trial)];
    stimStartTimeMS = 0;
    
// Highlight the appropriate histogram
    
    if (changeHighlightIndex >= 0) {
        [hist[changeHighlightIndex] setHighlightHist:NO];
    }
    if (changeHighlightIndex >= 0) {
        [hist[changeHighlightIndex] setHighlightHist:YES];
    }
    [reactPlot setHighlightXRangeFrom:changeHighlightIndex - 0.25 to:changeHighlightIndex + 0.25];
    [perfPlot setHighlightXRangeFrom:changeHighlightIndex - 0.25 to:changeHighlightIndex + 0.25];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
}

@end
