//
// MSSummaryController.m
//
// Window with summary information trial events.
//
// Copyright 2006-2024. All rights reserved.
//

#define NoGlobals

#import "MSSummaryController.h"
#import "MS.h"

#define kEOTDisplayTimeS        1.0
#define kLastEOTTypeDisplayed   kEOTIgnored                // Count everything up to kEOTIgnored
#define kPlotBinsDefault        10
#define kTableRows              (kLastEOTTypeDisplayed + 7) // extra for blank rows, total, etc.
#define kTrialTableRows         7
#define kXTickSpacing           100

enum {kBlankRow0 = kLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kMisdirectedRow, kRewardsRow, kTotalRow};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

NSString *MSSummaryWindowBrokeKey = @"MSSummaryWindowBroke";
NSString *MSSummaryWindowComputerKey = @"MSSummaryWindowComputer";
NSString *MSSummaryWindowCorrectKey = @"MSSummaryWindowCorrect";
NSString *MSSummaryWindowDateKey = @"MSSummaryWindowDate";
NSString *MSSummaryWindowFailedKey = @"MSSummaryWindowFailed";
NSString *MSSummaryWindowIgnoredKey = @"MSSummaryWindowIgnored";
NSString *MSSummaryWindowMisdirectedKey = @"MSSummaryWindowMisdirected";
NSString *MSSummaryWindowTotalKey = @"MSSummaryWindowTotal";
NSString *MSSummaryWindowWrongKey = @"MSSummaryWindowWrong";

@interface MSSummaryController()
{
}
@property long lastEOTCode;
@property long lastReactTimeMS;
@property long lastRewardMS;

@end

@implementation MSSummaryController


