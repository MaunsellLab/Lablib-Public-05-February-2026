//
// IDMSummaryController.m
//
// Window with summary information trial events.
//
// Copyright 2006-2026. All rights reserved.

#define NoGlobals

#import "IDMSummaryController.h"
#import "IDM.h"
#import "IDMUtilities.h"
#import <Lablib/LLBinomDist.h>
#import <Lablib/LLRDK.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLSettingsController.h>
#import <Lablib/LLTextUtil.h>

enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};
enum {kBlankRow0 = kMaxNumEOTDisplayed, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow, kTableRows};
typedef NS_ENUM (long, TrialTableRow) {kThisLastRow = 0, kTrialCountRow, kStepSignRow, kDriftDirRow, kBlockCountRow,
    kRemainingRow, kRTRow, kCorrectWrongRow, kTrialTableRows};

#define kIDMSummaryWindowBrokeKey       @"IDMSummaryWindowBroke"
#define kIDMSummaryWindowComputerKey    @"IDMSummaryWindowComputer"
#define kIDMSummaryWindowCorrectKey     @"IDMSummaryWindowCorrect"
#define kIDMSummaryWindowDateKey        @"IDMSummaryWindowDate"
#define kIDMSummaryWindowEarlyCKey      @"IDMSummaryWindowEarlyC"
#define kIDMSummaryWindowEarlyWKey      @"IDMSummaryWindowEarlyW"
#define kIDMSummaryWindowIgnoredKey     @"IDMSummaryWindowIgnored"
#define kIDMSummaryWindowTotalKey       @"IDMSummaryWindowTotal"
#define kIDMSummaryWindowWrongKey       @"IDMSummaryWindowWrong"

//float RFBias;

@interface IDMSummaryController()
{
}

@property BlockStatus blockStatus;
@property long lastEOTCode;
@property long reactTimeMS;
@property float rewardMS;
@property float RFBias;
@property TrialDesc trial;

@end

@implementation IDMSummaryController

    LLBinomDist *outcomeEarly;
    LLBinomDist *outcomeValid;

