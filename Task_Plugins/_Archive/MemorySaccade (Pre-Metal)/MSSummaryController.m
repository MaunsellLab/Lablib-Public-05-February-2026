//
//  MSSummaryController.m
//  Experiment
//
//  Window with summary information trial events.
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#define NoGlobals

#import "MSSummaryController.h"
#import "MS.h"

#define kEOTDisplayTimeS        1.0
#define kLastEOTTypeDisplayed   kEOTIgnored                // Count everything up to kEOTIgnored
#define kPlotBinsDefault        10
#define kTableRows                (kLastEOTTypeDisplayed + 7) // extra for blank rows, total, etc.
#define kTrialTableRows            6
#define    kXTickSpacing            100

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

@implementation MSSummaryController

- (void)dealloc;
{
    [[NSUserDefaults standardUserDefaults] setFloat:[NSDate timeIntervalSinceReferenceDate] forKey:MSSummaryWindowDateKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTBroke] forKey:MSSummaryWindowBrokeKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTCorrect] forKey:MSSummaryWindowCorrectKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTFailed] forKey:MSSummaryWindowFailedKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTIgnored] forKey:MSSummaryWindowIgnoredKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTs[kEOTWrong] forKey:MSSummaryWindowWrongKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayEOTTotal forKey:MSSummaryWindowTotalKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayMisdirected forKey:MSSummaryWindowMisdirectedKey];
    [[NSUserDefaults standardUserDefaults] setInteger:dayComputer forKey:MSSummaryWindowComputerKey];
//
//    [fontAttr release];
//    [labelFontAttr release];
//    [leftFontAttr release];
//    [super dealloc];
}
    
- (instancetype)init;
{
    double timeNow, timeStored;
    
    if ((self = [super initWithWindowNibName:@"MSSummaryController" defaults:[NSUserDefaults standardUserDefaults]]) != nil) {
        [percentTable reloadData];
        fontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentRight tailIndex:-12];
//        [fontAttr retain];
        labelFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentRight tailIndex:0];
//        [labelFontAttr retain];
        leftFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentLeft tailIndex:0];