- (id)initWithTask:(LLTaskPlugIn *)theTask;
{
    if ((self = [super initWithTask:theTask]) != nil) {
        self.countsKeys = [NSArray arrayWithObjects:
                    MSSummaryWindowBrokeKey, MSSummaryWindowCorrectKey, MSSummaryWindowFailedKey,
                    MSSummaryWindowIgnoredKey, MSSummaryWindowWrongKey, MSSummaryWindowTotalKey,
                    MSSummaryWindowMisdirectedKey, MSSummaryWindowComputerKey, nil];
        self.countsValues = [NSArray arrayWithObjects:
                    [NSValue valueWithPointer:&dayEOTs[kEOTBroke]],
                    [NSValue valueWithPointer:&dayEOTs[kEOTCorrect]],
                    [NSValue valueWithPointer:&dayEOTs[kEOTFailed]],
                    [NSValue valueWithPointer:&dayEOTs[kEOTIgnored]],
                    [NSValue valueWithPointer:&dayEOTs[kEOTWrong]],
                    [NSValue valueWithPointer:&dayEOTTotal],
                    [NSValue valueWithPointer:&dayMisdirected],
                    [NSValue valueWithPointer:&dayComputer], nil];
        [self readDayCounts];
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
    NSString *eotStrings[] = {@"Correct:", @"FA(Pre Targ):", @"Miss(No Sacc):", @"Broke:", @"Ignored:"}; // reversed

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
                    string = NSLocalizedString(@"Total:", @"Total");
                    break;
                case kRewardsRow:
                    string = NSLocalizedString(@"Rewards:", @"Rewards");
                    break;
                case kComputerRow:                    // row for computer failures
                    string = NSLocalizedString(@"Computer:", @"Computer");
                    break;
                case kMisdirectedRow:
                    string = NSLocalizedString(@"Misdirect:", @"Misdirect");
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
            else if (row == kMisdirectedRow) {
                string = [NSString stringWithFormat:@"%ld", dayMisdirected];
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
            else if (row == kMisdirectedRow) {
                string = [NSString stringWithFormat:@"%ld", recentMisdirected];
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
            string = NSLocalizedString(@"???", @"Unknown");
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
    if (tableView != percentTable) {
        return;
    }
    long column = tableColumn.identifier.intValue;
    if (column == kColorColumn) {                       // load the EOT colors into the color column
        [cell setDrawsBackground:YES];
        if (rowIndex <= kLastEOTTypeDisplayed) {
            [cell setBackgroundColor:[LLStandardDataEvents eotColor:kLastEOTTypeDisplayed - rowIndex]];
        }
        else {
            [cell setBackgroundColor:[NSColor whiteColor]];
        }
    }
    else {
        if (!newTrial && self.lastEOTCode >= 0 && self.lastEOTCode == (kLastEOTTypeDisplayed - rowIndex)) {
            [cell setBackgroundColor:[NSColor selectedControlColor]];
        }
        else {
            [cell setBackgroundColor:[NSColor whiteColor]];
        }
    }
}

- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    long totalRepsThisBlock;
    float azimuthDeg, elevationDeg;
    BlockStatus *pBS = &blockStatus;
    
    static BOOL initialized = NO;
    
    initialized = (initialized | newTrial);

    // Do nothing if the data buffers have nothing in them
    NSString *string = @" ";
    if (tableColumn.identifier.intValue != 0 || !initialized) {
        return string;
    }
    switch (row) {
        case 0:
            azimuthDeg = trial.azimuthDeg;
            elevationDeg = trial.elevationDeg;
            azimuthDeg = roundf(azimuthDeg*10)/10;      // round to the nearest tenth
            elevationDeg = roundf(elevationDeg*10)/10;
            string = [NSString stringWithFormat:@"%s trial %.*f%@ polar angle (%.*f%@, %.*f%@)",
                      newTrial ? "This" : "Last",
                      [LLTextUtil precisionForValue:trial.polarDeg significantDigits:2], trial.polarDeg, @"\xC2\xB0",
                      [LLTextUtil precisionForValue:azimuthDeg significantDigits:2], azimuthDeg, @"\xC2\xB0",
                      [LLTextUtil precisionForValue:elevationDeg significantDigits:2], elevationDeg, @"\xC2\xB0"];
            break;
        case 1:
            if (trial.redoingError) {
                string = [NSString stringWithFormat:@"Redoing an error trial."];
            }
            else if (trial.redoingIncomplete){
                string = [NSString stringWithFormat:@"Redoing an incomplete trial"];
            }
            else {
                string = [NSString stringWithFormat:@""];
            }
            break;
        case 2:
            string = trial.visuallyGuided ? [NSString stringWithFormat:@"Visually guided trial."] : @" ";
            break;
        case 3:
            totalRepsThisBlock = pBS->numPositions * (pBS->repsPerPosition + pBS->visualRepsPerPosition);
            string = [NSString stringWithFormat:@"Trial %ld of %ld", pBS->repsDone+1, totalRepsThisBlock];
            break;
        case 4:
            string = [NSString stringWithFormat:@"Block %ld", pBS->blocksDone + 1];
            break;
        case 5:
            if (self.lastReactTimeMS > 0) {
                string = [NSString stringWithFormat:@"Last Reaction Time: %ld", self.lastReactTimeMS];
            }
            break;
        case 6:
            if (self.lastRewardMS >= 0) {
                string = [NSString stringWithFormat:@"Last Reward: %ld", self.lastRewardMS];
            }
            break;
        default:
            string = NSLocalizedString(@"???", @"Unknown String");
            break;
    }
    return [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
}

// MARK: Lablib event handlers
//
- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
}

- (void) dirChangeStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    [eventData getBytes:&stimParams length:sizeof(StimParams)];
}

- (void)reactTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_lastReactTimeMS length:sizeof(long)];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long index;
    
    recentComputer = recentEOTTotal = recentEOTTotal = recentMisdirected = 0;
    self.lastRewardMS = self.lastReactTimeMS = -1;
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

- (void)reward:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    float fValue;
    [eventData getBytes:&fValue length:sizeof(float)];
    self.lastRewardMS = fValue;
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

- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long certifyCode; 
    
    [eventData getBytes:&certifyCode length:sizeof(long)];
    if (certifyCode != 0L) { // -1 because computer errors stored separately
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
    if (incompleteCode == kMisdirected) {
        recentMisdirected++;
        dayMisdirected++;
    }
    self.lastEOTCode = eotCode;
    newTrial = NO;
    [eotHistory addEOT:eotCode];
    [self->percentTable reloadData];
    [self->trialTable reloadData];
    dayPlot.needsDisplay = recentPlot.needsDisplay = YES;
    [self writeDayCounts];
}

- (void) trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&trial length:sizeof(TrialDesc)];
    newTrial = YES;
    [trialTable reloadData];
    [percentTable reloadData];
}

- (void)incompleteCode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&incompleteCode length:sizeof(long)];
}

@end