- (id)initWithTask:(LLTaskPlugIn *)theTask;
{
    if ((self = [super initWithTask:theTask]) != nil) {
        outcomeEarly = [[LLBinomDist alloc] init];
        outcomeValid = [[LLBinomDist alloc] init];
        self.countsKeys = [NSArray arrayWithObjects:
                    kIDMSummaryWindowBrokeKey, kIDMSummaryWindowCorrectKey, kIDMSummaryWindowEarlyCKey,
                    kIDMSummaryWindowEarlyWKey, kIDMSummaryWindowIgnoredKey, kIDMSummaryWindowWrongKey,
                    kIDMSummaryWindowTotalKey, kIDMSummaryWindowComputerKey, nil];
        self.countsValues = [NSArray arrayWithObjects:
                    [NSValue valueWithPointer:&dayEOTs[kMyEOTBroke]],
                    [NSValue valueWithPointer:&dayEOTs[kMyEOTCorrect]],
                    [NSValue valueWithPointer:&dayEOTs[kMyEOTEarlyCorrect]],
                    [NSValue valueWithPointer:&dayEOTs[kMyEOTEarlyWrong]],
                    [NSValue valueWithPointer:&dayEOTs[kMyEOTIgnored]],
                    [NSValue valueWithPointer:&dayEOTs[kMyEOTWrong]],
                    [NSValue valueWithPointer:&dayEOTTotal],
                    [NSValue valueWithPointer:&dayComputer], nil];
        [self readDayCounts];
        [self window];
    }
    return self;
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent {

    NSMutableParagraphStyle *para; 
    NSMutableDictionary *attr;
    
        para = [[NSMutableParagraphStyle alloc] init];
        [para setParagraphStyle:[NSParagraphStyle defaultParagraphStyle]];
        para.alignment = align;
        para.tailIndent = indent;
        
        attr = [[NSMutableDictionary alloc] init];
        attr[NSFontAttributeName] = font;
        attr[NSParagraphStyleAttributeName] = para;
        return attr;
}

- (int)numberOfRowsInTableView:(NSTableView *)tableView;
{
    return (tableView == trialTable) ? kTrialTableRows : kTableRows;
}

// Return an NSAttributedString for a cell in the percent performance table
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    NSString *myEOTNames[kMaxNumEOTDisplayed] = {@"Correct", @"Wrong", @"Early (C)", @"Early (W)", @"Broke",
        @"Ignored"};
 
    if (row == kBlankRow0 || row == kBlankRow1) {        // the blank rows
        return @" ";
    }
    NSString *string;
    NSDictionary *attr = fontAttr;
    long column = tableColumn.identifier.intValue;
    switch (column) {
        case kColorColumn:
            string = NSLocalizedString(@" ", @"Blank String");
            break;
        case kEOTColumn:
            attr = labelFontAttr;
            switch (row) {
                case kTotalRow:
                    string = NSLocalizedString(@"Total:", @"Total");
                    break;
                case kRewardsRow:
                    string = NSLocalizedString(@"Rewards:", @"Rewards");
                    break;
                case kComputerRow:                    // row for computer failures
                    string = NSLocalizedString(@"Computer:", @"Computer");
                    break;
                default:
                    string = myEOTNames[kMaxNumEOTDisplayed - row - 1];
                    break;
            }
            break;
        case kDayColumn:
            if (row == kTotalRow) {
                string = [NSString stringWithFormat:@"%ld", dayEOTTotal];
            }
            else if (row == kRewardsRow) {
                string = [NSString stringWithFormat:@"%ld", dayEOTs[kMyEOTCorrect]];
            }
            else if (dayEOTTotal == 0) {
                string = @"0%";
            }
            else if (row == kComputerRow) {        // row reserved for computer failures
               string = [NSString stringWithFormat:@"%ld", dayComputer];
            }
            else {
               string = [NSString stringWithFormat:@"%ld%%",
                         (long)round(dayEOTs[kMaxNumEOTDisplayed - row - 1] * 100.0 / dayEOTTotal)];
            }
            break;
       case kRecentColumn:
            if (row == kTotalRow) {
                string = [NSString stringWithFormat:@"%ld", recentEOTTotal];
            }
            else if (row == kRewardsRow) {
                string = [NSString stringWithFormat:@"%ld", recentEOTs[kEOTCorrect]];
            }
            else if (recentEOTTotal == 0) {
                string = @"0%";
            }
            else if (row == kComputerRow) {        // row reserved for computer failures
               string = [NSString stringWithFormat:@"%ld", recentComputer];
            }
            else {
                    string = [NSString stringWithFormat:@"%ld%%",
                              (long)round(recentEOTs[kMaxNumEOTDisplayed - row - 1] * 100.0 / recentEOTTotal)];
            }
            break;
        default:
            string = NSLocalizedString(@"???", @"Unknown String");
            break;
    }
    return [[NSAttributedString alloc] initWithString:string attributes:attr];
}

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
{
    if (tableView == percentTable) {
        return [self percentTableColumn:tableColumn row:row];
    }
    else if (tableView == trialTable) {
        return [self trialTableColumn:tableColumn row:row];
    }
    else {
        return @"";
    }
}

- (BOOL)tableView:(NSTableView *)tableView shouldSelectRow:(int)row;
{
    return NO;
}

- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn
               row:(int)rowIndex;
{
    if (tableView != percentTable) {
        return;
    }
    [cell setDrawsBackground:YES];
    if ((tableColumn.identifier.intValue == kColorColumn) && (rowIndex < kMaxNumEOTDisplayed)) {
        [cell setBackgroundColor:self.colorOrder[kMaxNumEOTDisplayed - rowIndex - 1]];
    }
    else if (!newTrial && (self.lastEOTCode == rowIndex) && (rowIndex < kMaxNumEOTDisplayed)) {
            [cell setBackgroundColor:[NSColor selectedControlColor]];
    }
    else {
        [cell setBackgroundColor:[NSColor whiteColor]];
    }
}

