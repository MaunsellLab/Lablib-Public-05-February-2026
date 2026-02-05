//
// SDTSummaryController.m
// Signal Detection 5
//
// Window with summary information trial events.
//
// Copyright 2006-2026. All rights reserved.
//

#define NoGlobals

#import "SDT.h"
#import "SDTSummaryController.h"

#define kEOTDisplayTimeS        1.0
#define kLastEOTTypeDisplayed   kEOTIgnored                // Count everything up to kEOTIgnored
#define kPlotBinsDefault        10
#define kTableRows              (kLastEOTTypeDisplayed + 6) // extra for blank rows, total, etc.
#define kTrialTableRows         9
#define kXTickSpacing           100

enum {kBlankRow0 = kLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

@implementation SDTSummaryController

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

- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn                     row:(int)rowIndex;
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
    long sIndex, nRemaining, repsPerSide, remainingTrials, doneTrials, oIndex;
    float oriChangeDeg, sampleOriDeg, testOriDeg;
    double timeLeftS;
    NSString *string;
    BlockStatus *pBS = &IDBlockStatus;
    TrialSide *pTS = &trial.trialSide[trial.correctLoc];
    
    static BOOL initialized = NO;
    
    initialized = (initialized | newTrial);
    
    
    // Do nothing if the data buffers have nothing in them
    if (tableColumn.identifier.intValue != 0) {
        return @"";
    }
    switch (row) {
        case 0:
            string = (trial.attentionType == kSelect) ? @"Selective Attention" : @"Attentional Effort";
            break;
        case 1:
            if (!initialized) {
                string = @" ";
            }
            else {
                string = [NSString stringWithFormat:@"%s trial %s %s %s %s %s",
                          newTrial ? "This" : "Last", trial.validTrial ? "valid" : "invalid",
                          trial.nonTargetTrial ? "non-target" : "target",
                          trial.stimTrial ? "with stimulation" : "",
                          trial.instructTrial ? "(instruction)" : "", trial.decoyTrial ? "(decoy)" : ""];
            }
            break;
        case 2:
            if (!initialized) {
                string = @" ";
            }
            else {
                oriChangeDeg = (trial.nonTargetTrial) ? 0.0 : pTS->oriChangeDeg;
                sampleOriDeg = pTS->oriDegs[kSampleStim];
                testOriDeg = pTS->oriDegs[kTestStim];
                string = [NSString stringWithFormat:@"%.*f%@ change (%.*f%@ - %.*f%@)",
                          [LLTextUtil precisionForValue:oriChangeDeg significantDigits:2], oriChangeDeg,
                          @"\xC2\xB0",
                          [LLTextUtil precisionForValue:sampleOriDeg significantDigits:2], sampleOriDeg,
                          @"\xC2\xB0",
                          [LLTextUtil precisionForValue:testOriDeg significantDigits:2],  testOriDeg,
                          @"\xC2\xB0"];
            }
            break;
        case 3:
            repsPerSide = pBS->repsPerSide;
            for (sIndex = nRemaining = 0; sIndex < pBS->numOri; sIndex++) {
                for (oIndex = 0; oIndex < 1; oIndex++) {
                    nRemaining += pBS->validRepsRemaining[oIndex][sIndex];
                    nRemaining += pBS->validStimRepsRemaining[oIndex][sIndex];
                    nRemaining += pBS->invalidRepsRemaining[oIndex][sIndex];
                    nRemaining += pBS->invalidStimRepsRemaining[oIndex][sIndex];
                }
            }
            string = [NSString stringWithFormat:@"Trial %ld of %ld (block has %ld stimulated, %ld invalid)",
                        repsPerSide - nRemaining + 1, repsPerSide, (pBS->validStimReps[0] + pBS->invalidStimReps[0]) * 2,
                       (pBS->invalidReps[0] + pBS->invalidStimReps[0]) * 2];
                      // * 4: 2 there is a non-match for every match, and there are two sides
            break;
        case 4:
            string = [NSString stringWithFormat:@"Side %ld of 2", pBS->sidesDone + 1];
            break;
        case 5:
            string = [NSString stringWithFormat:@"Block %ld of %ld", pBS->blocksDone + 1, pBS->blockLimit];
            break;
        case 6:
            for (sIndex = nRemaining = 0; sIndex < pBS->numOri; sIndex++) {
                for (oIndex = 0; oIndex < 1; oIndex++) {
                    nRemaining += pBS->validRepsRemaining[oIndex][sIndex];
                    nRemaining += pBS->validStimRepsRemaining[oIndex][sIndex];
                    nRemaining += pBS->invalidRepsRemaining[oIndex][sIndex];
                    nRemaining += pBS->invalidStimRepsRemaining[oIndex][sIndex];
                }
            }
            doneTrials = (pBS->blocksDoneSB * pBS->repsPerSide) + (pBS->repsPerSide - nRemaining);
            string = [NSString stringWithFormat:@"Super block: %ld (trials done %ld)", pBS->superBlock + 1, doneTrials];
            break;
        case 7:
            repsPerSide = pBS->repsPerSide;
            for (sIndex = nRemaining = 0; sIndex < pBS->numOri; sIndex++) {
                for (oIndex = 0; oIndex < 1; oIndex++) {
                    nRemaining += pBS->validRepsRemaining[oIndex][sIndex];
                    nRemaining += pBS->validStimRepsRemaining[oIndex][sIndex];
                    nRemaining += pBS->invalidRepsRemaining[oIndex][sIndex];
                    nRemaining += pBS->invalidStimRepsRemaining[oIndex][sIndex];
                }
            }
            remainingTrials =  MAX(0, (pBS->blockLimit - pBS->blocksDone) * repsPerSide * kLocations -
                                    (pBS->sidesDone + 1) * repsPerSide + nRemaining);
            doneTrials = pBS->blocksDone * repsPerSide * kLocations + pBS->sidesDone * repsPerSide +
                                    (repsPerSide - nRemaining);
            if (doneTrials == 0) {
                string = [NSString stringWithFormat:@"Trials done: %ld, Remaining: %ld stimuli", doneTrials, remainingTrials];
            }
            else {
                timeLeftS = ([LLSystemUtil getTimeS] - lastStartTimeS + accumulatedRunTimeS)
                                                    / doneTrials * remainingTrials;
                if (timeLeftS < 60.0) {
                    string = [NSString stringWithFormat:@"Trials done: %ld, Remaining: %ld stimuli (%.1f s)",
                                                  doneTrials, remainingTrials, timeLeftS];
                }
                else if (timeLeftS < 3600.0) {
                    string = [NSString stringWithFormat:@"Trials done: %ld, Remaining: %ld stimuli (%.1f m)",
                                                  doneTrials, remainingTrials, timeLeftS / 60.0];
                }
                else {
                    string = [NSString stringWithFormat:@"Trials done: %ld, Remaining: %ld stimuli (%.1f h)",
                                                  doneTrials, remainingTrials, timeLeftS / 3600.0];
                }
            }
            break;
            
        case 8:
            string = [NSString stringWithFormat:@"Delivered reward (ms): %ld", trial.rewardMS];
            break;
        default:
            string = NSLocalizedString(@"???", @"???");
            break;
    }
    return [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
}

// Methods related to data events follow:

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    [eventData getBytes:&IDBlockStatus length:sizeof(IDBlockStatus)];
}

- (void) dirChangeStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    [eventData getBytes:&stimParams length:sizeof(StimParams)];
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
    [percentTable reloadData];
    [trialTable reloadData];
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
    [eventData getBytes:&trial length:sizeof(TrialDesc)];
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

- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode;
    
    [eventData getBytes:&eotCode length:sizeof(long)];

    if (eotCode <= kLastEOTTypeDisplayed) {
        recentEOTs[eotCode]++;
        recentEOTTotal++;  
        dayEOTs[eotCode]++;
        dayEOTTotal++;  
    }
    newTrial = NO;
    [eotHistory addEOT:eotCode];
    [percentTable reloadData];
    [trialTable reloadData];
    dayPlot.needsDisplay = recentPlot.needsDisplay =  YES;
    [self writeDayCounts];
}
@end
