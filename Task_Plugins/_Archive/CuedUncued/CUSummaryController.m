//
//  CUSummaryController.m
//  Experiment
//
//  Window with summary information trial events.
//
//  Copyright (c) 2006. All rights reserved.
//

#define NoGlobals

// enum {kEOTCorrect = 0, kEOTWrong, kEOTFailed, kEOTBroke, kEOTIgnored, kEOTQuit, kEOTTypes};
// enum {kMyEOTCorrect = 0, kMyEOTMissed, kMyEOTEarlyToValid, kMyEOTEarlyToInvalid, kMyEOTBroke, kMyEOTIgnored,
//		kMyEOTQuit, kMyEOTTypes};

#import "CUSummaryController.h"
#import "CU.h"
#import "CUUtilityFunctions.h"

#define kEOTDisplayTimeS		1.0
#define kLastEOTTypeDisplayed   kEOTIgnored				// Count everything up to kEOTIgnored
#define kMyLastEOTTypeDisplayed  kMyEOTIgnored				// Count everything up to kEOTIgnored
#define kPlotBinsDefault		10
#define kTableRows				(kMyLastEOTTypeDisplayed + 6) // extra for blank rows, total, etc.
#define kTrialTableRows			5
#define	kXTickSpacing			100

enum {kBlankRow0 = kMyLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

NSString *CUSummaryWindowBrokeKey = @"CUSummaryWindowBroke";
NSString *CUSummaryWindowComputerKey = @"CUSummaryWindowComputer";
NSString *CUSummaryWindowCorrectKey = @"CUSummaryWindowCorrect";
NSString *CUSummaryWindowDateKey = @"CUSummaryWindowDate";
NSString *CUSummaryWindowFailedKey = @"CUSummaryWindowFailed";
NSString *CUSummaryWindowIgnoredKey = @"CUSummaryWindowIgnored";
NSString *CUSummaryWindowTotalKey = @"CUSummaryWindowTotal";
NSString *CUSummaryWindowWrongKey = @"CUSummaryWindowWrong";

NSString *CUMySummaryBrokeKey = @"CUMySummaryBroke";
NSString *CUMySummaryCorrectKey = @"CUMySummaryCorrect";
NSString *CUMySummaryMissedKey = @"CUMySummaryMissed";
NSString *CUMySummaryIgnoredKey = @"CUMySummaryIgnored";
NSString *CUMySummaryEarlyToValidKey = @"CUMySummaryEarlyToValid";
NSString *CUMySummaryEarlyToInvalidKey = @"CUMySummaryEarlyToInvalid";
NSString *CUMySummaryTotalKey = @"CUMySummaryTotal";

@implementation CUSummaryController

- (void)dealloc;
{
	[[task defaults] setFloat:[NSDate timeIntervalSinceReferenceDate] forKey:CUSummaryWindowDateKey];
	[[task defaults] setInteger:dayEOTs[kEOTBroke] forKey:CUSummaryWindowBrokeKey];
	[[task defaults] setInteger:dayEOTs[kEOTCorrect] forKey:CUSummaryWindowCorrectKey];
	[[task defaults] setInteger:dayEOTs[kEOTFailed] forKey:CUSummaryWindowFailedKey];
	[[task defaults] setInteger:dayEOTs[kEOTIgnored] forKey:CUSummaryWindowIgnoredKey];
	[[task defaults] setInteger:dayEOTs[kEOTWrong] forKey:CUSummaryWindowWrongKey];
	[[task defaults] setInteger:dayEOTTotal forKey:CUSummaryWindowTotalKey];
	[[task defaults] setInteger:dayComputer forKey:CUSummaryWindowComputerKey];

	[[task defaults] setInteger:myDayEOTs[kEOTBroke] forKey:CUMySummaryBrokeKey];
	[[task defaults] setInteger:myDayEOTs[kEOTCorrect] forKey:CUMySummaryCorrectKey];
	[[task defaults] setInteger:myDayEOTs[kEOTFailed] forKey:CUMySummaryMissedKey];
	[[task defaults] setInteger:myDayEOTs[kEOTIgnored] forKey:CUMySummaryIgnoredKey];
	[[task defaults] setInteger:myDayEOTs[kEOTWrong] forKey:CUMySummaryEarlyToValidKey];
	[[task defaults] setInteger:myDayEOTs[kEOTWrong] forKey:CUMySummaryEarlyToInvalidKey];
	[[task defaults] setInteger:myDayEOTTotal forKey:CUMySummaryTotalKey];

    [fontAttr release];
    [labelFontAttr release];
    [leftFontAttr release];
    [super dealloc];
}
    
- (id)init;
{
	double timeNow, timeStored;
    
    if ((self = [super initWithWindowNibName:@"CUSummaryController" defaults:[task defaults]]) != nil) {
		[percentTable reloadData];
        fontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSRightTextAlignment tailIndex:-12];
        [fontAttr retain];
        labelFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSRightTextAlignment tailIndex:0];
        [labelFontAttr retain];
        leftFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSLeftTextAlignment tailIndex:0];
        [leftFontAttr retain];
        
        [dayPlot setData:dayEOTs];
        [recentPlot setData:recentEOTs];
    
		lastEOTCode = -1;
		
		timeStored = [[task defaults] floatForKey:CUSummaryWindowDateKey];
		timeNow = [NSDate timeIntervalSinceReferenceDate];
		if (timeNow - timeStored < 12 * 60 * 60) {			// Less than 12 h old?
			dayEOTs[kEOTBroke] = [[task defaults] integerForKey:CUSummaryWindowBrokeKey];
			dayEOTs[kEOTCorrect] = [[task defaults] integerForKey:CUSummaryWindowCorrectKey];
			dayEOTs[kEOTFailed] = [[task defaults] integerForKey:CUSummaryWindowFailedKey];
			dayEOTs[kEOTIgnored] = [[task defaults] integerForKey:CUSummaryWindowIgnoredKey];
			dayEOTs[kEOTWrong] = [[task defaults] integerForKey:CUSummaryWindowWrongKey];
			dayEOTTotal = [[task defaults] integerForKey:CUSummaryWindowTotalKey];
			dayComputer = [[task defaults] integerForKey:CUSummaryWindowComputerKey];

			myDayEOTs[kMyEOTBroke] = [[task defaults] integerForKey:CUMySummaryBrokeKey];
			myDayEOTs[kMyEOTCorrect] = [[task defaults] integerForKey:CUMySummaryCorrectKey];
			myDayEOTs[kMyEOTMissed] = [[task defaults] integerForKey:CUMySummaryMissedKey];
			myDayEOTs[kMyEOTIgnored] = [[task defaults] integerForKey:CUMySummaryIgnoredKey];
			myDayEOTs[kMyEOTEarlyToValid] = [[task defaults] integerForKey:CUMySummaryEarlyToValidKey];
			myDayEOTs[kMyEOTEarlyToInvalid] = [[task defaults] integerForKey:CUMySummaryEarlyToInvalidKey];
			myDayEOTTotal = [[task defaults] integerForKey:CUMySummaryTotalKey];
		}
    }
    return self;
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent {

	NSMutableParagraphStyle *para; 
    NSMutableDictionary *attr;
    
        para = [[NSMutableParagraphStyle alloc] init];
        [para setParagraphStyle:[NSParagraphStyle defaultParagraphStyle]];
        [para setAlignment:align];
        [para setTailIndent:indent];
        
        attr = [[NSMutableDictionary alloc] init];
        [attr setObject:font forKey:NSFontAttributeName];
        [attr setObject:para forKey:NSParagraphStyleAttributeName];
        [attr autorelease];
        [para release];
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

// Return an NSAttributedString for a cell in the percent performance table.  This gets called repeatedly by the
// OS when it wants to reload the percent table.

- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row {

    long column;
    NSString *string;
	NSDictionary *attr = fontAttr;
	NSString *eotStrings[] = {@"Correct", @"Missed", @"Early Val", @"Early Inval", @"Broke", @"Ignored"};
 
    if (row == kBlankRow0 || row == kBlankRow1) {		// the blank rows -- return blanks
        return @" ";
    }
    column = [[tableColumn identifier] intValue];
    switch (column) {
		case kColorColumn:								// no text in the color column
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
				case kComputerRow:					// row for computer failures
                    string = @"Computer:";
					break;
                default:
					string = eotStrings[kMyLastEOTTypeDisplayed - row];
                    break;
            }
            break;
        case kDayColumn:
            if (row == kTotalRow) {
                string = [NSString stringWithFormat:@"%ld", myDayEOTTotal];
            }
            else if (row == kRewardsRow) {
                string = [NSString stringWithFormat:@"%ld", myDayEOTs[kMyEOTCorrect]];
            }
            else if (myDayEOTTotal == 0) {
                string = @" ";
            }
			else if (row == kComputerRow) {		// row reserved for computer failures
               string = [NSString stringWithFormat:@"%ld", dayComputer];
			}
            else {
               string = [NSString stringWithFormat:@"%ld%%", 
							(long)round(myDayEOTs[kMyLastEOTTypeDisplayed - row] * 100.0 / myDayEOTTotal)];
            }
            break;
       case kRecentColumn:
            if (row == kTotalRow) {
                string = [NSString stringWithFormat:@"%ld", myRecentEOTTotal];
            }
            else if (row == kRewardsRow) {
                string = [NSString stringWithFormat:@"%ld", myRecentEOTs[kEOTCorrect]];
            }
            else if (recentEOTTotal == 0) {
                string = @" ";
            }
			else if (row == kComputerRow) {		// row reserved for computer failures
               string = [NSString stringWithFormat:@"%ld", recentComputer];
			}
           else {
				if (myRecentEOTTotal == 0) {
					string = @"";
				}
				else {
					string = [NSString stringWithFormat:@"%ld%%",
							(long)round(myRecentEOTs[kMyLastEOTTypeDisplayed - row] * 100.0 / myRecentEOTTotal)];
				}
            }
            break;
        default:
            string = @"???";
            break;
    }
	return [[[NSAttributedString alloc] initWithString:string attributes:attr] autorelease];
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
              row:(int)rowIndex {

	long column;
	long colorMapping[] = {4, 3, 5, 1, 2, 0};
	
	if (tableView != percentTable) {
		return;
	}
	column = [[tableColumn identifier] intValue];
	if (column == kColorColumn) {
		[cell setDrawsBackground:YES]; 
		if (rowIndex <= kMyLastEOTTypeDisplayed) {
			[cell setBackgroundColor:[LLStandardDataEvents eotColor:colorMapping[rowIndex]]];
		}
		else {
			[cell setBackgroundColor:[NSColor whiteColor]];
		}
	}
	else {
		if (!newTrial && (lastEOTCode >= 0) && (lastEOTCode == (kMyLastEOTTypeDisplayed - rowIndex))) {
			[cell setBackgroundColor:[NSColor controlHighlightColor]];
		}
		else {
			[cell setBackgroundColor:[NSColor whiteColor]];
		}
	}
}

- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    long index, repsDone, repsPerSide, column, remainingTrials, blockTrialsDone, doneTrials;
    long stateTrialsDone, trialsPerState, trialsPerBlock, validTrialsPerState;
    double timeLeftS;
    NSAttributedString *cellContents;
    NSString *string;
	BlockStatus *pBS = &blockStatus;
    NSString *cueStateNames[kCueStates] =
            {@"cued left 1", @"uncued 1", @"cue left 2", @"cue right 1", @"uncued 2", @"cue right 2"};
	
	static BOOL initialized = NO;
	
	initialized = (initialized | newTrial);

// Do nothing if the data buffers have nothing in them

    if ((column = [[tableColumn identifier] intValue]) != 0) {
        return @"";
    }
	
    switch (row) {
        case 0:
            if (!initialized) {
                string = @" ";
            }
			else {
                repsPerSide = repsDone = 0;
                for (index = 0; index < pBS->numChanges; index++) {
                    repsPerSide += pBS->validReps[index] + pBS->invalidReps[index];
                    repsDone += pBS->validRepsDone[index] + pBS->invalidRepsDone[index];
                }
                string = [NSString stringWithFormat:@"Trial %ld of %ld", repsDone + 1, repsPerSide];
                if (trial.catchTrial) {
                    string = [string stringByAppendingString:@" (catch trial)"];
                }
                else if (trial.instructTrial) {
                    string = [string stringByAppendingFormat:@" (%.*f%@ change instruction trial)",
                             [LLTextUtil precisionForValue:trial.change significantDigits:2],
                              trial.change,[NSString stringWithUTF8String:"\xC2\xB0"]];
                }
                else {
                    if (trial.attendLoc < kCueBoth) {
                        string = [string stringByAppendingFormat:@" (%.*f%@ change%@)",
                                  [LLTextUtil precisionForValue:trial.change significantDigits:2],
                                  trial.change,[NSString stringWithUTF8String:"\xC2\xB0"],
                                  (trial.validTrial) ? @"" : @" (invalid)"];
                    }
                    else {
                        string = [string stringByAppendingFormat:@" (%.*f%@ change%@)",
                                  [LLTextUtil precisionForValue:trial.change significantDigits:2],
                                  trial.change,[NSString stringWithUTF8String:"\xC2\xB0"],
                                  (trial.correctLoc) ? @" right" : @" left"];
                    }
                }
            }
            break;
		case 1:
            string = [NSString stringWithFormat:@"Cue state %ld of 6 (%@)", pBS->cuesDone + 1,
                      cueStateNames[pBS->cueState]];
            break;
        case 2:
            string = [NSString stringWithFormat:@"Block %ld of %ld", pBS->blocksDone + 1, pBS->blockLimit];
			break;
        case 3:
            stateTrialsDone = trialsPerState = validTrialsPerState = 0;
            for (index = 0; index < pBS->numChanges; index++) {
                trialsPerState += pBS->validReps[index] + pBS->invalidReps[index];
                validTrialsPerState += pBS->validReps[index];
                stateTrialsDone += pBS->validRepsDone[index] + pBS->invalidRepsDone[index];
            }
            blockTrialsDone = stateTrialsDone;                             // trials done on this state
            if (pBS->cuesDone > 0) {                                       // trials done on other side
                blockTrialsDone += trialsPerState;
            }
//			repsPerSide = repsDone = 0;
//			for (index = 0; index < pBS->numChanges; index++) {
//				repsPerSide += pBS->validReps[index] + pBS->invalidReps[index];
//				repsDone += pBS->validRepsDone[index] + pBS->invalidRepsDone[index];
//			}
//            remainingTrials =  MAX(0, (pBS->blockLimit - pBS->blocksDone) * repsPerSide * kLocations
//                                   - pBS->cuesDone * repsPerSide - repsDone);
//            doneTrials = pBS->blocksDone * repsPerSide * kLocations
//            + pBS->cuesDone * repsPerSide + repsDone;
            trialsPerBlock = 2 * trialsPerState;    // two sides; both tasks
            doneTrials = pBS->blocksDone * trialsPerBlock + blockTrialsDone;
            remainingTrials =  MAX(0, pBS->blockLimit * trialsPerBlock - doneTrials);
            if (doneTrials == 0) {
                string = [NSString stringWithFormat:@"Remaining: %ld trials", remainingTrials];
            }
            else {
                timeLeftS = ([LLSystemUtil getTimeS] - lastStartTimeS + accumulatedRunTimeS)
													/ doneTrials * remainingTrials;
                if (timeLeftS < 60.0) {
                    string = [NSString stringWithFormat:@"Remaining: %ld trials (%.1f s)", 
                                remainingTrials, timeLeftS];
                }
                else if (timeLeftS < 3600.0) {
                    string = [NSString stringWithFormat:@"Remaining: %ld trials (%.1f m)", 
                                remainingTrials, timeLeftS / 60.0];
                }
                else {
                    string = [NSString stringWithFormat:@"Remaining: %ld trials (%.1f h)", 
                                remainingTrials, timeLeftS / 3600.0];
                }
            }
			break;
        case 4:
            string = @"";
            break;
        default:
            string = @"???";
            break;
    }
    cellContents = [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
	[cellContents autorelease];
    return cellContents;
}

// Methods related to data events follow:

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long index, trialsDone;
    
	[eventData getBytes:&blockStatus];
	trialsDone = blockStatus.blocksDone + blockStatus.cuesDone + blockStatus.instructDone;
    for (index = 0; index < blockStatus.numChanges; index++) {
        index += blockStatus.validRepsDone[index] + blockStatus.invalidRepsDone[index];
    }
    if (trialsDone == 0) {
        [trialTable reloadData];
    }
}

