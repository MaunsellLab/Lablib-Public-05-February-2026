//
// IDMBehaviorController.m
// IDPhys3
//
// Window with summary information about behavioral performance.
//
// Copyright 2006-2026 All rights reserved.
//

#define NoGlobals

#import "IDMBehaviorController.h"
#import <Lablib/LLBinomDist.h>
#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLRDK.h>

typedef NS_ENUM(unsigned int, RowType) {kIncRow, kDecRow, kNumRows};
typedef NS_ENUM(unsigned int, Outcome) {kCorrectTrial, kWrongTrial, kOtherTrial};

#define kMaxRT                  2500
#define kMaxTrialDurMS          30000
#define kNumCohPlots            (kNumChangeTypes + 1)
#define kPerfTickSpacingCohPC   10
#define kPlotBinsDefault        10
#define kPlotStepCohPC          2
#define kXTrialTickSpacingMS    500
#define kXRTTickSpacing         100

@interface IDMBehaviorController()

@end

@implementation IDMBehaviorController
{
    BlockStatus blockStatus;
    float blockData[kNumDirTypes][kNumRows];
    float correctData[kNumDirTypes][kNumRows];
    float doneData[kNumDirTypes][kNumRows];
    NSDictionary *fontAttr;
    long numDotsStepRTs;
    long numStepRTs;
    NSColor *plotColors[kNumChangeTypes][kNumDirTypes];
    long preStepMS;
    long reactTimeMS;
    LLPlotView *respCohPlot;
    NSMutableArray *respCohStep[kNumChangeTypes][kNumDirTypes];
    long responseTimeMS;
    double rtDotsDist[kMaxRT];
    double rtDotsEarlyDist[kMaxRT];
    double rtDist[kMaxRT];
    double rtEarlyDist[kMaxRT];
    long stepMS;
    long targetChosen;
    long targetDelayMS;
    TrialDesc trial;
    long trialCertify;
    
    IBOutlet LLHistView *rtHist;
    IBOutlet LLHistView *rtDotsHist;
    IBOutlet NSTableView  *nullTable;
    IBOutlet NSTableView  *prefTable;
}

- (instancetype)init;
{
    if ((self = [super initWithWindowNibName:@"IDMBehaviorController"]) != nil) {
        // Initialization in -windowDidLoad
    }
    return self;
}

- (void)initHist:(LLHistView *)hist dist:(double *)dist earlyDist:(double *)earlyDist titleStr:(NSString *)str;
{
    [hist setData:dist length:kMaxRT color:[NSColor colorWithDeviceRed:0.0 green:0.0 blue:1.0 alpha:0.6]];
    [hist setData:earlyDist length:kMaxRT color:[NSColor colorWithDeviceRed:1.0 green:0.0 blue:0.0 alpha:0.6]];
    [hist setPlotBins:kPlotBinsDefault];
    [hist setAutoBinWidth:YES];
    [hist setSumWhenBinning:YES];
    [hist setTitle:@"Reaction Times"];
    [hist setXAxisLabel:[NSString stringWithFormat:@"Reaction Time From %@ (ms)", str]];
}

- (int)numberOfRowsInTableView:(NSTableView *)tableView;
{
    return kNumRows;
}

- (int)precisionForCoh:(float)coherencePC;
{
    int precision = -log10(fabsf(coherencePC));
    return MAX(0, precision + 1);
}

- (void)resetPlot;
{
    for (ChangeType c = kDecChange; c < kNumChangeTypes; c++) {
        for (DirType dir = 0; dir < kNumDirTypes; dir++) {
            LLBinomDist *theDist;
            [respCohStep[c][dir] makeObjectsPerformSelector:NSSelectorFromString(@"clear")];
            theDist = respCohStep[c][dir][(long)(blockStatus.baseValues[c] / kPlotStepCohPC)];
            for (long count = 0; count < 500; count++) {    // performance at the base coherence set to 50%
                [theDist addValue:0];
                [theDist addValue:1];
            }
        }
    }
    respCohPlot.needsDisplay = YES;
}

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
{
    NSString *labels[kNumRows] = {@"Increments", @"Decrements"};
    NSString *string =  @"";

    long tableIndex = (tableView == prefTable) ? kPrefDir : kNullDir;
    switch (tableColumn.identifier.intValue) {
        case 0:     // labels
            string = labels[row];
            break;
        case 1:     // per block column
            string = [NSString stringWithFormat:@"%.0f", blockData[tableIndex][row]];
            break;
        case 2:     // done column
            string = [NSString stringWithFormat:@"%.0f", doneData[tableIndex][row]];
            break;
        case 3:     // % correct column
            if (doneData[tableIndex][row] > 0) {
                string = [NSString stringWithFormat:@"%.0f%%", correctData[tableIndex][row] /
                                                            doneData[tableIndex][row] * 100.0];
            }
            break;
        default:
            break;
    }
    return [[NSAttributedString alloc] initWithString:string attributes:fontAttr];
}

