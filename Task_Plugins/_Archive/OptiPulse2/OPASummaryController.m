//
//  OPASummaryController.m
//  Experiment
//
//  Window with summary information trial events.
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#define NoGlobals

#import "OPASummaryController.h"

#define kEOTDisplayTimeS        1.0
#define kLastEOTTypeDisplayed   kEOTIgnored                // Count everything up to kEOTIgnored
#define kPlotBinsDefault        10
#define kTableRows                (kLastEOTTypeDisplayed + 6) // extra for blank rows, total, etc.
#define kTrialTableRows            5
#define kXTickSpacing            100

enum {kBlankRow0 = kLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

#define kOPASummaryAutosaveKey       @"OPASummaryAutosave"
#define kOPASummaryWindowVisibleKey  @"OPASummaryWindowVisible"

#define kOPASummaryWindowBrokeKey    @"OPASummaryWindowBroke"
#define kOPASummaryWindowComputerKey @"OPASummaryWindowComputer"
#define kOPASummaryWindowCorrectKey  @"OPASummaryWindowCorrect"
#define kOPASummaryWindowFailedKey   @"OPASummaryWindowFailed"
#define kOPASummaryWindowIgnoredKey  @"OPASummaryWindowIgnored"
#define kOPASummaryWindowTotalKey    @"OPASummaryWindowTotal"
#define kOPASummaryWindowWrongKey    @"OPASummaryWindowWrong"

@implementation OPASummaryController

float rewardUL;

- (void)dealloc;
{
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:[self.window isVisible]]
                                                                            forKey:kOPASummaryWindowVisibleKey];
}
    
- (instancetype)init;
{
    if ((self = [super initWithWindowNibName:@"OPASummaryController" defaults:[NSUserDefaults standardUserDefaults]]) != nil) {
        [percentTable reloadData];
        fontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentRight tailIndex:-12];
        labelFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentRight tailIndex:0];
        leftFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentLeft tailIndex:0];
        [dayPlot setData:dayEOTs];
        [recentPlot setData:recentEOTs];
    
        lastEOTCode = -1;
    }
    return self;
}

- (NSString *)keyForSubject:(NSString *)keyBase;
{
    return [NSString stringWithFormat:@"%@%ld", keyBase, subjectNumber];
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
                    string = @"Total:";
                    break;
                case kRewardsRow:
                    string = @"Rewards:";
                    break;
                case kComputerRow:                    // row for computer failures
                    string = @"Computer:";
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
            string = @"???";
            break;
    }
    return [[NSAttributedString alloc] initWithString:NSLocalizedString(string, nil) attributes:attr];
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
            [cell setBackgroundColor:[NSColor lightGrayColor]];
        }
        else {
            [cell setBackgroundColor:[NSColor whiteColor]];
        }
    }
}

- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    long sIndex, dIndex, nRemaining, column, remainingTrials, doneTrials;
    double timeLeftS;
    NSAttributedString *cellContents;
    NSString *string, *whichString, *rewardString;
    BlockStatus *pBS = &blockStatus;
    
    static BOOL initialized = NO;
    
    initialized = (initialized | newTrial);

// Do nothing if the data buffers have nothing in them

    if ((column = tableColumn.identifier.intValue) != 0) {
        return @"";
    }
    switch (row) {
        case 0:
            if (!initialized) {
                string = @" ";
            }
            else {
                if (newTrial) {
                    whichString = @"This";
                    rewardString = @"";
                }
                else {
                    whichString = @"Last";
                    rewardString = (lastEOTCode != kEOTCorrect) ? @"" :
                                                    [NSString stringWithFormat:@" (%.1f µl)", rewardUL];
                }
                if (trial.visualStimType == kGaborType) {
                    string = [NSString stringWithFormat:@"%@ trial %.0f%% contrast %@%@", whichString,
                        trial.visualStimValue, (trial.delayIndex == 0) ? @"" :
                        [NSString stringWithFormat:@", delay %ld ms", trial.delayMS], rewardString];
                }
                else {
                    string = [NSString stringWithFormat:@"%@ trial %.1f mW %@%@", whichString,
                          trial.visualStimValue, (trial.delayIndex == 0) ? @"" : [NSString stringWithFormat:
                          @", delay %ld ms", trial.delayMS], rewardString];
                }
            }
            break;
        case 1:
            for (sIndex = nRemaining = 0; sIndex < pBS->numVisualStim; sIndex++) {
                for (dIndex = 0; dIndex < pBS->numDelays; dIndex++) {
                    nRemaining += pBS->repsRemainingEachValue[sIndex][dIndex];
                }
            }
            string = [NSString stringWithFormat:@"Trial %ld of %ld",
                      pBS->repsPerBlock - nRemaining + 1, pBS->repsPerBlock];
            break;
        case 2:
            string = [NSString stringWithFormat:@"Block %ld of %ld", pBS->blocksDone + 1, pBS->blockLimit];
            break;
        case 3:
            string = @"";
            break;
        case 4:
            for (sIndex = nRemaining = 0; sIndex < pBS->numVisualStim; sIndex++) {
                for (dIndex = 0; dIndex < pBS->numDelays; dIndex++) {
                    nRemaining += pBS->repsRemainingEachValue[sIndex][dIndex];
                }
            }
            remainingTrials =  MAX(0, (pBS->blockLimit - pBS->blocksDone) * pBS->repsPerBlock - nRemaining);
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
            string = @"???";
            break;
    }
    cellContents = [[NSAttributedString alloc] initWithString:NSLocalizedString(string, nil) attributes:leftFontAttr];
    return cellContents;
}

