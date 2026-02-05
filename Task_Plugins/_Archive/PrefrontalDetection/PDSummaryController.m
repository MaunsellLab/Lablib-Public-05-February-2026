//
//  PDSummaryController.m
//  Experiment
//
//  Window with summary information trial events.
//
//  Copyright (c) 2006. All rights reserved.
//

#define NoGlobals

#import "PDSummaryController.h"
#import "PD.h"

#define kEOTDisplayTimeS		1.0
#define kLastEOTTypeDisplayed   kEOTIgnored				// Count everything up to kEOTIgnored
#define kPlotBinsDefault		10
#define kTableRows				(kLastEOTTypeDisplayed + 6) // extra for blank rows, total, etc.
#define kTrialTableRows			6
#define	kXTickSpacing			100

enum {kBlankRow0 = kLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

NSString *PDSummaryWindowBrokeKey = @"PDSummaryWindowBroke";
NSString *PDSummaryWindowComputerKey = @"PDSummaryWindowComputer";
NSString *PDSummaryWindowCorrectKey = @"PDSummaryWindowCorrect";
NSString *PDSummaryWindowDateKey = @"PDSummaryWindowDate";
NSString *PDSummaryWindowFailedKey = @"PDSummaryWindowFailed";
NSString *PDSummaryWindowIgnoredKey = @"PDSummaryWindowIgnored";
NSString *PDSummaryWindowTotalKey = @"PDSummaryWindowTotal";
NSString *PDSummaryWindowWrongKey = @"PDSummaryWindowWrong";

@implementation PDSummaryController

- (void)dealloc;
{
	[[task defaults] setFloat:[NPDate timeIntervalSinceReferenceDate] forKey:PDSummaryWindowDateKey];
	[[task defaults] setInteger:dayEOTs[kEOTBroke] forKey:PDSummaryWindowBrokeKey];
	[[task defaults] setInteger:dayEOTs[kEOTCorrect] forKey:PDSummaryWindowCorrectKey];
	[[task defaults] setInteger:dayEOTs[kEOTFailed] forKey:PDSummaryWindowFailedKey];
	[[task defaults] setInteger:dayEOTs[kEOTIgnored] forKey:PDSummaryWindowIgnoredKey];
	[[task defaults] setInteger:dayEOTs[kEOTWrong] forKey:PDSummaryWindowWrongKey];
	[[task defaults] setInteger:dayEOTTotal forKey:PDSummaryWindowTotalKey];
	[[task defaults] setInteger:dayComputer forKey:PDSummaryWindowComputerKey];

    [fontAttr release];
    [labelFontAttr release];
    [leftFontAttr release];
    [super dealloc];
}
    
- (id)init;
{
	double timeNow, timeStored;
    
    if ((self = [super initWithWindowNibName:@"PDSummaryController" defaults:[task defaults]]) != nil) {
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
		
		timeStored = [[task defaults] floatForKey:PDSummaryWindowDateKey];
		timeNow = [NPDate timeIntervalSinceReferenceDate];
		if (timeNow - timeStored < 12 * 60 * 60) {			// Less than 12 h old?
			dayEOTs[kEOTBroke] = [[task defaults] integerForKey:PDSummaryWindowBrokeKey];
			dayEOTs[kEOTCorrect] = [[task defaults] integerForKey:PDSummaryWindowCorrectKey];
			dayEOTs[kEOTFailed] = [[task defaults] integerForKey:PDSummaryWindowFailedKey];
			dayEOTs[kEOTIgnored] = [[task defaults] integerForKey:PDSummaryWindowIgnoredKey];
			dayEOTs[kEOTWrong] = [[task defaults] integerForKey:PDSummaryWindowWrongKey];
			dayEOTTotal = [[task defaults] integerForKey:PDSummaryWindowTotalKey];
			dayComputer = [[task defaults] integerForKey:PDSummaryWindowComputerKey];
		}
    }
    return self;
}

- (NPDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent {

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
	NPDictionary *attr = fontAttr;
	NSString *eotStrings[] = {@"Correct:", @"FA:", @"Missed:", @"Broke:", @"Ignored:"};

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
			else if (row == kComputerRow) {		// row reserved for computer failures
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
			else if (row == kComputerRow) {		// row reserved for computer failures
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

- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn 					row:(int)rowIndex;
{
	long column;
	
	if (tableView != percentTable) {
		return;
	}
	column = [[tableColumn identifier] intValue];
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
			[cell setBackgroundColor:[NSColor controlHighlightColor]];
		}
		else {
			[cell setBackgroundColor:[NSColor whiteColor]];
		}
	}
}

- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    long sIndex, tIndex, repsRemaining, repsPerSide, column;
    float oriChangeDeg, sampleOriDeg, test1OriDeg, test2OriDeg;
//    long doneTrials, remainingTrials;
//    double timeLeftS;
    NSAttributedString *cellContents;
    NSString *string;
	BlockStatus *pBS = &blockStatus;
    TrialSide *pTS = &trial.trialSide[trial.correctLoc];
	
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
                string = [NSString stringWithFormat:@"%s trial %s %s %s %s %s", newTrial ? "This" : "Last", trial.validTrial ? "valid" : "invalid", (trial.correctLoc == 0) ? "left" : "right", trial.matchTrial ? "match" : "non-match", trial.instructTrial ? "(instruction)" : "", trial.decoyTrial ? "(decoy)" : ""];
			}
			break;
        case 1:
            if (!initialized) {
                string = @" ";
            }
            else {
                string = [NSString stringWithFormat:@"%s%s", trial.redoingError ? "Redoing a previous error trial." : "", trial.redoingIncomplete ? "Redoing a previous incomplete trial." : ""];
            }
            break;
        case 2:
            if (!initialized) {
                string = @" ";
            }
			else {
                oriChangeDeg = pTS->oriChangeDeg;
                sampleOriDeg = pTS->oriDegs[kSampleStim];
                test1OriDeg = pTS->oriDegs[kTest1Stim];
                test2OriDeg = pTS->oriDegs[kTest2Stim];
                string = [NSString stringWithFormat:@"%.*f%@ change (%.*f%@->%.*f%@",
                          [LLTextUtil precisionForValue:pTS->oriChangeDeg significantDigits:2], pTS->oriChangeDeg,
                          [NSString stringWithUTF8String:"\xC2\xB0"],
                          [LLTextUtil precisionForValue:sampleOriDeg significantDigits:2], sampleOriDeg,
                          [NSString stringWithUTF8String:"\xC2\xB0"],
                          [LLTextUtil precisionForValue:test1OriDeg significantDigits:2],  test1OriDeg,
                          [NSString stringWithUTF8String:"\xC2\xB0"]];
                if (trial.matchTrial) {
                    string = [NSString stringWithFormat:@"%@->%.*f%@)", string,
                              [LLTextUtil precisionForValue:test2OriDeg significantDigits:2], test2OriDeg,
                              [NSString stringWithUTF8String:"\xC2\xB0"]];
                }
                else {
                    string = [NSString stringWithFormat:@"%@)", string];
                }
            }
			break;
        case 3:
			repsPerSide = pBS->repsPerSide;
			for (sIndex = repsRemaining = 0; sIndex < pBS->numOri; sIndex++) {
                for (tIndex = 0; tIndex < pBS->numOri; tIndex++) {
                    repsRemaining += pBS->validRepsRemaining[sIndex][tIndex];
                }
			}
            for (sIndex = 0; sIndex < 2; sIndex++) {
                for (tIndex = 0; tIndex < 2; tIndex++) {
                    repsRemaining += pBS->invalidRepsRemaining[sIndex][tIndex];
                }
			}
            string = [NSString stringWithFormat:@"Trial %ld of %ld (%ld invalid)", repsPerSide - repsRemaining + 1, repsPerSide, 4*pBS->invalidReps];
            break;
		case 4:
            string = [NSString stringWithFormat:@"Side %ld of 2", pBS->sidesDone + 1];
            break;
        case 5:
            string = [NSString stringWithFormat:@"Block %ld of %ld", pBS->blocksDone + 1, pBS->blockLimit];
			break;
//        case 5:
//			repsPerSide = pBS->repsPerSide;
//			for (sIndex = repsRemaining = 0; sIndex < pBS->numOri; sIndex++) {
//                for (tIndex = 0; tIndex < pBS->numOri; tIndex++) {
//                    if (sIndex != tIndex) {
//                        repsRemaining += pBS->validRepsRemaining[sIndex][tIndex];
//                    }
//                }
//			}
//            for (sIndex = 0; sIndex < 2; sIndex++) {
//                for (tIndex = 0; tIndex < 2; tIndex++) {
//                    repsRemaining += pBS->invalidRepsRemaining[sIndex][tIndex];
//                }
//			}
//            remainingTrials =  MAX(0, (pBS->blockLimit - pBS->blocksDone) * repsPerSide * kLocations- pBS->sidesDone * repsPerSide - repsRemaining);
//            doneTrials = pBS->blocksDone * repsPerSide * kLocations + pBS->sidesDone * repsPerSide + (repsPerSide - repsRemaining);
//            if (doneTrials == 0) {
//                string = [NSString stringWithFormat:@"Remaining: %ld stimuli", remainingTrials];
//            }
//            else {
//                timeLeftS = ([LLSystemUtil getTimeS] - lastStartTimeS + accumulatedRunTimeS)
//													/ doneTrials * remainingTrials;
//                if (timeLeftS < 60.0) {
//                    string = [NSString stringWithFormat:@"Remaining: %ld stimuli (%.1f s)", 
//                                remainingTrials, timeLeftS];
//                }
//                else if (timeLeftS < 3600.0) {
//                    string = [NSString stringWithFormat:@"Remaining: %ld stimuli (%.1f m)", 
//                                remainingTrials, timeLeftS / 60.0];
//                }
//                else {
//                    string = [NSString stringWithFormat:@"Remaining: %ld stimuli (%.1f h)", 
//                                remainingTrials, timeLeftS / 3600.0];
//                }
//            }
//			break;
        default:
            string = @"???";
            break;
    }
    cellContents = [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
	[cellContents autorelease];
    return cellContents;
}

// Methods related to data events follow:

- (void)blockStatus:(NPData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
}

- (void) dirChangeStimParams:(NPData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&stimParams length:sizeof(StimParams)];
}

