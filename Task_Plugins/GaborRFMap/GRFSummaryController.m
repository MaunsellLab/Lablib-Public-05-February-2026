//
// GRFSummaryController.m
//
// Window with summary information trial events.
//
// Copyright 2006-2026. All rights reserved.

#define NoGlobals

#import "GRFSummaryController.h"
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLSystemUtil.h>

#define kEOTDisplayTimeS        1.0
#define kLastEOTTypeDisplayed   kEOTIgnored                 // Count everything up to kEOTIgnored
#define kPlotBinsDefault        10
#define kTrialTableRows         8
#define kXTickSpacing           100

enum {kBlankRow0 = kLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow, kTableRows};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};
NSString *eotStrings[] = {@"Correct", @"Early", @"Failed", @"Broke", @"Ignored"};

@interface GRFSummaryController()

@property long lastEOTCode;

@property TrialDesc trial;

@end

@implementation GRFSummaryController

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
    return (tableView == trialTable) ? kTrialTableRows :kTableRows;
}

// Return an NSAttributedString for a cell in the percent performance table

- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row {

    NSString *string;
    NSDictionary *attr = fontAttr;

    if (row == kBlankRow0 || row == kBlankRow1) {        // the blank rows
        return @" ";
    }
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
    if (tableView != percentTable) {
        return;
    }
    long column = tableColumn.identifier.intValue;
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
        if (!newTrial && (self.lastEOTCode == (kLastEOTTypeDisplayed - rowIndex))) {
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
    long index, repsDone, repsPerSide, remainingStim, doneStim;
    NSAttributedString *cellContents;
    NSString *string;
    BlockStatus *pBS = &blockStatus;
    MappingBlockStatus *pMBS = &mappingBlockStatus;
    
    static BOOL initialized = NO;
    
    initialized = (initialized | newTrial);

// Do nothing if the data buffers have nothing in them

    if (tableColumn.identifier.intValue != 0) {
        return @"";
    }
    switch (row) {
        case 1:
        case 4:
            string = @"";
            break;
        case 0:
            if (!initialized) {
                string = @" ";
            }
            else {
                if (self.trial.catchTrial) {
                    string = [NSString stringWithFormat:@"%s trial catch trial", newTrial ? "This" : "Last"];
                }
                else if (self.trial.instructTrial) {
                    string = [NSString stringWithFormat:@"%s trial %.*f\u00B0 change instruction",
                            newTrial ? "This" : "Last",
                            (int)[LLTextUtil precisionForValue:self.trial.orientationChangeDeg significantDigits:2],
                            self.trial.orientationChangeDeg];
                }
                else {
                    string = [NSString stringWithFormat:@"%s trial %.*f\u00B0 change",
                            newTrial ? "This" : "Last",
                            (int)[LLTextUtil precisionForValue:self.trial.orientationChangeDeg significantDigits:2],
                            self.trial.orientationChangeDeg];
                }
            }
            break;
        case 2:
            repsPerSide = repsDone = 0;
            for (index = 0; index < pBS->changes; index++) {
                repsPerSide += pBS->validReps[index] + pBS->invalidReps[index];
                repsDone += pBS->validRepsDone[index] + pBS->invalidRepsDone[index];
            }
            string = [NSString stringWithFormat:@"Task Trial %ld of %ld", repsDone + 1, repsPerSide];
            break;
        case 3: 
            string = [NSString stringWithFormat:@"Block %ld", pBS->blocksDone + 1];
            break;
        case 5:
            string = [NSString stringWithFormat:@"Mapping Stimulus %ld of %ld",
                    mappingBlockStatus.stimDone + 1, mappingBlockStatus.stimLimit];
            break;
        case 6:
            string = [NSString stringWithFormat:@"Block %ld of %ld", pMBS->blocksDone + 1, pMBS->blockLimit];
            break;
        case 7:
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
                double timeLeftS = ([LLSystemUtil getTimeS] - lastStartTimeS + accumulatedRunTimeS)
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

// MARK: Lablib event handlers

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
}

- (void)dirChangeStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&stimParams length:sizeof(StimParams)];
}

- (void)mappingBlockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&mappingBlockStatus length:sizeof(MappingBlockStatus)];
    [self->trialTable reloadData];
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
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime {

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

- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode;
    
    [eventData getBytes:&eotCode length:sizeof(long)];
    self.lastEOTCode = eotCode;
    if (eotCode <= kLastEOTTypeDisplayed) {
        recentEOTs[eotCode]++;
        recentEOTTotal++;  
        dayEOTs[eotCode]++;
        dayEOTTotal++;  
    }
    newTrial = NO;
    [eotHistory addEOT:eotCode];
    [self->trialTable reloadData];
    [self->percentTable reloadData];
    self->recentPlot.needsDisplay = self->dayPlot.needsDisplay = YES;
    [self writeDayCounts];
}

- (void) trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_trial length:sizeof(TrialDesc)];
    newTrial = YES;
    [self->trialTable reloadData];
    [self->percentTable reloadData];
}

@end
