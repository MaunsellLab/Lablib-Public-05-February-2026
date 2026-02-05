//
// STCSummaryController.m
//
// Window with summary information trial events.
//
// Copyright 2018-2026 All rights reserved.
//

#define NoGlobals

#import "STCSummaryController.h"
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLVisualStimulus.h>

#define kEOTDisplayTimeS        1.0
#define kLastEOTTypeDisplayed   kEOTIgnored                // Count everything up to kEOTIgnored
#define kPlotBinsDefault        10
#define kTableRows              (kLastEOTTypeDisplayed + 6) // extra for blank rows, total, etc.
#define kTrialTableRows         5
#define kXTickSpacing           100

enum {kBlankRow0 = kLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

@interface STCSummaryController()

@property long acquireN;
@property float acquireTimeS;
@property float lastAcquireTimeS;
@property long oldSubjectNumber;
@property QuestResults qResults;
@property float rewardUL;
@property float sumAcquireTimeS;

@end

@implementation STCSummaryController {

    BlockStatus     blockStatus;
    long            lastEOTCode;
    TrialDesc       trial;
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
                string = [NSString stringWithFormat:@"%ld", self->dayEOTTotal];
            }
            else if (row == kRewardsRow) {
                string = [NSString stringWithFormat:@"%ld", dayEOTs[kEOTCorrect]];
            }
            else if (self->dayEOTTotal == 0) {
                string = @" ";
            }
            else if (row == kComputerRow) {        // row reserved for computer failures
                string = [NSString stringWithFormat:@"%ld", self->dayComputer];
            }
            else {
               string = [NSString stringWithFormat:@"%ld%%", 
                         (long)round(dayEOTs[kLastEOTTypeDisplayed - row] * 100.0 / self->dayEOTTotal)];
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
            string = NSLocalizedString(@"", @"Unknown string");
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
    NSAttributedString *cellContents;
    NSString *string = @"";
    static BOOL initialized = NO;
    
    initialized = (initialized | newTrial);

// Do nothing if the data buffers have nothing in them

    if (tableColumn.identifier.intValue != 0) {
        return string;
    }
    if (initialized) {
        switch (row) {
            case 0:                     // description of current/last trial
                string = [NSString stringWithFormat:@"%@ trial", newTrial ? @"This" : @"Last"];
                if (trial.stimulusType == kGaborType) {
                    string = [string stringByAppendingString:[NSString stringWithFormat:@" %.0ld%% contrast",
                            trial.contrastPC]];
                }
                else {
                    string = [string stringByAppendingString:[NSString stringWithFormat:@" %.3f mW optical",
                            trial.optiPowerMW]];
                }
                if (!newTrial && self.rewardUL > 0) {
                    string = [string stringByAppendingString:[NSString stringWithFormat:@" (reward %.2f µL)",
                            self.rewardUL]];
                }
                break;
            case 1:
                string = [NSString stringWithFormat:@"Trial %ld of %ld", self.qResults.trials + 1,
                                            [[NSUserDefaults standardUserDefaults] integerForKey:kSTCTrialLimitKey]];
                break;
            case 4:
                if (self.acquireN > 0) {
                    string = [NSString stringWithFormat:@"Settle Time %.1f s, Average %.1f s (n = %ld)",
                              newTrial ? self.lastAcquireTimeS : self.acquireTimeS,
                              self.sumAcquireTimeS / self.acquireN, self.acquireN];
                }
                break;
            case 2:     // fall through
            case 3:
            default:
                break;
        }
    }
    cellContents = [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
    return cellContents;
}

// MARK: Lablib event handlers

- (void)acquireTimeS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_acquireTimeS length:sizeof(float)];
}

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
}

- (void)leverDown:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [symbolView setLeverState:kSymbolOn];
}

- (void)leverUp:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [symbolView setLeverState:kSymbolOff];
}

- (void)lickStartTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [symbolView setLickState:kSymbolOn];
}

- (void)lickEndTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [symbolView setLickState:kSymbolOff];
}

- (void)questResults:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_qResults length:sizeof(QuestResults)];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    _qResults.trials = self.sumAcquireTimeS = self.acquireN = self.acquireTimeS = self.lastAcquireTimeS = 0;
    [super reset:eventData eventTime:eventTime];
}

- (void)reward:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_rewardUL length:sizeof(float)];
}

- (void)startPrestim:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    self.acquireN++;
    self.sumAcquireTimeS += self.acquireTimeS;
}

- (void)stimulusOffTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [symbolView setVisualStimState:kSymbolOff optoStimState:kSymbolBlank];
}

- (void)stimulusOnTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    if (trial.stimulusType == kGaborType) {
        [symbolView setVisualStimState:kSymbolOn optoStimState:kSymbolBlank];
    }
    else {
        [symbolView setVisualStimState:kSymbolBlank optoStimState:kSymbolOn];
    }
}

- (void)subjectNumber:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long newSubjectNumber;

    [eventData getBytes:&newSubjectNumber length:sizeof(long)];
    if (newSubjectNumber != self.oldSubjectNumber) {
        self.oldSubjectNumber = newSubjectNumber;
        self->dayEOTTotal = self->dayComputer = 0;
        for (long eot = 0; eot < kEOTTypes; eot++) {
            dayEOTs[eot] = 0;
        }
        [self reset:eventData eventTime:eventTime];             // reset the recent counters as well
    }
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
        case kTaskIdle:
            [symbolView setLickState:kSymbolBlank];
            [symbolView setLeverState:kSymbolBlank];
            break;
    }
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&trial length:sizeof(TrialDesc)];
    newTrial = YES;
    [self->trialTable reloadData];
    [self->percentTable reloadData];
    [self->symbolView setVisualStimState:kStimOff optoStimState:kSymbolBlank];
    self.lastAcquireTimeS = self.acquireTimeS;
    self.acquireTimeS = self.rewardUL = 0;
    if (trial.stimulusType == kGaborType) {
        [symbolView setVisualStimState:kSymbolOff optoStimState:kSymbolBlank];
    }
}

- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long certifyCode; 
    
    [eventData getBytes:&certifyCode length:sizeof(long)];
    if (certifyCode != 0L) { // -1 because computer errors stored separately
        recentComputer++;  
        self->dayComputer++;
    }
    // We clear the symbolView here, because the stimulus is always off by trialCertify and the
    // trialEnd event is deferred to after punish times. It might not get cleared if
    [symbolView setVisualStimState:kSymbolBlank optoStimState:kSymbolBlank];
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
        self->dayEOTTotal++;
    }
    newTrial = NO;
    [eotHistory addEOT:eotCode];
    [self->percentTable reloadData];
    [self->trialTable reloadData];
    self->dayPlot.needsDisplay = self->recentPlot.needsDisplay = YES;
    [self writeDayCounts];
}

@end
