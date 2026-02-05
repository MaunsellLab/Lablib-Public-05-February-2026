//
// PRFSummaryController.m
// PlaidRFMap
//
// Window with summary information trial events.
//
// Copyright 2018-2025 All rights reserved.
//

#define NoGlobals

#import "PRFSummaryController.h"

#define kEOTDisplayTimeS        1.0
#define kLastEOTTypeDisplayed   kEOTIgnored                // Count everything up to kEOTIgnored
#define kPlotBinsDefault        10
#define kTableRows              (kLastEOTTypeDisplayed + 6) // extra for blank rows, total, etc.
#define kTrialTableRows         5
#define kXTickSpacing           100

enum {kBlankRow0 = kLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

NSString *PRFSummaryWindowBrokeKey = @"PRFSummaryWindowBroke";
NSString *PRFSummaryWindowComputerKey = @"PRFSummaryWindowComputer";
NSString *PRFSummaryWindowCorrectKey = @"PRFSummaryWindowCorrect";
NSString *PRFSummaryWindowDateKey = @"PRFSummaryWindowDate";
NSString *PRFSummaryWindowFailedKey = @"PRFSummaryWindowFailed";
NSString *PRFSummaryWindowIgnoredKey = @"PRFSummaryWindowIgnored";
NSString *PRFSummaryWindowTotalKey = @"PRFSummaryWindowTotal";
NSString *PRFSummaryWindowWrongKey = @"PRFSummaryWindowWrong";

NSString *PRFMySummaryBrokeKey = @"PRFMySummaryBroke";
NSString *PRFMySummaryCorrectKey = @"PRFMySummaryCorrect";
NSString *PRFMySummaryMissedKey = @"PRFMySummaryMissed";
NSString *PRFMySummaryIgnoredKey = @"PRFMySummaryIgnored";
NSString *PRFMySummaryEarlyToValidKey = @"PRFMySummaryEarlyToValid";
NSString *PRFMySummaryEarlyToInvalidKey = @"PRFMySummaryEarlyToInvalid";
NSString *PRFMySummaryTotalKey = @"PRFMySummaryTotal";

@implementation PRFSummaryController

- (void)dealloc;
{
    [[NSUserDefaults standardUserDefaults] setFloat:[NSDate timeIntervalSinceReferenceDate] forKey:PRFSummaryWindowDateKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTBroke] forKey:PRFSummaryWindowBrokeKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTCorrect] forKey:PRFSummaryWindowCorrectKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTFailed] forKey:PRFSummaryWindowFailedKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTIgnored] forKey:PRFSummaryWindowIgnoredKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTWrong] forKey:PRFSummaryWindowWrongKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTTotal forKey:PRFSummaryWindowTotalKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayComputer forKey:PRFSummaryWindowComputerKey];
}
    