// Table at the bottom of the display showing how many trials have been completed
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    long stimDone, stimPerBlock, numChanges, numDirs;
    NSAttributedString *cellContents;
    NSString *string;
    BlockStatus *pBS = &_blockStatus;
    NSString *upDownArrows[] = {@"\u2193", @"\u2191"};                                  // S, N
    NSString *arrowChangeString[] = {@"\u2798", @"\u279a", @"\u2799"};                  // SE, NE, E

    static BOOL initialized = NO;
    
    initialized = (initialized | newTrial);
    if (tableColumn.identifier.intValue != 0) {                         // do nothing if data buffers are empty
        return @"";
    }
    NSString *changeString = (self.trial.changeIndex == kDecChange) ? @"Decrement" : @"Increment";
    string = @" ";
    switch ((TrialTableRow)row) {
        case kThisLastRow:
            if (initialized) {
                long stepValue;
                long cohArrowIndex = self.trial.changeIndex;
                if (self.trial.instructTrial) {
                    stepValue = (_trial.changeIndex == kDecChange) ? 0.0 : 100;
                }
                else {
                    stepValue = pBS->stepValue[self.trial.changeIndex][self.trial.stepIndex];
                }
                string = [NSString stringWithFormat:@"%s Trial %@ %@ %ld%% %@ %ld%%", newTrial ? "This" : "Last",
                          (self.trial.driftDirIndex == kPrefDir) ? @"Preferred" : @"Null",
                          (self.trial.changeIndex == kDecChange) ? @"Decrement" : @"Increment",
                          _trial.baseValue, arrowChangeString[cohArrowIndex], stepValue];
            }
            break;
        case kTrialCountRow:
            if (self.trial.instructTrial) {
                string = [NSString stringWithFormat:@"%@ Instruction Trial", changeString];
            }
            else {
                string = [NSString stringWithFormat:@"%@ Trial %ld of %ld", changeString,
                          pBS->repsDoneThisBlock[pBS->driftDirType][pBS->changeType] + 1,
                          pBS->repsPerBlock[pBS->driftDirType][pBS->changeType]];
            }
            break;
        case kStepSignRow:
            numChanges = (long)(pBS->repsPerBlock[pBS->driftDirType][kDecChange] > 0) +
                (long)(pBS->repsPerBlock[pBS->driftDirType][kIncChange] > 0);
            string = [NSString stringWithFormat:@"Coherence Step Sign %ld of %ld %@", pBS->changesDone + 1,
                      numChanges, upDownArrows[self.trial.changeIndex]];
            break;
        case kDriftDirRow:
            numDirs = (long)(pBS->repsPerBlock[kPrefDir][kDecChange] + pBS->repsPerBlock[kPrefDir][kIncChange] > 0) +
                (long)(pBS->repsPerBlock[kNullDir][kDecChange] + pBS->repsPerBlock[kNullDir][kIncChange] > 0);
            string = [NSString stringWithFormat:@"Drift Direction %ld of %ld %@", pBS->driftDirsDone + 1, numDirs,
                      upDownArrows[self.trial.driftDirIndex]];
            break;
        case kBlockCountRow:
            string = [NSString stringWithFormat:@"Block %ld of %ld", pBS->blocksDone + 1, pBS->blockLimit];
            break;
        case kRemainingRow:
            for (long dIndex = stimDone = stimPerBlock = 0; dIndex < kNumDirTypes; dIndex++) {
                for (long cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {
                    stimPerBlock += pBS->repsPerBlock[dIndex][cIndex];
                    stimDone += pBS->repsDoneThisBlock[dIndex][cIndex];
                }
            }
            stimDone += pBS->blocksDone * stimPerBlock;
            if (stimDone == 0) {
                string = @"";
            }
            else {
                long stimRemaining = pBS->blockLimit * stimPerBlock - stimDone;
                double timeLeftS = ([LLSystemUtil getTimeS] - lastStartTimeS + accumulatedRunTimeS)
                                / stimDone * stimRemaining;
                if (timeLeftS < 60.0) {
                    string = [NSString stringWithFormat:@"%ld Trials Remaining (%.1f s)", stimRemaining, timeLeftS];
                }
                else if (timeLeftS < 3600.0) {
                    string = [NSString stringWithFormat:@"%ld Trials Remaining (%.1f m)", stimRemaining, timeLeftS /
                              60.0];
                }
                else {
                    string = [NSString stringWithFormat:@"%ld Trials Remaining (%.1f h)", stimRemaining, timeLeftS /
                              3600.0];
                }
            }
            // Add in the RFBias term
            string = [string stringByAppendingFormat:@"  RF bias %.*f", (self.RFBias <= 10.0) ? 2 : 0, self.RFBias];
            break;
        case kRTRow:
            if (!newTrial && self.reactTimeMS > -10000 && self.reactTimeMS < 10000) {
                string = [NSString stringWithFormat:@"   Reaction time %ld ms, %@", self.reactTimeMS,
                    (self.rewardMS == 0) ? @"No reward" : [NSString stringWithFormat:@"Reward %.0f ms", self.rewardMS]];
            }
            break;
        case kCorrectWrongRow:
            if (!isnan(outcomeValid.mean)) {
                string = [NSString stringWithFormat:@"C/(C+W): %.0f%%, C/(C+W+E): %.0f%%", outcomeValid.mean * 100.0,
                          outcomeEarly.mean * 100.0];
            }
            break;
       default:
            string = NSLocalizedString(@"???", @"Unknown String");
            break;
    }
    cellContents = [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
    return cellContents;
}

- (void)windowDidLoad;
{
    long  colorMapping[kLLMaxEOTColors] = {0, 1, 5, 6, 3, 4, 2, 7};
    
    // super will do some crucial set up, but it will also set the default color order. Make sure we set our
    // color order after calling super windowDidLoad.
    [super windowDidLoad];
    NSMutableArray *cArray = [[NSMutableArray alloc] init];
    for (long index = 0; index < kLLMaxEOTColors; index++) {
        [cArray addObject:[LLStandardDataEvents eotColor:colorMapping[index]]];
    }
    self.colorOrder = cArray;
}

// MARK: Lablib event handlers

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_blockStatus length:sizeof(BlockStatus)];
}