- (void) windowDidLoad;
{
    [self.window setFrameUsingName:kOPASummaryAutosaveKey];                   // Needed when opened a second time
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kOPASummaryWindowVisibleKey]) {
        [self.window makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    }
    [super windowDidLoad];
}

// Methods related to data events follow:

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
}

- (void)leverDown:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    symbolView.leverState = kSymbolOn;
    [self->symbolView setNeedsDisplay:YES];
}

- (void)leverUp:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    symbolView.leverState = kSymbolOff;
    [self->symbolView setNeedsDisplay:YES];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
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
    dispatch_async(dispatch_get_main_queue(), ^{
        [self->percentTable reloadData];
        [self->trialTable reloadData];
    });
}

- (void)rewardUL:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&rewardUL length:sizeof(rewardUL)];
}

- (void)stimulusOnTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [symbolView setRedState:(trial.delayIndex == 0) ? kSymbolBlank:kSymbolOn blueState:kSymbolOn];
}

// Respond to a new subject by either clearing the day counts or reading existing day counts for the new subject.
// We need to pause (sleep) briefly before doing this, because sometimes the subjectNumber event gets posted long
// before all the other changes have been made to standardUserDefaults.  Waiting a second or so seems to do the
// trick

- (void)subjectNumber:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    double timeNow, timeStored;
    static long lastSubjectNumber = -1;

    [eventData getBytes:&subjectNumber length:sizeof(long)];
    if (subjectNumber == lastSubjectNumber) {
        return;
    }
    timeStored = [[NSUserDefaults standardUserDefaults] floatForKey:kOPASavedDate];
    timeNow = [NSDate timeIntervalSinceReferenceDate];
    if (timeNow - timeStored >= 12 * 60 * 60) {            // More than 12 h old?
        dayEOTs[kEOTBroke] = dayEOTs[kEOTCorrect] = dayEOTs[kEOTFailed] = dayEOTs[kEOTIgnored] = dayEOTs[kEOTWrong] = 0;
        dayEOTTotal = dayComputer = 0;

    }
    else {
        sleep(1.0);                                     // msut wait (see note above)
        dayEOTs[kEOTBroke] = [[NSUserDefaults standardUserDefaults] integerForKey:kOPASummaryWindowBrokeKey];
        dayEOTs[kEOTCorrect] = [[NSUserDefaults standardUserDefaults] integerForKey:kOPASummaryWindowCorrectKey];
        dayEOTs[kEOTFailed] = [[NSUserDefaults standardUserDefaults] integerForKey:kOPASummaryWindowFailedKey];
        dayEOTs[kEOTIgnored] = [[NSUserDefaults standardUserDefaults] integerForKey:kOPASummaryWindowIgnoredKey];
        dayEOTs[kEOTWrong] = [[NSUserDefaults standardUserDefaults] integerForKey:kOPASummaryWindowWrongKey];
        dayEOTTotal = [[NSUserDefaults standardUserDefaults] integerForKey:kOPASummaryWindowTotalKey];
        dayComputer = [[NSUserDefaults standardUserDefaults] integerForKey:kOPASummaryWindowComputerKey];
    }
    lastSubjectNumber = subjectNumber;
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&taskMode length:sizeof(long)];
    switch (taskMode) {
        default:
            break;
        case kTaskRunning:
            lastStartTimeS = [LLSystemUtil getTimeS];
            break;
        case kTaskStopping:
            accumulatedRunTimeS += [LLSystemUtil getTimeS] - lastStartTimeS;
            break;
        case kTaskIdle:
            symbolView.leverState = kSymbolBlank;
            dispatch_async(dispatch_get_main_queue(), ^{
                [self->symbolView setNeedsDisplay:YES];
            });
            break;
    }
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&trial length:sizeof(TrialDesc)];
    newTrial = YES;
    dispatch_async(dispatch_get_main_queue(), ^{
        [self->trialTable reloadData];
        [self->percentTable reloadData];
        [self->symbolView setRedState:(self->trial.delayIndex == 0) ? kSymbolBlank : kSymbolOff blueState:kSymbolOff];
    });
}

- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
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
    dispatch_async(dispatch_get_main_queue(), ^{
        [self->percentTable reloadData];
        [self->trialTable reloadData];
        [self->dayPlot setNeedsDisplay:YES];
        [self->recentPlot setNeedsDisplay:YES];
    });
    [symbolView setRedState:kSymbolBlank blueState:kSymbolBlank];

    // Save the day counts (in case the subject gets changed

    [[NSUserDefaults standardUserDefaults] setFloat:[NSDate timeIntervalSinceReferenceDate] forKey:kOPASavedDate];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTBroke] forKey:kOPASummaryWindowBrokeKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTCorrect] forKey:kOPASummaryWindowCorrectKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTFailed] forKey:kOPASummaryWindowFailedKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTIgnored] forKey:kOPASummaryWindowIgnoredKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTWrong] forKey:kOPASummaryWindowWrongKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTTotal forKey:kOPASummaryWindowTotalKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayComputer forKey:kOPASummaryWindowComputerKey];
}

@end
