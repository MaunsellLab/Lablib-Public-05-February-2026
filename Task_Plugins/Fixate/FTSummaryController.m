//
// FTSummaryController.m
// Knot
//
// Window with summary information trial events.
//
// Copyright 2003-2026. All rights reserved.
//

#define NoGlobals

#import "FTSummaryController.h"

#define kLastEOTTypeDisplayed   kEOTIgnored        // Count everything up to kEOTIgnored
#define kTableRows              (kLastEOTTypeDisplayed + 6) // extra for blank rows, total, etc.

typedef NS_ENUM(unsigned int, FTRowType) {kBlankRow0 = kLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow};
typedef NS_ENUM(unsigned int, FTColumnType) {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

@implementation FTSummaryController
{
    long                 eotCode;
    long                 lastEOTCode;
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

- (int)numberOfRowsInTableView:(NSTableView *)tableView {
    return kTableRows;
}

__attribute__((annotate("returns_localized_nsstring")))
static inline NSString *localizationNotNeeded(NSString *s) {
    return s;
}

// Return an NSAttributedString for a cell in the percent performance table

- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row {

    long column;
    NSString *string;
    NSDictionary *attr = fontAttr;
 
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
                    string = @"Total:";
                    break;
                case kRewardsRow:
                    string = @"Rewards:";
                    break;
                case kComputerRow:                    // row for computer failures
                    string = @"Computer:";
                    break;
                default:
                    string = [NSString stringWithFormat:@"%@:", 
                                [LLStandardDataEvents trialEndName:kLastEOTTypeDisplayed - row]];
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
               string = [NSString stringWithFormat:@"%ld%%",
                            (long)round(recentEOTs[kLastEOTTypeDisplayed - row] * 100.0 / recentEOTTotal)];
            }
            break;
        default:
            string = @"???";
            break;
    }
    return [[NSAttributedString alloc] initWithString:localizationNotNeeded(string) attributes:attr];
}

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row {

    if (tableView == percentTable) {
        return [self percentTableColumn:tableColumn row:row];
    }
    else {
        return [self trialTableColumn:tableColumn row:row];
    }
}

- (BOOL)tableView:(NSTableView *)tableView shouldSelectRow:(int)row {

    return NO;
}

// Display the color patches showing the EOT color coding, and highlight the text for the last EOT type

- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn                     row:(int)rowIndex {

    long column;
    
    if (tableView == percentTable) { 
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
}

- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    NSString *string;
    
    // All we ever do is print static text on the first row
    if (([[tableColumn identifier] intValue]) != 0 || row != 0) {
        string = @"";
    }
    else {
        string = @"Task runs until stopped";
    }
    return [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
}

// MARK: Lablib event handlers

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long index;
    
    recentComputer = recentEOTTotal = 0;
    for (index = 0; index <= kLastEOTTypeDisplayed; index++) {
        recentEOTs[index] = 0;
    }
    [eotHistory reset];
    [percentTable reloadData];
    self->recentPlot.needsDisplay = self->eotHistory.needsDisplay = YES;
}

- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long certifyCode; 
    
    [eventData getBytes:&certifyCode length:sizeof(long)];
    if (certifyCode != 0) { // -1 because computer errors stored separately
        recentComputer++;
        dayComputer++;
    }
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&eotCode length:sizeof(long)];
    if (eotCode <= kLastEOTTypeDisplayed) {
        recentEOTs[eotCode]++;
        recentEOTTotal++;
        dayEOTs[eotCode]++;
        dayEOTTotal++;
    }
    newTrial = NO;
    lastEOTCode = eotCode;
    [eotHistory addEOT:eotCode];
    [self->percentTable reloadData];
    [self->trialTable reloadData];
    self->recentPlot.needsDisplay = self->dayPlot.needsDisplay = self->eotHistory.needsDisplay = YES;
    [self writeDayCounts];
}

@end
