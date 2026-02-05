//
//  VFSummaryController.m
//  Experiment
//
//  Window with summary information trial events.
//
//  Copyright 2006-2023. All rights reserved.
//

#define NoGlobals

#import "VFSummaryController.h"
#import <Lablib/LLSystemUtil.h>

#define kEOTDisplayTimeS        1.0
#define kLastEOTTypeDisplayed   kEOTIgnored                // Count everything up to kEOTIgnored
#define kPlotBinsDefault        10
#define kTableRows              (kLastEOTTypeDisplayed + 6) // extra for blank rows, total, etc.
#define kTrialTableRows         3
#define kXTickSpacing           100

enum {kBlankRow0 = kLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

#define kVFSummaryWindowBrokeKey @"VFSummaryWindowBroke"
#define kVFSummaryWindowComputerKey @"VFSummaryWindowComputer"
#define kVFSummaryWindowCorrectKey @"VFSummaryWindowCorrect"
#define kVFSummaryWindowDateKey @"VFSummaryWindowDate"
#define kVFSummaryWindowFailedKey @"VFSummaryWindowFailed"
#define kVFSummaryWindowIgnoredKey @"VFSummaryWindowIgnored"
#define kVFSummaryWindowTotalKey @"VFSummaryWindowTotal"
#define kVFSummaryWindowWrongKey @"VFSummaryWindowWrong"

@implementation VFSummaryController

- (void)dealloc;
{
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];

    [userDefaults setFloat:[NSDate timeIntervalSinceReferenceDate] forKey:kVFSummaryWindowDateKey];
    [userDefaults setInteger:dayEOTs[kEOTBroke] forKey:kVFSummaryWindowBrokeKey];
    [userDefaults setInteger:dayEOTs[kEOTCorrect] forKey:kVFSummaryWindowCorrectKey];
    [userDefaults setInteger:dayEOTs[kEOTFailed] forKey:kVFSummaryWindowFailedKey];
    [userDefaults setInteger:dayEOTs[kEOTIgnored] forKey:kVFSummaryWindowIgnoredKey];
    [userDefaults setInteger:dayEOTs[kEOTWrong] forKey:kVFSummaryWindowWrongKey];
    [userDefaults setInteger:dayEOTTotal forKey:kVFSummaryWindowTotalKey];
    [userDefaults setInteger:dayComputer forKey:kVFSummaryWindowComputerKey];
}
    
- (instancetype)init;
{
    double timeNow, timeStored;
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];

    if ((self = [super initWithWindowNibName:@"VFSummaryController"]) != nil) {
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

        timeStored = [userDefaults floatForKey:kVFSummaryWindowDateKey];
        timeNow = [NSDate timeIntervalSinceReferenceDate];
        if (timeNow - timeStored < 12 * 60 * 60) {            // Less than 12 h old?

            // 200222 I don't know what's going on here.  The compiler is claiming that integerForKey doesn't exist
            dayEOTs[kEOTBroke] = (NSInteger)[userDefaults objectForKey:kVFSummaryWindowBrokeKey];
            dayEOTs[kEOTBroke] = (NSInteger)[userDefaults objectForKey:kVFSummaryWindowBrokeKey];
            dayEOTs[kEOTCorrect] = (NSInteger)[userDefaults objectForKey:kVFSummaryWindowCorrectKey];
            dayEOTs[kEOTFailed] = (NSInteger)[userDefaults objectForKey:kVFSummaryWindowFailedKey];
            dayEOTs[kEOTIgnored] = (NSInteger)[userDefaults objectForKey:kVFSummaryWindowIgnoredKey];
            dayEOTs[kEOTWrong] = (NSInteger)[userDefaults objectForKey:kVFSummaryWindowWrongKey];
            dayEOTTotal = (NSInteger)[userDefaults objectForKey:kVFSummaryWindowTotalKey];
            dayComputer = (NSInteger)[userDefaults objectForKey:kVFSummaryWindowComputerKey];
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
    NSString *eotStrings[] = {@"Correct", @"Missed", @"Early Val", @"Early Inval", @"Broke", @"Ignored"};
 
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
               ow:(int)rowIndex {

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
    else {
        if (!newTrial && (lastEOTCode >= 0) && (lastEOTCode == (kLastEOTTypeDisplayed - rowIndex))) {
            [cell setBackgroundColor:[NSColor selectedControlColor]];
        }
        else {
            [cell setBackgroundColor:[NSColor whiteColor]];
        }
    }
}

// Table at the bottom of the display showing how many trials have been completed

- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    long remainingStim, doneStim;
    double timeLeftS;
    NSAttributedString *cellContents;
    NSString *string;
    MappingBlockStatus *pMBS = &mappingBlockStatus;
    
    static BOOL initialized = NO;
    
    initialized = (initialized | newTrial);

// Do nothing if the data buffers have nothing in them

    if (tableColumn.identifier.intValue != 0) {
        return @"";
    }
    switch (row) {
        case 0:
            string = [NSString stringWithFormat:@"Mapping Stimulus %ld of %ld",
                    mappingBlockStatus.stimDone + 1, mappingBlockStatus.stimLimit];
            break;
        case 1:
            string = [NSString stringWithFormat:@"Block %ld of %ld", pMBS->blocksDone + 1, pMBS->blockLimit];
            break;
        case 2:
            doneStim = pMBS->stimDone + pMBS->stimLimit * pMBS->blocksDone;
            remainingStim = MAX(0, pMBS->stimLimit * pMBS->blockLimit - doneStim);
            if (doneStim == 0) {
                if (remainingStim > 0) {
                    string = [NSString stringWithFormat:@"Remaining: %ld stimuli", remainingStim];
                }
                else {
                        string = @"";
                    }
                }
            else {
                timeLeftS = ([LLSystemUtil getTimeS] - lastStartTimeS + accumulatedRunTimeS)
                                                    / doneStim * remainingStim;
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
            string = NSLocalizedString(@"???", @"Unknown String");
            break;
    }
    cellContents = [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
    return cellContents;
}

// Methods related to data events follow:

- (void)mappingBlockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&mappingBlockStatus length:sizeof(MappingBlockStatus)];
    [self->trialTable reloadData];
}

// Save our trial end code for processing when the final trial end occurs.  The EOT plots
// are driven off Lablib EOT codes, which are taken from the trialEnd event.  The myTrialEnd
// codes are used only for the percentage recored.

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
//    dispatch_async(dispatch_get_main_queue(), ^{
    [self->percentTable reloadData];
    [self->trialTable reloadData];
//    });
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

- (void) trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long certifyCode; 
    
    [eventData getBytes:&certifyCode length:sizeof(long)];
    if (certifyCode != 0) { // -1 because computer errors stored separately
        recentComputer++;  
        dayComputer++;  
    }
}

- (void) trialStart:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    newTrial = YES;
    [self->trialTable reloadData];
    [self->percentTable reloadData];
}

- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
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
    [self->percentTable reloadData];
    [self->trialTable reloadData];
    [self->dayPlot setNeedsDisplay:YES];
    [self->recentPlot setNeedsDisplay:YES];
}
@end