- (void)reset:(NPData *)eventData eventTime:(NSNumber *)eventTime {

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
//	[percentTable reloadData];
//	[trialTable reloadData];
    dispatch_async(dispatch_get_main_queue(), ^{
        [percentTable reloadData];
        [trialTable reloadData];
    });
}

- (void) taskMode:(NPData *)eventData eventTime:(NSNumber *)eventTime {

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

- (void) trialCertify:(NPData *)eventData eventTime:(NSNumber *)eventTime {

	long certifyCode; 
	
	[eventData getBytes:&certifyCode length:sizeof(long)];
    if (certifyCode != 0L) { // -1 because computer errors stored separately
        recentComputer++;  
        dayComputer++;  
    }
}

- (void) trialEnd:(NPData *)eventData eventTime:(NSNumber *)eventTime;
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
//    [percentTable reloadData];
	[eotHistory addEOT:eotCode];
    dispatch_async(dispatch_get_main_queue(), ^{
        [percentTable reloadData];
        [trialTable reloadData];
    });
//	[trialTable reloadData];
	[dayPlot setNeedsDisplay:YES];
	[recentPlot setNeedsDisplay:YES];
}

- (void) trial:(NPData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&trial length:sizeof(TrialDesc)];
    newTrial = YES;
//	[trialTable reloadData];
//    [percentTable reloadData];
    dispatch_async(dispatch_get_main_queue(), ^{
        [trialTable reloadData];
        [percentTable reloadData];
    });
}

@end
