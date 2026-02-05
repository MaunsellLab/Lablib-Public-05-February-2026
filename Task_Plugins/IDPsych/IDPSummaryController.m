//
// IDPSummaryController.m
//
// Window with summary information trial events.
//
// Copyright 2006-2026. All rights reserved.

#define NoGlobals

#import "IDPSummaryController.h"
#import "IDPUtilities.h"
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLSettingsController.h>
#import <Lablib/LLStaircase.h>
#import <Lablib/LLRandomDots.h>

#define kTrialTableRows 5
#define kEOTEarly       kEOTQuit

enum {kBlankRow0 = kMaxNumEOTDisplayed, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow, kTableRows};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};
NSString *eotStrings[] = {@"Correct", @"Distract.", @"Failed", @"Broke", @"Ignored"};
NSString *displayedEOTNames[kMaxNumEOTDisplayed] = {@"Correct", @"Distract.", @"Failed", @"Broke", @"Ignored", @"Early"};

@interface IDPSummaryController()

@property long lastEOTCode;
@property long reactTimeMS;
@property float rewardMS;
@property TrialDesc trial;

@end

@implementation IDPSummaryController {
 
    long    numTrials[kNumLocations];
    long    numSelected[kNumLocations];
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
                    string = [NSString stringWithFormat:@"%@:", displayedEOTNames[kMaxNumEOTDisplayed - row - 1]];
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
                    string = @"";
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
        if (!newTrial && (self.lastEOTCode == (rowIndex))) {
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
    NSAttributedString *cellContents;
    float count;
    NSString *string;
    NSString *arrowChangeString[] = {@"\u2798", @"\u279a", @"\u2799"};                  // NE, SE, E
    
    static BOOL initialized = NO;
    
    initialized = (initialized | newTrial);
    if (tableColumn.identifier.intValue != 0) { // Do nothing if the data buffers have nothing in them
        return @"";
    }
    string = @" ";
    switch (row) {
        case 0:
            if (initialized) {
                NSString *fixedCohString = [NSString stringWithFormat:@"%.0f%%", self.trial.baseCohPC];
                StepDir arrowIndex = self.trial.stepDir;
                NSString *changeCohString = [NSString stringWithFormat:@"%.0f%% %@ %.0f%%",
                                            self.trial.baseCohPC, arrowChangeString[arrowIndex], self.trial.stepCohPC];
                string = [NSString stringWithFormat:@"%s trial %@ and %@",
                          newTrial ? "This" : "Last",
                          self.trial.changeLoc == kDotsLeft ? changeCohString : fixedCohString,
                          self.trial.changeLoc == kDotsLeft ? fixedCohString : changeCohString];
            }
            break;
        case 1:
            if (!newTrial && self.reactTimeMS > 0 && self.reactTimeMS < 10000) {
                string = [NSString stringWithFormat:@"   Reaction time %ld ms, %@", self.reactTimeMS,
                    (self.rewardMS == 0) ? @"No reward" : [NSString stringWithFormat:@"Reward %.0f ms", self.rewardMS]];
            }
            break;
        case 3:
            count = numTrials[kDotsRight] + numTrials[kDotsLeft];
            if (count < 1) {
                string = @"";
            }
            else {
                string = [NSString stringWithFormat:@" R Bias %.2f (Changes: %.2f, Choices: %.2f)",
                            numSelected[kDotsRight] / count - numTrials[kDotsRight] / count,
                            numTrials[kDotsRight] / count, numSelected[kDotsRight] / count];
            }
            break;
        case 2:
        case 4:
            break;
       default:
            string = NSLocalizedString(@"???", @"Unknown String");
            break;
    }
    cellContents = [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
    return cellContents;
}

// MARK: Lablib event handlers

- (void)randomDots:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    RandomDots theDots;
    
    [eventData getBytes:&theDots length:sizeof(RandomDots)];
    [self->trialTable reloadData];
    [self->percentTable reloadData];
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
    numTrials[kDotsLeft] = numTrials[kDotsRight] = numSelected[kDotsLeft] = numSelected[kDotsRight] = 0;
    [super reset:eventData eventTime:eventTime];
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

- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long certifyCode; 
    
    [eventData getBytes:&certifyCode length:sizeof(long)];
    if (certifyCode != 0) { // -1 because computer errors stored separately
        recentComputer++;  
        dayComputer++;  
    }
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_trial length:sizeof(TrialDesc)];
    newTrial = YES;
    self.rewardMS = 0;
    self.reactTimeMS = LONG_MIN;
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    EOTType eotCode;
    [eventData getBytes:&eotCode length:sizeof(long)];
    self.lastEOTCode = kMaxNumEOTDisplayed - eotCode - 1;
    if (eotCode >= 0) {
        if (eotCode == kEOTCorrect || eotCode == kEOTWrong) {
            numTrials[self.trial.changeLoc]++;
            numSelected[(self.trial.changeLoc + eotCode) % kNumLocations]++;
        }
        recentEOTs[eotCode]++;
        recentEOTTotal++;
        dayEOTs[eotCode]++;
        dayEOTTotal++;
        [eotHistory addEOT:eotCode];
        [dayPlot setNeedsDisplay:YES];
        [recentPlot setNeedsDisplay:YES];
        [self writeDayCounts];
    }
    newTrial = NO;
    [percentTable reloadData];
    [trialTable reloadData];
}

@end