- (BOOL)tableView:(NSTableView *)tableView shouldSelectRow:(int)row;
{
    return NO;
}

- (void)updateHistLimits;
{
    if (responseTimeMS == 0) {           // wait until we're fully initialized
        return;
    }
    // Change the ticks and tick label spacing for the RT histogram
    long tickLabelSpacing;
    long xLimit = MIN(targetDelayMS + responseTimeMS, kMaxRT);
    if (xLimit == kMaxRT) {
        tickLabelSpacing = xLimit / kXRTTickSpacing;
    }
    else {
        long factors[] = {1, 2, 5};
        long index = 0;
        long base = 1;
        while ((responseTimeMS / kXRTTickSpacing) / (base * factors[index]) > 2) {
            index = (index + 1) % (sizeof(factors) / sizeof(long));
            if (index == 0) {
                base *= 10;
            }
        }
        tickLabelSpacing = base * factors[index];
    }
    [rtHist setDataLength:xLimit];
    [rtHist setDisplayXMin:-targetDelayMS xMax:xLimit - targetDelayMS];
    [rtHist setXTickSpacing:kXRTTickSpacing];
    [rtHist setXTickLabelSpacing:tickLabelSpacing];
    rtHist.needsDisplay = YES;
    // Change the ticks and tick label spacing for the RT histogram for full trial

    xLimit = MIN(preStepMS + stepMS + targetDelayMS + responseTimeMS, kMaxRT);
    tickLabelSpacing = 5;
//    if (xLimit == kMaxRT) {
//        tickLabelSpacing = xLimit / kXRTTickSpacing;
//    }
//    else {
//        long factors[] = {1, 2, 5};
//        long index = 0;
//        long base = 1;
//        while ((responseTimeMS / kXRTTickSpacing) / (base * factors[index]) > 5) {
//            index = (index + 1) % (sizeof(factors) / sizeof(long));
//            if (index == 0) {
//                base *= 10;
//            }
//        }
//        tickLabelSpacing = base * factors[index];
//    }

    [rtDotsHist setDataLength:xLimit];
    [rtDotsHist setDisplayXMin:0 xMax:xLimit];
    [rtDotsHist setXTickSpacing:kXRTTickSpacing];
    [rtDotsHist setXTickLabelSpacing:tickLabelSpacing];
    [rtDotsHist clearAllFills];
    [rtDotsHist fillXFrom:preStepMS to:preStepMS + stepMS
                                    color:[NSColor colorWithRed:0.9 green:0.9 blue:0.9 alpha:1.0]];
    rtDotsHist.needsDisplay = YES;
}