- (instancetype)init;
{
    double timeNow, timeStored;
    
    if ((self = [super initWithWindowNibName:@"PRFSummaryController" defaults:[NSUserDefaults standardUserDefaults]]) != nil) {
        [percentTable reloadData];
        fontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentRight tailIndex:-12];
        labelFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentRight tailIndex:0];
        leftFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentLeft tailIndex:0];
        dayPlot.eotData = dayEOTs;
        recentPlot.eotData: = recentEOTs;

        lastEOTCode = -1;
        
        timeStored = [[NSUserDefaults standardUserDefaults] floatForKey:PRFSummaryWindowDateKey];
        timeNow = [NSDate timeIntervalSinceReferenceDate];
        if (timeNow - timeStored < 12 * 60 * 60) {            // Less than 12 h old?
            dayEOTs[kEOTBroke] = [[NSUserDefaults standardUserDefaults] integerForKey:PRFSummaryWindowBrokeKey];
            dayEOTs[kEOTCorrect] = [[NSUserDefaults standardUserDefaults] integerForKey:PRFSummaryWindowCorrectKey];
            dayEOTs[kEOTFailed] = [[NSUserDefaults standardUserDefaults] integerForKey:PRFSummaryWindowFailedKey];
            dayEOTs[kEOTIgnored] = [[NSUserDefaults standardUserDefaults] integerForKey:PRFSummaryWindowIgnoredKey];
            dayEOTs[kEOTWrong] = [[NSUserDefaults standardUserDefaults] integerForKey:PRFSummaryWindowWrongKey];
            dayEOTTotal = [[NSUserDefaults standardUserDefaults] integerForKey:PRFSummaryWindowTotalKey];
            dayComputer = [[NSUserDefaults standardUserDefaults] integerForKey:PRFSummaryWindowComputerKey];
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
    NSString *eotStrings[] = {@"Correct", @"Wrong", @"Failed", @"Broke", @"Ignored", @""};
 
    if (row == kBlankRow0 || row == kBlankRow1) {        // the blank rows
        return @" ";
    }
    column = tableColumn.identifier.intValue;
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

// Display the color patches showing the EOT color coding, and highlight the text for the last EOT type

- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn
              row:(int)rowIndex;
{
    long column;
    long colorMapping[] = {4, 3, 5, 1, 2, 0};
    
    if (tableView != percentTable) {
        return;
    }
    column = tableColumn.identifier.intValue;
    if (column == kColorColumn) {
        [cell setDrawsBackground:YES]; 
        if (rowIndex <= kLastEOTTypeDisplayed) {
            [cell setBackgroundColor:[LLStandardDataEvents eotColor:colorMapping[rowIndex]]];
        }
        else {
            [cell setBackgroundColor:[NSColor whiteColor]];
        }
    }
}

- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    long c0, c1, repsDone, column, doneStim, stimPerBlock, remainingStim;
    double timeLeftS;
    NSAttributedString *cellContents;
    NSString *string;

// Do nothing if the data buffers have nothing in them

    initialized = (initialized | newTrial);

    string = @"";
    if (!initialized) {
        return string;
    }
    stimPerBlock = blockStatus.contrasts * blockStatus.contrasts;
    if ((column = tableColumn.identifier.intValue) != 0) {
        return string;
    }
    switch (row) {
        case 0:
            string = [NSString stringWithFormat:@"%s stimulus %.2f and %.2f%s",
                      newTrial ? "This" : "Last", trial.contrast0Value, trial.contrast1Value,
                      (trial.stimType == kNormalStim) ? "" : " (leader)"];
            break;
        case 1:
            break;
        case 2:
            repsDone = 0;
            for (c0 = 0; c0 < blockStatus.contrasts; c0++) {
                for (c1 = 0; c1 < blockStatus.contrasts; c1++) {
                    repsDone += blockStatus.contrastsDone[c0][c1];
                }
            }
            if (repsDone == blockStatus.contrasts * blockStatus.contrasts) {    // completed a block?
                repsDone = 0;                                                   // report it that way.
                blockStatus.blocksDone++;                                       // (local blockStatus)
            }
            string = [NSString stringWithFormat:@"Stimulus %ld of %ld", repsDone + 1, stimPerBlock];
            break;
        case 3: 
            string = [NSString stringWithFormat:@"Block %ld of %ld", blockStatus.blocksDone + 1, blockStatus.blockLimit];
            break;
        case 4:
            doneStim = stimPerBlock - blockStatus.stimRemainingThisBlock + stimPerBlock * blockStatus.blocksDone;
            remainingStim = MAX(0, stimPerBlock * blockStatus.blockLimit - doneStim);
            if (doneStim == 0) {
                if (blockStatus.stimRemainingThisBlock < stimPerBlock) {
                    string = [NSString stringWithFormat:@"Remaining: %ld stimuli", blockStatus.stimRemainingThisBlock];
                }
            }
            else {
                timeLeftS = ([LLSystemUtil getTimeS] - lastStartTimeS + accumulatedRunTimeS) / doneStim * remainingStim;
                if (timeLeftS < 60.0) {
                    string = [NSString stringWithFormat:@"Remaining: %ld stimuli (%.1f s)",
                                remainingStim, timeLeftS];
                }
                else if (timeLeftS < 3600.0) {
                    string = [NSString stringWithFormat:@"Remaining: %ld stimuli (%.1f m)",
                                remainingStim, timeLeftS / 60.0];
                }
                else {
                    string = [NSString stringWithFormat:@"Remaining: %ld stimuli (%.1f h)",
                                remainingStim, timeLeftS / 3600.0];
                }
            }
            break;
        default:
            string = [NSString stringWithFormat:@"??? undefined row requested (%ld)", row];
            string = NSLocalizedString(string, @"Unknown String");
            break;
    }
    cellContents = [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
    return cellContents;
}

// Methods related to data events follow:

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
}

// Save our trial end code for processing when the final trial end occurs.  The EOT plots
// are driven off Lablib EOT codes, which are taken from the trialEnd event.  The myTrialEnd
// codes are used only for the percentage recored.

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long index;

    initialized = NO;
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
}

- (void) taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime {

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

- (void) trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    newTrial = YES;
    [eventData getBytes:&trial length:sizeof(TrialDesc)];
    [self->trialTable reloadData];
    [self->percentTable reloadData];
}

- (void) trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long certifyCode;

    [eventData getBytes:&certifyCode length:sizeof(long)];
    if (certifyCode != 0) { // -1 because computer errors stored separately
        recentComputer++;
        dayComputer++;
    }
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode;

    initialized = YES;
    newTrial = NO;
    [eventData getBytes:&eotCode length:sizeof(long)];

    if (eotCode <= kLastEOTTypeDisplayed) {
        recentEOTs[eotCode]++;
        recentEOTTotal++;  
        dayEOTs[eotCode]++;
        dayEOTTotal++;  
    }
    [eotHistory addEOT:eotCode];
    [self->dayPlot setNeedsDisplay:YES];
    [self->recentPlot setNeedsDisplay:YES];
}

@end
