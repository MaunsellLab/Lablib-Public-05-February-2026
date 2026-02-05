//
// TOSummaryController.m
//
// Window with summary information trial events.
//
// Copyright 2006-2026 All rights reserved.
//

#define NoGlobals

#import "TOSummaryController.h"
#import "TO.h"
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLVisualStimulus.h>

#define kEOTDisplayTimeS        1.0
#define kLastEOTTypeDisplayed   kEOTIgnored                // Count everything up to kEOTIgnored
#define kPlotBinsDefault        10
#define kTableRows              (kLastEOTTypeDisplayed + 6) // extra for blank rows, total, etc.
#define kTrialTableRows         5
#define    kXTickSpacing        100

enum {kBlankRow0 = kLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

NSString *TOSummaryWindowBrokeKey = @"TOSummaryWindowBroke";
NSString *TOSummaryWindowComputerKey = @"TOSummaryWindowComputer";
NSString *TOSummaryWindowCorrectKey = @"TOSummaryWindowCorrect";
NSString *TOSummaryWindowFailedKey = @"TOSummaryWindowFailed";
NSString *TOSummaryWindowIgnoredKey = @"TOSummaryWindowIgnored";
NSString *TOSummaryWindowTotalKey = @"TOSummaryWindowTotal";
NSString *TOSummaryWindowWrongKey = @"TOSummaryWindowWrong";

@implementation TOSummaryController

- (void)dealloc;
{
    [[NSUserDefaults standardUserDefaults] setFloat:[NSDate timeIntervalSinceReferenceDate] forKey:kTOSavedDate];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTBroke] forKey:TOSummaryWindowBrokeKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTCorrect] forKey:TOSummaryWindowCorrectKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTFailed] forKey:TOSummaryWindowFailedKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTIgnored] forKey:TOSummaryWindowIgnoredKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTWrong] forKey:TOSummaryWindowWrongKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTTotal forKey:TOSummaryWindowTotalKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayComputer forKey:TOSummaryWindowComputerKey];
}
    
- (instancetype)initWithPrefix:(NSString *)taskPrefix;
{
    double timeNow, timeStored;
    
    if ((self = [super initWithWindowNibName:@"TOSummaryController"]) != nil) {
        [symbolView setNumLED:2];
        [percentTable reloadData];
        fontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentRight tailIndex:-12];
        labelFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentRight tailIndex:0];
        leftFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentLeft tailIndex:0];
        dayPlot.eotData = dayEOTs;
        recentPlot.eotData = recentEOTs;
        lastEOTCode = -1;
        
        timeStored = [[NSUserDefaults standardUserDefaults] floatForKey:kTOSavedDate];
        timeNow = [NSDate timeIntervalSinceReferenceDate];
        if (timeNow - timeStored < 12 * 60 * 60) {            // Less than 12 h old?
            dayEOTs[kEOTBroke] = [[NSUserDefaults standardUserDefaults] integerForKey:TOSummaryWindowBrokeKey];
            dayEOTs[kEOTCorrect] = [[NSUserDefaults standardUserDefaults] integerForKey:TOSummaryWindowCorrectKey];
            dayEOTs[kEOTFailed] = [[NSUserDefaults standardUserDefaults] integerForKey:TOSummaryWindowFailedKey];
            dayEOTs[kEOTIgnored] = [[NSUserDefaults standardUserDefaults] integerForKey:TOSummaryWindowIgnoredKey];
            dayEOTs[kEOTWrong] = [[NSUserDefaults standardUserDefaults] integerForKey:TOSummaryWindowWrongKey];
            dayEOTTotal = [[NSUserDefaults standardUserDefaults] integerForKey:TOSummaryWindowTotalKey];
            dayComputer = [[NSUserDefaults standardUserDefaults] integerForKey:TOSummaryWindowComputerKey];
        }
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
    if (tableView == trialTable) {
        return kTrialTableRows;
    }
    else {
        return kTableRows;
    }
}

// Return an NSAttributedString for a cell in the percent performance table

- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row {

    long column;
    NSString *string;
    NSDictionary *attr = fontAttr;
    NSString *eotStrings[] = {@"Correct:", @"FA:", @"Missed:", @"Broke:", @"Ignored:"};

    if (row == kBlankRow0 || row == kBlankRow1) {        // the blank rows
        return @" ";
    }
    column = tableColumn.identifier.intValue;
    switch (column) {
        case kColorColumn:
            string = @" ";
            break;
        case kEOTColumn:
            attr = labelFontAttr;
            switch (row) {
                case kTotalRow:
                    string = NSLocalizedString(@"Total:", @"Total:");
                    break;
                case kRewardsRow:
                    string = NSLocalizedString(@"Rewards:", @"Rewards:");
                    break;
                case kComputerRow:                    // row for computer failures
                    string = NSLocalizedString(@"Computer:", @"Computer:");
                    break;
                default:
                    string = eotStrings[kLastEOTTypeDisplayed - row];
                    break;
            }
            break;
        case kDayColumn:
            if (row == kTotalRow) {
                string = [NSString stringWithFormat:@"%ld", dayEOTTotal];
            }
            else if (row == kRewardsRow) {
                string = [NSString stringWithFormat:@"%ld", dayEOTs[kEOTCorrect]];
            }
            else if (dayEOTTotal == 0) {
                string = @" ";
            }
            else if (row == kComputerRow) {        // row reserved for computer failures
               string = [NSString stringWithFormat:@"%ld", dayComputer];
            }
            else {
               string = [NSString stringWithFormat:@"%ld%%", 
                            (long)round(dayEOTs[kLastEOTTypeDisplayed - row] * 100.0 / dayEOTTotal)];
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
                string = @" ";
            }
            else if (row == kComputerRow) {        // row reserved for computer failures
               string = [NSString stringWithFormat:@"%ld", recentComputer];
            }
           else {
                if (recentEOTTotal == 0) {
                    string = @"";
                }
                else {
                    string = [NSString stringWithFormat:@"%ld%%", 
                            (long)round(recentEOTs[kLastEOTTypeDisplayed - row] * 100.0 / recentEOTTotal)];
                }
            }
            break;
        default:
            string = NSLocalizedString(@"???", @"Unknown string");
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

// Display the color patches showing the EOT color coding, and highlight the text for the last EOT type

- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn
                                                                        row:(int)rowIndex;
{
    long column;
    
    if (tableView != percentTable) {
        return;
    }
    column = tableColumn.identifier.intValue;
    if (column == kColorColumn) {
        [cell setDrawsBackground:YES]; 
        if (rowIndex <= kLastEOTTypeDisplayed) {
            [cell setBackgroundColor:[LLStandardDataEvents eotColor:kLastEOTTypeDisplayed - rowIndex]];
        }
        else {
            [cell setBackgroundColor:[NSColor whiteColor]];
        }
    }
    else {
        if (!newTrial && (lastEOTCode >= 0) && (lastEOTCode == (kLastEOTTypeDisplayed - rowIndex))) {
            [cell setBackgroundColor:[NSColor selectedControlColor]];
        }
        else {
            [cell setBackgroundColor:[NSColor whiteColor]];
        }
    }
}

- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    long sIndex, nRemaining, remainingTrials, doneTrials;
    double timeLeftS;
    NSAttributedString *cellContents;
    BlockStatus *pBS = &blockStatus;
    NSString *string = @"";

    static BOOL initialized = NO;
    
    initialized = (initialized | newTrial);

// Do nothing if the data buffers have nothing in them

    if (tableColumn.identifier.intValue != 0) {
        return string;
    }
    switch (row) {
        case 0:                     // types of primary and probe stimuli
            if (initialized) {
                string = [NSString stringWithFormat:@"%@ trial", newTrial ? @"This" : @"Last"];
                string = [string stringByAppendingString:[NSString stringWithFormat:@" %.0f%% %@", trial.contrastPC,
                                                           (trial.stimulusIndex == kVisTopUp) ? @"(top up)" : @""]];
                if (trial.stimulusIndex == kVisTopUp || trial.stimulusIndex == kVisOnly) {
                    break;
                }
                string = [string stringByAppendingString:[NSString stringWithFormat:@", %.2f mW, %.2f mW",
                                                          trial.opto0PowerMW, trial.opto1PowerMW]];
            }
            break;
        case 1:                     // description of current/last trial
            if (initialized) {
                string = @" ";
           }
            break;
        case 2:                     // number of remaining stimuli
            for (sIndex = nRemaining = 0; sIndex < kTrialTypes; sIndex++) {
                nRemaining += pBS->repsRemainingEachStim[sIndex];
            }
            string = [NSString stringWithFormat:@"Trial %ld of %ld",
                      pBS->repsPerBlock - nRemaining + 1, pBS->repsPerBlock];
            break;
        case 3:                     // number of remaining blocks
            string = [NSString stringWithFormat:@"Block %ld of %ld", pBS->blocksDone + 1, pBS->blockLimit];
            break;
        case 4:                     // estimate of remaining time
            for (sIndex = nRemaining = 0; sIndex < kTrialTypes; sIndex++) {
                nRemaining += pBS->repsRemainingEachStim[sIndex];
            }
            remainingTrials = MAX(0, (pBS->blockLimit - pBS->blocksDone) * pBS->repsPerBlock - nRemaining);
            doneTrials = pBS->blocksDone * pBS->repsPerBlock + nRemaining;
            if (doneTrials == 0) {
                string = [NSString stringWithFormat:@"Remaining: %ld stimuli", remainingTrials];
            }
            else {
                timeLeftS = ([LLSystemUtil getTimeS] - lastStartTimeS + accumulatedRunTimeS)
                                                    / doneTrials * remainingTrials;
                if (timeLeftS < 60.0) {
                    string = [NSString stringWithFormat:@"Remaining: %ld stimuli (%.1f s)", 
                                remainingTrials, timeLeftS];
                }
                else if (timeLeftS < 3600.0) {
                    string = [NSString stringWithFormat:@"Remaining: %ld stimuli (%.1f m)", 
                                remainingTrials, timeLeftS / 60.0];
                }
                else {
                    string = [NSString stringWithFormat:@"Remaining: %ld stimuli (%.1f h)", 
                                remainingTrials, timeLeftS / 3600.0];
                }
            }
            break;
        default:
            string = NSLocalizedString(@"???", @"Unknown string");
            break;
    }
    cellContents = [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
    return cellContents;
}

// MARK: Lablib event handlers


// MARK: Lablib event handlers

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
}

- (void)leverDown:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    symbolView.leverState = kSymbolOn;
}

