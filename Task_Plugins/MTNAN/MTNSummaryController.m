//
//  MTNSummaryController.m
//  Experiment
//
//  Window with summary information trial events.
//
//  Copyright 2006-2022. All rights reserved.

#define NoGlobals

#import "MTN.h"
#import "MTNSummaryController.h"
#import "MTNUtilities.h"
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLSettingsController.h>

#define kTrialTableRows         8

#define kMTNSummaryWindowBrokeKey @"MTNSummaryWindowBroke"
#define kMTNSummaryWindowComputerKey @"MTNSummaryWindowComputer"
#define kMTNSummaryWindowCorrectKey @"MTNSummaryWindowCorrect"
#define kMTNSummaryWindowDateKey @"MTNSummaryWindowDate"
#define kMTNSummaryWindowEarlyKey @"MTNSummaryWindowEarly"
#define kMTNSummaryWindowFailedKey @"MTNSummaryWindowFailed"
#define kMTNSummaryWindowIgnoredKey @"MTNSummaryWindowIgnored"
#define kMTNSummaryWindowTotalKey @"MTNSummaryWindowTotal"
#define kMTNSummaryWindowWrongKey @"MTNSummaryWindowWrong"

enum {kBlankRow0 = kNumEOTDisplayed, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow, kTableRows};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};
NSString *eotStrings[] = {@"Correct", @"Distract.", @"Failed", @"Broke", @"Ignored"};
NSString *displayedEOTNames[kNumEOTDisplayed] = {@"Correct", @"Distract.", @"Failed", @"Broke", @"Ignored", @"Early"};
#define kEOTEarly   kEOTQuit

@interface MTNSummaryController()

@property long lastEOTCode;
@property BlockStatus blockStatus;
@property QuestResults questResults;
@property long reactTimeMS;
@property float rewardMS;
@property TrialDesc trial;

@end

@implementation MTNSummaryController

//- (void)close;
//{
//    [[NSNotificationCenter defaultCenter] removeObserver:self];
//    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
//    [userDefaults setFloat:[NSDate timeIntervalSinceReferenceDate] forKey:kMTNSummaryWindowDateKey];
//    [userDefaults setInteger:dayEOTs[kEOTCorrect] forKey:kMTNSummaryWindowCorrectKey];
//    [userDefaults setInteger:dayEOTs[kEOTWrong] forKey:kMTNSummaryWindowWrongKey];
//    [userDefaults setInteger:dayEOTs[kEOTFailed] forKey:kMTNSummaryWindowFailedKey];
//    [userDefaults setInteger:dayEOTs[kEOTBroke] forKey:kMTNSummaryWindowBrokeKey];
//    [userDefaults setInteger:dayEOTs[kEOTIgnored] forKey:kMTNSummaryWindowIgnoredKey];
//    [userDefaults setInteger:dayEOTs[kEOTEarly] forKey:kMTNSummaryWindowEarlyKey];
//    [userDefaults setInteger:dayEOTTotal forKey:kMTNSummaryWindowTotalKey];
//    [userDefaults setInteger:dayComputer forKey:kMTNSummaryWindowComputerKey];
//}

- (instancetype)initWithPrefix:(NSString *)taskPrefix;
{
    if ((self = [super initWithPrefix:taskPrefix]) != nil) {
    }
    return self;
}

//- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent {
//
//    NSMutableParagraphStyle *para;
//    NSMutableDictionary *attr;
//
//        para = [[NSMutableParagraphStyle alloc] init];
//        [para setParagraphStyle:[NSParagraphStyle defaultParagraphStyle]];
//        para.alignment = align;
//        para.tailIndent = indent;
//
//        attr = [[NSMutableDictionary alloc] init];
//        attr[NSFontAttributeName] = font;
//        attr[NSParagraphStyleAttributeName] = para;
//        return attr;
//}

//- (int)numberOfRowsInTableView:(NSTableView *)tableView;
//{
//    return (tableView == trialTable) ? kTrialTableRows :kTableRows;
//}