- (void) windowDidLoad;
{
    [super windowDidLoad];
    NSMutableParagraphStyle *para = [[NSMutableParagraphStyle alloc] init];
    [para setParagraphStyle:[NSParagraphStyle defaultParagraphStyle]];
    para.alignment = NSTextAlignmentRight;
    para.tailIndent = -12;
    NSMutableDictionary *attr = [[NSMutableDictionary alloc] init];
    attr[NSFontAttributeName] = [NSFont systemFontOfSize:[NSFont smallSystemFontSize]];
    attr[NSParagraphStyleAttributeName] = para;
    fontAttr = attr;
    plotColors[kDecChange][kPrefDir] = [NSColor colorWithCalibratedRed:0.75 green:0.00 blue:0.75 alpha:1.0]; // magenta
    plotColors[kDecChange][kNullDir] = [NSColor colorWithCalibratedRed:0.75 green:0.00 blue:0.75 alpha:0.5]; // magenta
    plotColors[kIncChange][kPrefDir] = [NSColor colorWithCalibratedRed:0.60 green:0.40 blue:0.20 alpha:1.0]; // reddish
    plotColors[kIncChange][kNullDir] = [NSColor colorWithCalibratedRed:0.60 green:0.40 blue:0.20 alpha:0.5]; // reddish

    // Initialize the reaction time re-step histogram
    [self initHist:rtHist dist:rtDist earlyDist:rtEarlyDist titleStr:@"Targets On"];
    [self initHist:rtDotsHist dist:rtDotsDist earlyDist:rtDotsEarlyDist titleStr:@"Dots On"];
    [self updateHistLimits];
    // Initialize the performance by coherence plot. Separate plots for the two drift directions.
    for (ChangeType cIndex = kDecChange; cIndex < kNumChangeTypes; cIndex++) {
        for (DirType dIndex = 0; dIndex < kNumDirTypes; dIndex++) {
            respCohStep[cIndex][dIndex] = [[NSMutableArray alloc] init];
            for (long coh = 0; coh < 100 / kPlotStepCohPC + 1; coh++) {
                [respCohStep[cIndex][dIndex] addObject:[[LLBinomDist alloc] init]];
            }
            [respCohPlot addPlot:respCohStep[cIndex][dIndex] plotColor:plotColors[cIndex][dIndex]];
        }
    }
    NSMutableArray *labelArray = [[NSMutableArray alloc] init];
    respCohPlot.xAxisTickSpacing = kPerfTickSpacingCohPC / kPlotStepCohPC;
    for (long step = 0; step <= 100 / kPlotStepCohPC; step += kPerfTickSpacingCohPC / kPlotStepCohPC) {
        long stepCohPC = step * kPlotStepCohPC;
        BOOL labeledTick = (stepCohPC % 20 == 0);
        [labelArray addObject:labeledTick ? [NSString stringWithFormat:@"%ld%%", stepCohPC] : @""];
    }
    [respCohPlot setXAxisTickLabels:labelArray];
    [respCohPlot setXAxisLabel:@"Coherence Endpoint"];
    [respCohPlot.scale setAutoAdjustYMax:NO];
    [respCohPlot setYMin:0.0 yMax:1.0];
    [respCohPlot setXMin:0.0 xMax:100 / kPlotStepCohPC];
    [respCohPlot setHighlightYRangeFrom:0.49 to:0.51];
    [self resetPlot];
}

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    static float lastBaseValue[kNumChangeTypes] = {-1.0, -1.0};

    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
    if (blockStatus.baseValues[kDecChange] != lastBaseValue[kDecChange] ||
        blockStatus.baseValues[kIncChange] != lastBaseValue[kIncChange]) {
        [self resetPlot];
    }
    lastBaseValue[kDecChange] = blockStatus.baseValues[kDecChange];
    lastBaseValue[kIncChange] = blockStatus.baseValues[kIncChange];
    // Reload the table
    for (long table = kPrefDir; table < kNumDirTypes; table++) {
        for (RowType row = 0; row < kNumRows; row++) {
            blockData[table][row] = 0;
        }
    }
    for (long cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {
        for (long dIndex = 0; dIndex < kNumDirTypes; dIndex++) {
            blockData[dIndex][kIncChange - cIndex] += blockStatus.repsPerBlock[dIndex][cIndex];
        }
    }
    [prefTable reloadData];
    [nullTable reloadData];
}