- (void)leverUp:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    symbolView.leverState = kSymbolOff;
}

- (void)lickStartTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [symbolView setLickState:kSymbolOn];
}

- (void)lickEndTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [symbolView setLickState:kSymbolOff];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long index;
    
    recentComputer = recentEOTTotal = recentEOTTotal = 0;
    for (index = 0; index <= kLastEOTTypeDisplayed; index++) {
        recentEOTs[index] = 0;
    }
    for (index = 0; index <= kLastEOTTypeDisplayed; index++) {
        recentEOTs[index] = 0;
    }
    accumulatedRunTimeS = 0;
    if (taskMode == kTaskRunning) {
        lastStartTimeS = [LLSystemUtil getTimeS];
    }
    [eotHistory reset];
    [self->percentTable reloadData];
    [self->trialTable reloadData];
    [self->dayPlot setNeedsDisplay:YES];
    [self->recentPlot setNeedsDisplay:YES];
    [self->eotHistory setNeedsDisplay:YES];
}

- (void)stimulusOnTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [symbolView setVisualStimState:kSymbolOn optoStimState:((trial.opto1PowerMW > 0) ? kSymbolOn : kSymbolOff)
                    optoStimState2:((trial.opto0PowerMW > 0) ? kSymbolOn : kSymbolOff)];
}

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
        case kTaskIdle:
        default:
            symbolView.leverState = kSymbolBlank;
            [self->symbolView setVisualStimState:kSymbolBlank optoStimState:kSymbolBlank optoStimState2:kSymbolBlank];
            break;
    }
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&trial length:sizeof(TrialDesc)];
    newTrial = YES;
    [self->trialTable reloadData];
    [self->percentTable reloadData];
    [symbolView setVisualStimState:kSymbolOff optoStimState:kSymbolOff optoStimState2:kSymbolOff];
}

- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long certifyCode; 
    
    [eventData getBytes:&certifyCode length:sizeof(long)];
    if (certifyCode != 0L) { // -1 because computer errors stored separately
        recentComputer++;  
        dayComputer++;  
    }
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode;
    
    [eventData getBytes:&eotCode length:sizeof(long)];
    lastEOTCode = eotCode;
    if (eotCode <= kLastEOTTypeDisplayed) {
        recentEOTs[eotCode]++;
        recentEOTTotal++;  
        dayEOTs[eotCode]++;
        dayEOTTotal++;  
    }
    newTrial = NO;
    [eotHistory addEOT:eotCode];
    [symbolView setVisualStimState:kSymbolOff optoStimState:kSymbolOff optoStimState2:kSymbolOff];
    [self->percentTable reloadData];
    [self->trialTable reloadData];
    [self->dayPlot setNeedsDisplay:YES];
    [self->recentPlot setNeedsDisplay:YES];
}
@end