- (void)randomDots:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self->trialTable reloadData];
    [self->percentTable reloadData];
}

- (void)RFBias:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_RFBias length:sizeof(float)];
}

- (void)reactTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_reactTimeMS length:sizeof(long)];
}

- (void)reward:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_rewardMS length:sizeof(float)];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [outcomeEarly clear];
    [outcomeValid clear];
    [super reset:eventData eventTime:eventTime];
}

//- (void)targetChosen:(NSData *)eventData eventTime:(NSNumber *)eventTime;
//{
//    [eventData getBytes:&targetChosen length:sizeof(long)];
//}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&taskMode length:sizeof(long)];
    switch (taskMode) {
        case kTaskRunning:
            lastStartTimeS = [LLSystemUtil getTimeS];
            break;
        case kTaskStopping:
            accumulatedRunTimeS += [LLSystemUtil getTimeS] - lastStartTimeS;
            break;
        default:
            break;
    }
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_trial length:sizeof(TrialDesc)];
    newTrial = YES;
    self.rewardMS = 0;
    self.reactTimeMS = LONG_MIN;
}

- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long certifyCode; 
    
    [eventData getBytes:&certifyCode length:sizeof(long)];
    if (certifyCode != 0) { // -1 because computer errors stored separately
        recentComputer++;  
        dayComputer++;  
    }
}

- (void)extendedEOT:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    ExtendedEOTType extEotCode;

    [eventData getBytes:&extEotCode length:sizeof(long)];
    self.lastEOTCode = kMaxNumEOTDisplayed - extEotCode - 1;
    if (extEotCode >= kMyEOTCorrect && extEotCode < kMyEOTQuit) {
        if (extEotCode <= kMyEOTWrong) {                     // went to target during allowed RT window
            [outcomeValid addValue:extEotCode == kMyEOTCorrect];
        }
        if (extEotCode <= kMyEOTEarlyWrong) {
            [outcomeEarly addValue:extEotCode == kMyEOTCorrect];
        }
        recentEOTs[extEotCode]++;
        recentEOTTotal++;
        dayEOTs[extEotCode]++;
        dayEOTTotal++;
        [eotHistory addEOT:extEotCode];
        dayPlot.needsDisplay = recentPlot.needsDisplay = YES;
        [self writeDayCounts];
    }
    newTrial = NO;
    [percentTable reloadData];
    [trialTable reloadData];
}

@end