//        [leftFontAttr retain];

        [dayPlot setData:dayEOTs];
        [recentPlot setData:recentEOTs];
    
        lastEOTCode = -1;
        
        timeStored = [[NSUserDefaults standardUserDefaults] floatForKey:MSSummaryWindowDateKey];
        timeNow = [NSDate timeIntervalSinceReferenceDate];
        if (timeNow - timeStored < 12 * 60 * 60) {            // Less than 12 h old?
            dayEOTs[kEOTBroke] = [[NSUserDefaults standardUserDefaults] integerForKey:MSSummaryWindowBrokeKey];
            dayEOTs[kEOTCorrect] = [[NSUserDefaults standardUserDefaults] integerForKey:MSSummaryWindowCorrectKey];
            dayEOTs[kEOTFailed] = [[NSUserDefaults standardUserDefaults] integerForKey:MSSummaryWindowFailedKey];
            dayEOTs[kEOTIgnored] = [[NSUserDefaults standardUserDefaults] integerForKey:MSSummaryWindowIgnoredKey];
            dayEOTs[kEOTWrong] = [[NSUserDefaults standardUserDefaults] integerForKey:MSSummaryWindowWrongKey];
            dayEOTTotal = [[NSUserDefaults standardUserDefaults] integerForKey:MSSummaryWindowTotalKey];
            dayComputer = [[NSUserDefaults standardUserDefaults] integerForKey:MSSummaryWindowComputerKey];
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
//        [attr autorelease];
//        [para release];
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
    NSString *eotStrings[] = {@"Correct:", @"FA:", @"Missed:", @"Broke:", @"Ignored:"}; // reversed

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
    long column, totalRepsThisBlock;
    float azimuthDeg, elevationDeg;
    NSAttributedString *cellContents;
    NSString *string;
    BlockStatus *pBS = &blockStatus;
    
    static BOOL initialized = NO;
    
    initialized = (initialized | newTrial);

// Do nothing if the data buffers have nothing in them

    if ((column = tableColumn.identifier.intValue) != 0) {
        return NSLocalizedString(@"", @"Null String");
    }
    switch (row) {
        case 0:
            if (!initialized) {
                string = @" ";
            }
            else {
                azimuthDeg = trial.azimuthDeg;
                elevationDeg = trial.elevationDeg;
                azimuthDeg = roundf(azimuthDeg*10)/10;      // round to the nearest tenth
                elevationDeg = roundf(elevationDeg*10)/10;
                string = [NSString stringWithFormat:@"%s trial %.*f%@ polar angle (%.*f%@, %.*f%@)",
                          newTrial ? "This" : "Last",
                          [LLTextUtil precisionForValue:trial.polarDeg significantDigits:2], trial.polarDeg, @"\xC2\xB0",
                          [LLTextUtil precisionForValue:azimuthDeg significantDigits:2], azimuthDeg, @"\xC2\xB0",
                          [LLTextUtil precisionForValue:elevationDeg significantDigits:2], elevationDeg, @"\xC2\xB0"];
            }
            break;
        case 1:
            if (!initialized) {
                string = @" ";
            }
            else {
                if (trial.redoingError) {
                    string = [NSString stringWithFormat:@"Redoing an error trial."];
                }
                else if (trial.redoingIncomplete){
                    string = [NSString stringWithFormat:@"Redoing an incomplete trial"];
                }
                else {
                    string = [NSString stringWithFormat:@""];
                }
            }
            break;
        case 2:
            if (!initialized) {
                string = @" ";
            }
            else {
                string = trial.visuallyGuided ? [NSString stringWithFormat:@"Visually guided trial."] : @" ";
            }
            break;
        case 3:
            totalRepsThisBlock = pBS->numPositions * (pBS->repsPerPosition + pBS->visualRepsPerPosition);
            string = [NSString stringWithFormat:@"Trial %ld of %ld", pBS->repsDone+1, totalRepsThisBlock];
            break;
        case 4:
            string = NSLocalizedString(@" ", @"Blank String");
            break;
        case 5:
            string = [NSString stringWithFormat:@"Block %ld", pBS->blocksDone + 1];
            break;
        default:
            string = NSLocalizedString(@"???", @"Unknown String");
            break;
    }
    cellContents = [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
//    [cellContents autorelease];
    return cellContents;
}

// Methods related to data events follow:

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
}

- (void) dirChangeStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    [eventData getBytes:&stimParams length:sizeof(StimParams)];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long index;
    
    recentComputer = recentEOTTotal = recentEOTTotal = recentMisdirected = 0;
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
//    [percentTable reloadData];
//    [trialTable reloadData];
    dispatch_async(dispatch_get_main_queue(), ^{
        [self->percentTable reloadData];
        [self->trialTable reloadData];
    });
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
    
    if (incompleteCode == kMisdirected) {
        recentMisdirected++;
        dayMisdirected++;
        NSLog(@"incompleteCode = %ld", incompleteCode);
        NSLog(@"recentMisdirected = %ld", recentMisdirected);
    }
    
    newTrial = NO;
    [eotHistory addEOT:eotCode];
    dispatch_async(dispatch_get_main_queue(), ^{
        [self->percentTable reloadData];
        [self->trialTable reloadData];
        [self->dayPlot setNeedsDisplay:YES];
        [self->recentPlot setNeedsDisplay:YES];
    });
}

- (void) trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&trial length:sizeof(TrialDesc)];
    newTrial = YES;
    dispatch_async(dispatch_get_main_queue(), ^{
        [self->trialTable reloadData];
        [self->percentTable reloadData];
    });
}

- (void)incompleteCode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&incompleteCode length:sizeof(long)];
}

@end
