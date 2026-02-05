//
// DRFSummaryController.m
//
// Window with summary information trial events.
//
// Copyright 2006-2026. All rights reserved.

#define NoGlobals

#import "DRFSummaryController.h"
#import "DRF.h"
#import "DRFUtilities.h"
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLSettingsController.h>
#import <Lablib/LLRandomDots.h>

#define kTrialTableRows 3

#define roundFromZero(n)(long)(n > 0 ? ceil(n) : floor(n))

enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};
enum {kBlankRow0 = kMaxNumEOTDisplayed, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow, kTableRows};

@interface DRFSummaryController()

@property BlockStatus taskBlockStatus;
@property long lastEOTCode;
@property MappingBlockStatus mapBlockStatus;
@property long reactTimeMS;
@property float rewardMS;
@property TrialDesc trial;

@end

@implementation DRFSummaryController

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
    NSString *eotNames[kMaxNumEOTDisplayed] = {@"Correct", @"Wrong", @"Missed", @"Broke", @"Ignored", @"Quit"};
 
    if (row == kBlankRow0 || row == kBlankRow1) {        // the blank rows
        return @" ";
    }
    NSString *string = @" ";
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
                    string = eotNames[kMaxNumEOTDisplayed - row - 1];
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
                string = @" ";
            }
            else if (row == kComputerRow) {        // row reserved for computer failures
               string = [NSString stringWithFormat:@"%ld", recentComputer];
            }
           else {
                if (recentEOTTotal == 0) {
                    string = @" ";
                }
                else {
                    string = [NSString stringWithFormat:@"%ld%%",
                              (long)round(recentEOTs[kMaxNumEOTDisplayed - row - 1] * 100.0 / recentEOTTotal)];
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

- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn
               row:(int)rowIndex;
{
    if (tableView != percentTable) {
        return;
    }
    long column = tableColumn.identifier.intValue;
    [cell setDrawsBackground:YES];
    if (column == kColorColumn) {
        if (rowIndex < kMaxNumEOTDisplayed) {
            [cell setBackgroundColor:[LLStandardDataEvents eotColor:kMaxNumEOTDisplayed - rowIndex - 1]];
        }
        else {
            [cell setBackgroundColor:[NSColor whiteColor]];
        }
    }
    else {
        if (!newTrial && (self.lastEOTCode == rowIndex) && (rowIndex < kMaxNumEOTDisplayed)) {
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
    long stimDone, stimRemaining;
    NSAttributedString *cellString;
    NSString *string;
    MappingBlockStatus *pmBS = &_mapBlockStatus;

    static BOOL initialized = NO;
    
    initialized = (initialized | newTrial);
    if (tableColumn.identifier.intValue != 0) {                         // do nothing if data buffers are empty
        return @"";
    }
    string = @" ";
    switch (row) {
        case 0:                                                         // information about mapping progress
            string = [NSString stringWithFormat:@"Mapping Stimulus %3ld of %3ld", pmBS->stimDone + 1, pmBS->stimLimit];
            break;
        case 1:
            string = [NSString stringWithFormat:@"Mapping Block %3ld of %3ld", pmBS->blocksDone + 1, pmBS->blockLimit];
            break;
        case 2:
            stimDone = pmBS->blocksDone * pmBS->stimLimit + pmBS->stimDone;
            stimRemaining = pmBS->blockLimit * pmBS->stimLimit - stimDone;
            string = [NSString stringWithFormat:@"%ld Stim Remaining ", stimRemaining];
            if (stimDone > 0) {
                NSString *timeString;
                double timeLeftS = ([LLSystemUtil getTimeS] - lastStartTimeS + accumulatedRunTimeS)
                                                    / stimDone * stimRemaining;
                if (timeLeftS < 60.0) {
                    timeString = [NSString stringWithFormat:@"(%.1f s)", timeLeftS];
                }
                else if (timeLeftS < 3600.0) {
                    timeString = [NSString stringWithFormat:@"(%.1f m)", timeLeftS / 60.0];
                }
                else {
                    timeString = [NSString stringWithFormat:@"(%.1f h)", timeLeftS / 3600.0];
                }
                string = [string stringByAppendingString:timeString];
            }
            break;
       default:
            string = NSLocalizedString(@"???", @"Unknown String");
            break;
    }
    cellString = [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
    return cellString;
}

// MARK: Lablib event handlers

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_taskBlockStatus length:sizeof(BlockStatus)];
}

- (void)mappingBlockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_mapBlockStatus length:sizeof(MappingBlockStatus)];
}

- (void)reactTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_reactTimeMS length:sizeof(long)];
}

- (void)reward:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_rewardMS length:sizeof(float)];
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

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    EOTType eotCode;

    [eventData getBytes:&eotCode length:sizeof(long)];
    self.lastEOTCode = kMaxNumEOTDisplayed - eotCode - 1;
    if (eotCode >= 0) {
        recentEOTs[eotCode]++;
        recentEOTTotal++;
        dayEOTs[eotCode]++;
        dayEOTTotal++;
        [eotHistory addEOT:eotCode];
        dayPlot.needsDisplay = YES;
        recentPlot.needsDisplay = YES;
        [self writeDayCounts];
    }
    newTrial = NO;
    [percentTable reloadData];
    [trialTable reloadData];
}

@end
