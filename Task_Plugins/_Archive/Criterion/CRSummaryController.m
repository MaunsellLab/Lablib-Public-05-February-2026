//
//  CRSummaryController.m
//  Experiment
//
//  Window with summary information trial events.
//
//  Copyright (c) 2006. All rights reserved.
//

#define NoGlobals

// enum {kEOTCorrect = 0, kEOTWrong, kEOTFailed, kEOTBroke, kEOTIgnored, kEOTQuit, kEOTTypes};
//enum {kMyEOTCorrect = 0, kMyEOTMissed, kMyEOTEarlyToValid, kMyEOTEarlyToInvalid, kMyEOTBroke, kMyEOTIgnored,
//		kMyEOTQuit, kMyEOTTypes};

#import "CRSummaryController.h"
#import "CR.h"

#define kEOTDisplayTimeS		1.0
#define kLastEOTTypeDisplayed   kEOTIgnored				// Count everything up to kEOTIgnored
#define kMyLastEOTTypeDisplayed kMyEOTIgnored				// Count everything up to kEOTIgnored
#define kPlotBinsDefault		10
#define kTableRows				(kMyLastEOTTypeDisplayed + 6) // extra for blank rows, total, etc.
#define kTrialTableRows			6
#define	kXTickSpacing			100

enum {kBlankRow0 = kMyLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

NSString *CRSummaryWindowBrokeKey = @"CRSummaryWindowBroke";
NSString *CRSummaryWindowComputerKey = @"CRSummaryWindowComputer";
NSString *CRSummaryWindowCorrectKey = @"CRSummaryWindowCorrect";
NSString *CRSummaryWindowDateKey = @"CRSummaryWindowDate";
NSString *CRSummaryWindowFailedKey = @"CRSummaryWindowFailed";
NSString *CRSummaryWindowIgnoredKey = @"CRSummaryWindowIgnored";
NSString *CRSummaryWindowTotalKey = @"CRSummaryWindowTotal";
NSString *CRSummaryWindowWrongKey = @"CRSummaryWindowWrong";

NSString *CRMySummaryBrokeKey = @"CRMySummaryBroke";
NSString *CRMySummaryCorrectKey = @"CRMySummaryCorrect";
NSString *CRMySummaryMissedKey = @"CRMySummaryMissed";
NSString *CRMySummaryIgnoredKey = @"CRMySummaryIgnored";
NSString *CRMySummaryEarlyToValidKey = @"CRMySummaryEarlyToValid";
NSString *CRMySummaryEarlyToInvalidKey = @"CRMySummaryEarlyToInvalid";
NSString *CRMySummaryTotalKey = @"CRMySummaryTotal";

@implementation CRSummaryController

- (void)dealloc;
{
	[[task defaults] setFloat:[NSDate timeIntervalSinceReferenceDate] forKey:CRSummaryWindowDateKey];
	[[task defaults] setInteger:dayEOTs[kEOTBroke] forKey:CRSummaryWindowBrokeKey];
	[[task defaults] setInteger:dayEOTs[kEOTCorrect] forKey:CRSummaryWindowCorrectKey];
	[[task defaults] setInteger:dayEOTs[kEOTFailed] forKey:CRSummaryWindowFailedKey];
	[[task defaults] setInteger:dayEOTs[kEOTIgnored] forKey:CRSummaryWindowIgnoredKey];
	[[task defaults] setInteger:dayEOTs[kEOTWrong] forKey:CRSummaryWindowWrongKey];
	[[task defaults] setInteger:dayEOTTotal forKey:CRSummaryWindowTotalKey];
	[[task defaults] setInteger:dayComputer forKey:CRSummaryWindowComputerKey];

	[[task defaults] setInteger:myDayEOTs[kEOTBroke] forKey:CRMySummaryBrokeKey];
	[[task defaults] setInteger:myDayEOTs[kEOTCorrect] forKey:CRMySummaryCorrectKey];
	[[task defaults] setInteger:myDayEOTs[kEOTFailed] forKey:CRMySummaryMissedKey];
	[[task defaults] setInteger:myDayEOTs[kEOTIgnored] forKey:CRMySummaryIgnoredKey];
	[[task defaults] setInteger:myDayEOTs[kEOTWrong] forKey:CRMySummaryEarlyToValidKey];
	[[task defaults] setInteger:myDayEOTs[kEOTWrong] forKey:CRMySummaryEarlyToInvalidKey];
	[[task defaults] setInteger:myDayEOTTotal forKey:CRMySummaryTotalKey];

    [fontAttr release];
    [labelFontAttr release];
    [leftFontAttr release];
    [super dealloc];
}
    
- (id)init;
{
	double timeNow, timeStored;
    
    if ((self = [super initWithWindowNibName:@"CRSummaryController" defaults:[task defaults]]) != nil) {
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
		
		timeStored = [[task defaults] floatForKey:CRSummaryWindowDateKey];
		timeNow = [NSDate timeIntervalSinceReferenceDate];
		if (timeNow - timeStored < 12 * 60 * 60) {			// Less than 12 h old?
			dayEOTs[kEOTBroke] = [[task defaults] integerForKey:CRSummaryWindowBrokeKey];
			dayEOTs[kEOTCorrect] = [[task defaults] integerForKey:CRSummaryWindowCorrectKey];
			dayEOTs[kEOTFailed] = [[task defaults] integerForKey:CRSummaryWindowFailedKey];
			dayEOTs[kEOTIgnored] = [[task defaults] integerForKey:CRSummaryWindowIgnoredKey];
			dayEOTs[kEOTWrong] = [[task defaults] integerForKey:CRSummaryWindowWrongKey];
			dayEOTTotal = [[task defaults] integerForKey:CRSummaryWindowTotalKey];
			dayComputer = [[task defaults] integerForKey:CRSummaryWindowComputerKey];

			myDayEOTs[kMyEOTBroke] = [[task defaults] integerForKey:CRMySummaryBrokeKey];
			myDayEOTs[kMyEOTCorrect] = [[task defaults] integerForKey:CRMySummaryCorrectKey];
			myDayEOTs[kMyEOTMissed] = [[task defaults] integerForKey:CRMySummaryMissedKey];
			myDayEOTs[kMyEOTIgnored] = [[task defaults] integerForKey:CRMySummaryIgnoredKey];
			myDayEOTs[kMyEOTEarlyToValid] = [[task defaults] integerForKey:CRMySummaryEarlyToValidKey];
			myDayEOTs[kMyEOTEarlyToInvalid] = [[task defaults] integerForKey:CRMySummaryEarlyToInvalidKey];
			myDayEOTTotal = [[task defaults] integerForKey:CRMySummaryTotalKey];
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

// Return an NSAttributedString for a cell in the percent performance table

- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row {

    long column;
    NSString *string;
	NSDictionary *attr = fontAttr;
	NSString *eotStrings[] = {@"Correct", @"Missed", @"Early Val", @"Early Inval", @"Broke", @"Ignored"};
 
    if (row == kBlankRow0 || row == kBlankRow1) {		// the blank rows
        return @" ";
    }
    column = [[tableColumn identifier] intValue];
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
				case kComputerRow:					// row for computer failures
                    string = @"Computer:";
					break;
                default:
  //                  string = [NSString stringWithFormat:@"%@:", 
//								[LLStandardDataEvents trialEndName:kLastEOTTypeDisplayed - row]];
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

- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn 					row:(int)rowIndex {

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
    long index, repsDone, repsPerSide, column, remainingTrials, doneTrials;
    double timeLeftS;
    NSAttributedString *cellContents;
    NSString *string;
	BlockStatus *pBS = &blockStatus;
	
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
				if (trial.catchTrial) {
					string = [NSString stringWithFormat:@"%s trial catch trial", newTrial ? "This" : "Last"];
				}
				else if (trial.instructTrial) {
					string = [NSString stringWithFormat:@"%s trial %.*f%@ instruction",
							newTrial ? "This" : "Last",
							[LLTextUtil precisionForValue:trial.orientationChangeDeg significantDigits:2], 
							trial.orientationChangeDeg,
                           [NSString stringWithUTF8String:"\xC2\xB0"]];
				}
                else if (trial.primingTrial) {
					string = [NSString stringWithFormat:@"%s trial %.*f%@ %s priming",
                              newTrial ? "This" : "Last",
                              [LLTextUtil precisionForValue:trial.orientationChangeDeg significantDigits:2],
                              trial.orientationChangeDeg,[NSString stringWithUTF8String:"\xC2\xB0"],
                              trial.validTrial ? "valid" : "invalid"];
				}
				else {
					string = [NSString stringWithFormat:@"%s trial %.*f%@ change%@",
							newTrial ? "This" : "Last",
							[LLTextUtil precisionForValue:trial.orientationChangeDeg significantDigits:2], 
							trial.orientationChangeDeg,[NSString stringWithUTF8String:"\xC2\xB0"],
							(trial.validTrial) ? @"" : @" (invalid)"];
				}
			}
			break;
        case 1:
			string = @"";
			break;
        case 2:
			repsPerSide = repsDone = 0;
			for (index = 0; index < pBS->changes; index++) {
				repsPerSide += pBS->validReps[index] + pBS->invalidReps[index];
				repsDone += pBS->validRepsDone[index] + pBS->invalidRepsDone[index];
			}
            string = [NSString stringWithFormat:@"Trial %ld of %ld", repsDone + 1, repsPerSide];
            break;
		case 3: 
            string = [NSString stringWithFormat:@"Side %ld of 2", pBS->sidesDone + 1];
            break;
        case 4:
            string = [NSString stringWithFormat:@"Block %ld of %ld", pBS->blocksDone + 1, pBS->blockLimit];
			break;
        case 5:
			repsPerSide = repsDone = 0;
			for (index = 0; index < pBS->changes; index++) {
				repsPerSide += pBS->validReps[index] + pBS->invalidReps[index];
				repsDone += pBS->validRepsDone[index] + pBS->invalidRepsDone[index];
			}
           remainingTrials =  MAX(0, (pBS->blockLimit - pBS->blocksDone) * repsPerSide * kLocations
						- pBS->sidesDone * repsPerSide - repsDone);
            doneTrials = pBS->blocksDone * repsPerSide * kLocations
							+ pBS->sidesDone * repsPerSide + repsDone;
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
    cellContents = [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
	[cellContents autorelease];
    return cellContents;
}

// Methods related to data events follow:

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
}

- (void) dirChangeStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&stimParams length:sizeof(StimParams)];
}

// Save our trial end code for processing when the final trial end occurs.  The EOT plots
// are driven off Lablib EOT codes, which are taken from the trialEnd event.  The myTrialEnd
// codes are used only for the percentage recored.

- (void) myTrialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode;
	
	[eventData getBytes:&eotCode length:sizeof(long)];
	lastEOTCode = eotCode;

    if (eotCode <= kMyLastEOTTypeDisplayed) {
        myRecentEOTs[eotCode]++;
        myRecentEOTTotal++;  
        myDayEOTs[eotCode]++;
        myDayEOTTotal++;  
    }
    [percentTable reloadData];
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
    newTrial = NO;
	[eotHistory addEOT:eotCode];
	[trialTable reloadData];
	[dayPlot setNeedsDisplay:YES];
	[recentPlot setNeedsDisplay:YES];
}

- (void) trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&trial length:sizeof(TrialDesc)];
    newTrial = YES;
	[trialTable reloadData];
    [percentTable reloadData];
}

@end