// Return an NSAttributedString for a cell in the percent performance table
//- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row {
//
//    NSString *string;
//    NSDictionary *attr = fontAttr;
//
//    if (row == kBlankRow0 || row == kBlankRow1) {        // the blank rows
//        return @" ";
//    }
//    long column = tableColumn.identifier.intValue;
//    switch (column) {
//        case kColorColumn:
//            string = NSLocalizedString(@" ", @"Blank String");
//            break;
//        case kEOTColumn:
//            attr = labelFontAttr;
//            switch (row) {
//                case kTotalRow:
//                    string = NSLocalizedString(@"Total:", @"Total");
//                    break;
//                case kRewardsRow:
//                    string = NSLocalizedString(@"Rewards:", @"Rewards");
//                    break;
//                case kComputerRow:                    // row for computer failures
//                    string = NSLocalizedString(@"Computer:", @"Computer");
//                    break;
//                default:
//                    string = [NSString stringWithFormat:@"%@:", displayedEOTNames[kNumEOTDisplayed - row - 1]];
//                    break;
//            }
//            break;
//        case kDayColumn:
//            if (row == kTotalRow) {
//                string = [NSString stringWithFormat:@"%ld", dayEOTTotal];
//            }
//            else if (row == kRewardsRow) {
//                string = [NSString stringWithFormat:@"%ld", dayEOTs[kEOTCorrect]];
//            }
//            else if (dayEOTTotal == 0) {
//                string = @" ";
//            }
//            else if (row == kComputerRow) {        // row reserved for computer failures
//               string = [NSString stringWithFormat:@"%ld", dayComputer];
//            }
//            else {
//               string = [NSString stringWithFormat:@"%ld%%",
//                         (long)round(dayEOTs[kNumEOTDisplayed - row - 1] * 100.0 / dayEOTTotal)];
//            }
//            break;
//       case kRecentColumn:
//            if (row == kTotalRow) {
//                string = [NSString stringWithFormat:@"%ld", recentEOTTotal];
//            }
//            else if (row == kRewardsRow) {
//                string = [NSString stringWithFormat:@"%ld", recentEOTs[kEOTCorrect]];
//            }
//            else if (recentEOTTotal == 0) {
//                string = @" ";
//            }
//            else if (row == kComputerRow) {        // row reserved for computer failures
//               string = [NSString stringWithFormat:@"%ld", recentComputer];
//            }
//           else {
//                if (recentEOTTotal == 0) {
//                    string = @"";
//                }
//                else {
//                    string = [NSString stringWithFormat:@"%ld%%",
//                              (long)round(recentEOTs[kNumEOTDisplayed - row - 1] * 100.0 / recentEOTTotal)];
//                }
//            }
//            break;
//        default:
//            string = NSLocalizedString(@"???", @"Unknown String");
//            break;
//    }
//    return [[NSAttributedString alloc] initWithString:string attributes:attr];
//}

// When we start, or when new settings have been loaded, check whether 12 hours have elapsed since those settings
// were saved.  If so, clear any day counters and start from zero.  Otherwise, load the saved day counts into our
// local variables and use them.
//- (void)readDayDefaults:(NSNotification *)notification;
//{
//    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
//    double timeStored = [userDefaults floatForKey:kMTNSummaryWindowDateKey];
//    double timeNow = [NSDate timeIntervalSinceReferenceDate];
//    if (timeNow - timeStored < 12 * 60 * 60) {            // Less than 12 h old?
//        dayEOTs[kEOTBroke] = [userDefaults integerForKey:kMTNSummaryWindowBrokeKey];
//        dayEOTs[kEOTCorrect] = [userDefaults integerForKey:kMTNSummaryWindowCorrectKey];
//        dayEOTs[kEOTEarly] = [userDefaults integerForKey:kMTNSummaryWindowEarlyKey];
//        dayEOTs[kEOTFailed] = [userDefaults integerForKey:kMTNSummaryWindowFailedKey];
//        dayEOTs[kEOTIgnored] = [userDefaults integerForKey:kMTNSummaryWindowIgnoredKey];
//        dayEOTs[kEOTWrong] = [userDefaults integerForKey:kMTNSummaryWindowWrongKey];
//        dayEOTTotal = [userDefaults integerForKey:kMTNSummaryWindowTotalKey];
//        dayComputer = [userDefaults integerForKey:kMTNSummaryWindowComputerKey];
//    }
//    else {
//        for (EOTType e = kEOTCorrect; e < kEOTTypes; e++) {
//            dayEOTs[e] = 0;
//        }
//        dayEOTTotal = dayComputer = 0;
//    }
//}

//- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
//{
//    if (tableView == percentTable) {
//        return [self percentTableColumn:tableColumn row:row];
//    }
//    else if (tableView == trialTable) {
//        return [self trialTableColumn:tableColumn row:row];
//    }
//    else {
//        return @"";
//    }
//}

//- (BOOL)tableView:(NSTableView *)tableView shouldSelectRow:(int)row;
//{
//    return NO;
//}

//- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn
//               row:(int)rowIndex;
//{
//    if (tableView != percentTable) {
//        return;
//    }
//    long column = tableColumn.identifier.intValue;
//    [cell setDrawsBackground:YES];
//    if (column == kColorColumn) {
//        if (rowIndex < kNumEOTDisplayed) {
//            [cell setBackgroundColor:[LLStandardDataEvents eotColor:kNumEOTDisplayed - rowIndex - 1]];
//        }
//        else {
//            [cell setBackgroundColor:[NSColor whiteColor]];
//        }
//    }
//    else {
//        if (!newTrial && (self.lastEOTCode == (rowIndex))) {
//            [cell setBackgroundColor:[NSColor selectedControlColor]];
//        }
//        else {
//            [cell setBackgroundColor:[NSColor whiteColor]];
//        }
//    }
//}

- (void)targetOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [symbolView setVisualState:kSymbolOn optoState:kSymbolBlank];
    symbolView.needsDisplay = YES;
}

// Table at the bottom of the display showing how many trials have been completed

- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    NSAttributedString *cellContents;
    NSString *string;
    BlockStatus *pBS = &_blockStatus;
    
    static BOOL initialized = NO;
    
    initialized = (initialized | newTrial);
    if (tableColumn.identifier.intValue != 0) {         // Do nothing if the data buffers have nothing in them
        return @"";
    }
    string = @"";
    switch (row) {
        case 0:
            if (initialized) {
                if (self.trial.catchTrial) {
                    string = [NSString stringWithFormat:@"%s trial catch trial", newTrial ? "This" : "Last"];
                }
                else {
                    string = [NSString stringWithFormat:@"%s trial %.*f\u00B0 change", newTrial ? "This" : "Last",
                        (int)[LLTextUtil precisionForValue:self.trial.directionChangeDeg significantDigits:2],
                        self.trial.directionChangeDeg];
                }
                if (self.trial.instructTrial) {
                    string = [string stringByAppendingString:@" (Instruction)"];
                }
                else if (self.trial.attendLoc != self.trial.targetLoc) {
                    string = [string stringByAppendingString:@" Invalid"];
                }
            }
            break;
        case 1:
            if (!newTrial && self.reactTimeMS > 0 && self.reactTimeMS < 10000) {
                string = [NSString stringWithFormat:@"Reaction time %ld ms, %@", self.reactTimeMS,
                    (self.rewardMS == 0) ? @"No reward" : [NSString stringWithFormat:@"Reward %.0f ms", self.rewardMS]];
            }
            break;
        case 2:
            if ([[NSUserDefaults standardUserDefaults] boolForKey:kMTNNoStaircaseKey]) {
                break;
            }
            if (self.questResults.trials >= 5) {
                if (self.questResults.confidenceInterval < 30) {
                    string = [NSString stringWithFormat:@"Threshold %.0f\u00B0±%.0f\u00B0, n = %ld",
                              MAX(0, self.questResults.threshold), self.questResults.confidenceInterval,
                              self.questResults.trials];
                }
                else {
                    string = [NSString stringWithFormat:@"Threshold %.0f\u00B0, n = %ld",
                              MAX(0, self.questResults.threshold), self.questResults.trials];
                }
            }
            break;
        case 3:
            string = @"";
            break;
        case 4:
            string = [NSString stringWithFormat:@"Stimulus %ld of %ld",
                      pBS->stimPerBlock - pBS->stimRemainingInBlock + 1, pBS->stimPerBlock];
            break;
        case 5:
            string = [NSString stringWithFormat:@"Block %ld of %ld", pBS->blocksDone + 1, pBS->blockLimit];
            break;
        case 6:
            break;
        case 7:
            string = [NSString stringWithFormat:@"Remaining: %ld stimuli",
                        pBS->stimPerBlock * (pBS->blockLimit - pBS->blocksDone - 1) + pBS->stimRemainingInBlock];
            break;
       default:
            string = NSLocalizedString(@"???", @"Unknown String");
            break;
    }
    cellContents = [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
    return cellContents;
}