- (void)extendedEOT:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long arrayIndex;
    ExtendedEOTType eotCode;
    LLBinomDist *theDist;
 
    [eventData getBytes:&eotCode length:sizeof(long)];
    
    // Get reaction time for corrects, wrongs and broke (early response);
    if (eotCode == kMyEOTCorrect || eotCode == kMyEOTWrong ||
                                    eotCode == kMyEOTEarlyCorrect || eotCode == kMyEOTEarlyWrong) {
        long bin = reactTimeMS + targetDelayMS;
        if (bin >= 0 && bin < kMaxRT) {
            if (eotCode == kMyEOTEarlyCorrect || eotCode == kMyEOTEarlyWrong) {
                rtEarlyDist[bin]++;
            }
            else if (eotCode == kMyEOTCorrect || eotCode == kMyEOTWrong) {
                rtDist[bin]++;
            }
            rtHist.title = [NSString stringWithFormat:@"Reaction Times (n >= %ld)", ++numStepRTs];
            rtHist.needsDisplay = YES;
        }
        bin = reactTimeMS + preStepMS + stepMS + targetDelayMS;
        if (bin >= 0 && bin < kMaxRT) {
            if (eotCode == kMyEOTEarlyCorrect || eotCode == kMyEOTEarlyWrong) {
                rtDotsEarlyDist[bin]++;
            }
            else if (eotCode == kMyEOTCorrect || eotCode == kMyEOTWrong) {
                rtDotsDist[bin]++;
            }
            rtDotsHist.title = [NSString stringWithFormat:@"Reaction Times (n >= %ld)", ++numDotsStepRTs];
            rtDotsHist.needsDisplay = YES;
        }
    }
    if (trialCertify != 0 || trial.instructTrial || !(eotCode == kMyEOTCorrect || eotCode == kMyEOTWrong)) {
        return;
    }
    
    // Tally the result for hits or misses, and update the behavior plot
    theDist = respCohStep[trial.changeIndex][trial.driftDirIndex][(long)(trial.stepValue / kPlotStepCohPC)];
    [theDist addValue:(eotCode == kMyEOTCorrect) ? 1 : 0];
    // compute and display the minimum number of tests for tested points
    long minN = LONG_MAX;
    for (ChangeType c = kDecChange; c < kNumChangeTypes; c++) {
        for (DirType dir = kPrefDir; dir < kNumDirTypes; dir++) {
            if (blockStatus.repsPerBlock[dir][c] > 0) {
                for (long step = 0; step < blockStatus.numSteps[c]; step++) {
                    arrayIndex = blockStatus.stepValue[c][step] / kPlotStepCohPC;
                    minN = MIN(minN, ((LLBinomDist *)respCohStep[c][dir][arrayIndex]).n);
                }
            }
        }
    }
    LLPlotView *thePlot = respCohPlot;
    thePlot.title = [NSString stringWithFormat:@"n >= %ld (excluding instruction trials)", minN];
    thePlot.needsDisplay = YES;

    // Recompute the counts for the behavior table
    for (DirType dir = kPrefDir; dir < kNumDirTypes; dir++) {
        for (RowType row = kIncRow; row < kNumRows; row++) {
            doneData[dir][row] = correctData[dir][row] = 0;
        }
    }
    for (ChangeType cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {               // for inc and decs
        for (long step = 0; step < blockStatus.numSteps[cIndex]; step++) {          // for each step listed
            for (DirType dir = kPrefDir; dir < kNumDirTypes; dir++) {               // for each direction
                if (blockStatus.numRepsEachBlock[dir][cIndex][step] > 0) {          // if any reps...
                    arrayIndex = blockStatus.stepValue[cIndex][step] / kPlotStepCohPC;
                    theDist = respCohStep[cIndex][dir][arrayIndex];
                    // we invert because kNumChangeTypes is reversed from kIncCoh/kDecCoh
                    doneData[dir][kIncChange - cIndex] += theDist.n;
                    correctData[dir][kIncChange - cIndex] += theDist.sum;
                }
            }
        }
    }
}

- (void)preStepMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    static long lastPreStepMS = -1;
    
    [eventData getBytes:&preStepMS length:sizeof(long)];
    if (preStepMS != lastPreStepMS) {
        [self updateHistLimits];
        lastPreStepMS = preStepMS;
    }
}

- (void)reactMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long newReactMS;
    
    [eventData getBytes:&newReactMS length:sizeof(long)];
    if (responseTimeMS != newReactMS) {
        responseTimeMS = newReactMS;
        [self updateHistLimits];
    }
}

- (void)reactTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&reactTimeMS length:sizeof(long)];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    for (long bin = numStepRTs = numDotsStepRTs = 0; bin < kMaxRT; bin++) {
        rtDist[bin] = rtEarlyDist[bin] = 0.0;
        rtDotsDist[bin] = rtDotsEarlyDist[bin] = 0.0;
    }
    rtHist.needsDisplay = rtDotsHist.needsDisplay = YES;
    for (DirType dir = 0; dir < kNumDirTypes; dir++) {
        for (RowType row = kIncRow; row < kNumRows; row++) {
            doneData[dir][row] = correctData[dir][row] = 0;
        }
    }
    [self resetPlot];
}

- (void)stepMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    static long lastStepMS = -1;

    [eventData getBytes:&stepMS length:sizeof(long)];
    if (stepMS != lastStepMS) {
        [self updateHistLimits];
        lastStepMS = stepMS;
    }
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&trial length:sizeof(TrialDesc)];
    reactTimeMS = targetChosen = -1;
}

- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&trialCertify length:sizeof(long)];
}

- (void)targetChosen:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&targetChosen length:sizeof(long)];
}

- (void)targetDelayMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&targetDelayMS length:sizeof(long)];
    [self updateHistLimits];
}

@end