- (void) dirChangeStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&stimParams];
}

// Save our trial end code for processing when the final trial end occurs.  The EOT plots
// are driven off Lablib EOT codes, which are taken from the trialEnd event.  The myTrialEnd
// codes are used only for the percentage recored.

- (void) myTrialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode;
	
	[eventData getBytes:&eotCode];
	lastEOTCode = eotCode;
    if (eotCode <= kMyLastEOTTypeDisplayed) {
        myRecentEOTs[eotCode]++;
        myRecentEOTTotal++;  
        myDayEOTs[eotCode]++;
        myDayEOTTotal++;  
    }
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long index;
    
    recentComputer = recentEOTTotal = myRecentEOTTotal = 0;
    for (index = 0; index <= kLastEOTTypeDisplayed; index++) {
        recentEOTs[index] = 0;
    }
    for (index = 0; index <= kMyLastEOTTypeDisplayed; index++) {
        myRecentEOTs[index] = 0;
    }
    accumulatedRunTimeS = 0;
    if (taskMode == kTaskRunning) {
        lastStartTimeS = [LLSystemUtil getTimeS];
    }
	[eotHistory reset];
	[percentTable reloadData];
	[trialTable reloadData];
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&taskMode];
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
	
	[eventData getBytes:&certifyCode];
    if (certifyCode != 0L) { // -1 because computer errors stored separately
        recentComputer++;  
        dayComputer++;  
    }
}

// Called by trialEnd event, which occurs at the end of every trial.  Updating of the summary done here, but additional
// updating is done using the myTrialEnd event.

- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode;
	
	[eventData getBytes:&eotCode];

	if (eotCode <= kLastEOTTypeDisplayed) {
        recentEOTs[eotCode]++;
        recentEOTTotal++;  
        dayEOTs[eotCode]++;
        dayEOTTotal++;  
    }
    newTrial = NO;
	[eotHistory addEOT:eotCode];
	[trialTable reloadData];
	[dayPlot setNeedsDisplay:YES];
	[recentPlot setNeedsDisplay:YES];
	[percentTable setNeedsDisplayInRect:[percentTable rectOfRow:(kMyLastEOTTypeDisplayed - lastEOTCode)]];
}

- (void) trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&trial];
    newTrial = YES;
	[trialTable reloadData];
    [percentTable reloadData];
}

@end
