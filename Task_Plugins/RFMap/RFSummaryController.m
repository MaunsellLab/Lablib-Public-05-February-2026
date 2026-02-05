//
// RFSummaryController.m
//
// Window with summary information trial events.
//
// Copyright 2004-2026 All rights reserved.
//

#define NoGlobals

#import "RFSummaryController.h"
#import "RF.h"
#import "RFMapUtilityFunctions.h"
#import <Lablib/LLSystemUtil.h>

#define kLastEOTTypeDisplayed   kEOTIgnored        // Count everything up to kEOTIgnored
#define kTableRows                (kLastEOTTypeDisplayed + 6) // extra for blank rows, total, etc.

typedef NS_ENUM(unsigned int, RFRowType) {kBlankRow0 = kLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow};
typedef NS_ENUM(unsigned int, RFColumnType) {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

@implementation RFSummaryController {

    long            blockLimit;
    long            blocksDone;
    long            eotCode;
    long            lastEOTCode;
    StimParams      stimParams[kStimTypes];
    long            stimulusType;
    long            trialsDoneThisBlock;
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
            string = @"???";
            break;
    }
    return [[NSAttributedString alloc] initWithString:NSLocalizedString(string, nil) attributes:attr];
}


- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row {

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

- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row {

    NSString *string;

    // Do nothing if the data buffers have nothing in them
    if (tableColumn.identifier.intValue != 0 || stimulusType < 0) {
        return @"";
    }
    if (row == 0) {
        string = [NSString stringWithFormat:@"%s Stimulation", (stimulusType == kBarStimulus) ? "Bar" : "Gabor"];
    }
    else {
        string = @" ";
    }
    return [[NSAttributedString alloc] initWithString:NSLocalizedString(string, nil) attributes:leftFontAttr];
}

//- (void) windowDidLoad {
//    
//    [self.window setFrameUsingName:RFSummaryAutosaveKey];            // Needed when opened a second time
//    if ([[NSUserDefaults standardUserDefaults] boolForKey:RFSummaryWindowVisibleKey]) {
//        [self.window makeKeyAndOrderFront:self];
//    }
//    else {
//        [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
//    }
//    
//    [percentTable reloadData];
//    [super windowDidLoad];
//}
//
//- (BOOL) windowShouldClose:(NSNotification *)aNotification;
//{
//    [self.window orderOut:self];
//    [[NSUserDefaults standardUserDefaults] setBool:NO forKey:RFSummaryWindowVisibleKey];
//    [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
//    return NO;
//}

// MARK: Lablib event handlers

//- (void)blockLimit:(NSData *)eventData eventTime:(NSNumber *)eventTime {
//
//    [eventData getBytes:&blockLimit length:sizeof(long)];
//}
//
//- (void) blocksDone:(NSData *)eventData eventTime:(NSNumber *)eventTime {
//
//    [eventData getBytes:&blocksDone length:sizeof(long)];
//}
//
//- (void) blockTrialsDone:(NSData *)eventData eventTime:(NSNumber *)eventTime {
//
//    [eventData getBytes:&trialsDoneThisBlock length:sizeof(long)];
//}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {
    
    long index;
    
    recentComputer = recentEOTTotal = 0;
    for (index = 0; index <= kLastEOTTypeDisplayed; index++) {
        recentEOTs[index] = 0;
    }
    stimulusType = -1;                            // mark ourselves empty of data
    accumulatedRunTimeS = 0;
    if (taskMode == kTaskRunning) {
        lastStartTimeS = [LLSystemUtil getTimeS];
    }
    [eotHistory reset];
    [self->percentTable reloadData];
    [self->trialTable reloadData];
    recentPlot.needsDisplay = eotHistory.needsDisplay = YES;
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

- (void)stimulusType:(NSData *)eventData eventTime:(NSNumber *)eventTime
{
    [eventData getBytes:&stimulusType length:sizeof(long)];
    newTrial = YES;
    [trialTable reloadData];
    [percentTable reloadData];
}

- (void) trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long certifyCode; 
    
    [eventData getBytes:&certifyCode length:sizeof(long)];
    if (certifyCode != 0L) { // -1 because computer errors stored separately
        recentComputer++;  
        dayComputer++;  
    }
}

- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    [eventData getBytes:&eotCode length:sizeof(long)];
    if (eotCode <= kLastEOTTypeDisplayed) {
        recentEOTs[eotCode]++;
        recentEOTTotal++;  
        dayEOTs[eotCode]++;
        dayEOTTotal++;  
        [eotHistory addEOT:eotCode];
    }
    newTrial = NO;
    lastEOTCode = eotCode;
    [percentTable reloadData];
    [trialTable reloadData];
    recentPlot.needsDisplay = dayPlot.needsDisplay = YES;
    [self writeDayCounts];
}

@end