// Methods related to data events follow:

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_blockStatus length:sizeof(BlockStatus)];
}

//- (void)extendedEOT:(NSData *)eventData eventTime:(NSNumber *)eventTime;
//{
//    ExtendedEOTType extEotCode;
//    long mappedCode;
//    long mapToDisplayedEOT[kExtendedEOTTypes] = {0, 1, 2, 3, 4, -1, 5};
//
//    [eventData getBytes:&extEotCode length:sizeof(long)];
//    mappedCode = mapToDisplayedEOT[extEotCode];
//    self.lastEOTCode = kNumEOTDisplayed - mappedCode - 1;
//    if (mappedCode >= 0) {
//        recentEOTs[mappedCode]++;
//        recentEOTTotal++;
//        dayEOTs[mappedCode]++;
//        dayEOTTotal++;
//        [eotHistory addEOT:mappedCode];
//        [dayPlot setNeedsDisplay:YES];
//        [recentPlot setNeedsDisplay:YES];
//
//        // We need to keep user defaults up to date in case the settings folder changes
//        NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
//        [userDefaults setFloat:[NSDate timeIntervalSinceReferenceDate] forKey:kMTNSummaryWindowDateKey];
//        [userDefaults setInteger:dayEOTs[kEOTBroke] forKey:kMTNSummaryWindowBrokeKey];
//        [userDefaults setInteger:dayEOTs[kEOTCorrect] forKey:kMTNSummaryWindowCorrectKey];
//        [userDefaults setInteger:dayEOTs[kEOTEarly] forKey:kMTNSummaryWindowEarlyKey];
//        [userDefaults setInteger:dayEOTs[kEOTFailed] forKey:kMTNSummaryWindowFailedKey];
//        [userDefaults setInteger:dayEOTs[kEOTIgnored] forKey:kMTNSummaryWindowIgnoredKey];
//        [userDefaults setInteger:dayEOTs[kEOTWrong] forKey:kMTNSummaryWindowWrongKey];
//        [userDefaults setInteger:dayEOTTotal forKey:kMTNSummaryWindowTotalKey];
//        [userDefaults setInteger:dayComputer forKey:kMTNSummaryWindowComputerKey];
//    }
//    newTrial = NO;
//    [percentTable reloadData];
//    [trialTable reloadData];
//}

- (void)questResults:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_questResults length:sizeof(BlockStatus)];
}

- (void)reactTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_reactTimeMS length:sizeof(long)];
}

- (void)reward:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_rewardMS length:sizeof(long)];
}

//- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
//{
//    long index;
//
//    recentComputer = recentEOTTotal = recentEOTTotal = 0;
//    for (index = 0; index < kNumEOTDisplayed; index++) {
//        recentEOTs[index] = 0;
//    }
//    for (index = 0; index < kNumEOTDisplayed; index++) {
//        recentEOTs[index] = 0;
//    }
//    accumulatedRunTimeS = 0;
//    if (taskMode == kTaskRunning) {
//        lastStartTimeS = [LLSystemUtil getTimeS];
//    }
//    [eotHistory reset];
//    [self->percentTable reloadData];
//    [self->trialTable reloadData];
//}
//
//- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
//{
//    [eventData getBytes:&taskMode length:sizeof(long)];
//    switch (taskMode) {
//        case kTaskRunning:
//            lastStartTimeS = [LLSystemUtil getTimeS];
//            break;
//        case kTaskStopping:
//            accumulatedRunTimeS += [LLSystemUtil getTimeS] - lastStartTimeS;
//            break;
//        default:
//            break;
//    }
//}

//- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime;
//{
//    long certifyCode;
//
//    [eventData getBytes:&certifyCode length:sizeof(long)];
//    if (certifyCode != 0) { // -1 because computer errors stored separately
//        recentComputer++;
//        dayComputer++;
//    }
//}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_trial length:sizeof(TrialDesc)];
    newTrial = YES;
    self.rewardMS = 0;
    self.reactTimeMS = LONG_MIN;
    [self->trialTable reloadData];
    [self->percentTable reloadData];
    [symbolView setVisualState:kSymbolBlank optoState:kSymbolBlank];
    symbolView.needsDisplay = YES;
}

@end
