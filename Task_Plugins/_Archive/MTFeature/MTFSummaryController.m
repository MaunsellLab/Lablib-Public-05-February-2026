//
//  MTFSummaryController.m
//  Experiment
//
//  Window with summary information trial events.
//
//  Copyright (c) 2006. All rights reserved.
//

#define NoGlobals

#import "MTFSummaryController.h"
#import "MTF.h"
#import "UtilityFunctions.h"

#define kEOTDisplayTimeS		1.0
#define kPlotBinsDefault		10
#define	kXTickSpacing			100

enum {kLastEOTTypeDisplayed = kEOTFalseAlarm, kNoRow, kComputerRow, kRewardsRow, kTotalRow, kTableRows};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

NSString *MTFSummaryWindowBrokeKey = @"MTFSummaryWindowBroke";
NSString *MTFSummaryWindowComputerKey = @"MTFSummaryWindowComputer";
NSString *MTFSummaryWindowCorrectKey = @"MTFSummaryWindowCorrect";
NSString *MTFSummaryWindowDateKey = @"MTFSummaryWindowDate";
NSString *MTFSummaryWindowFailedKey = @"MTFSummaryWindowFailed";
NSString *MTFSummaryWindowIgnoredKey = @"MTFSummaryWindowIgnored";
NSString *MTFSummaryWindowTotalKey = @"MTFSummaryWindowTotal";
NSString *MTFSummaryWindowWrongKey = @"MTFSummaryWindowWrong";
NSString *MTFSummaryWindowFAlarmKey = @"MTFSummaryWindowFAlarm";

@implementation MTFSummaryController

- (void)dealloc {

	[[task defaults] setFloat:[NSDate timeIntervalSinceReferenceDate] forKey:MTFSummaryWindowDateKey];
	[[task defaults] setInteger:dayEOTs[kEOTBroke] forKey:MTFSummaryWindowBrokeKey];
	[[task defaults] setInteger:dayEOTs[kEOTCorrect] forKey:MTFSummaryWindowCorrectKey];
	[[task defaults] setInteger:dayEOTs[kEOTFailed] forKey:MTFSummaryWindowFailedKey];
	[[task defaults] setInteger:dayEOTs[kEOTIgnored] forKey:MTFSummaryWindowIgnoredKey];
	[[task defaults] setInteger:dayEOTs[kEOTWrong] forKey:MTFSummaryWindowWrongKey];
	[[task defaults] setInteger:dayEOTs[kEOTFalseAlarm] forKey:MTFSummaryWindowFAlarmKey];
	[[task defaults] setInteger:dayEOTTotal forKey:MTFSummaryWindowTotalKey];
	[[task defaults] setInteger:dayComputer forKey:MTFSummaryWindowComputerKey];
    [fontAttr release];
    [labelFontAttr release];
    [leftFontAttr release];
    [super dealloc];
}
 
- (id)init;
{
	double timeNow, timeStored;
    
    if ((self = [super initWithWindowNibName:@"MTFSummaryController" defaults:[task defaults]]) != nil) {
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
		
		timeStored = [[task defaults] floatForKey:MTFSummaryWindowDateKey];
		timeNow = [NSDate timeIntervalSinceReferenceDate];
		if (timeNow - timeStored < 12 * 60 * 60) {			// Less than 12 h old?
			dayEOTs[kEOTBroke] = [[task defaults] integerForKey:MTFSummaryWindowBrokeKey];
			dayEOTs[kEOTCorrect] = [[task defaults] integerForKey:MTFSummaryWindowCorrectKey];
			dayEOTs[kEOTFailed] = [[task defaults] integerForKey:MTFSummaryWindowFailedKey];
			dayEOTs[kEOTIgnored] = [[task defaults] integerForKey:MTFSummaryWindowIgnoredKey];
			dayEOTs[kEOTWrong] = [[task defaults] integerForKey:MTFSummaryWindowWrongKey];
			dayEOTs[kEOTFalseAlarm] = [[task defaults] integerForKey:MTFSummaryWindowFAlarmKey];
			dayEOTTotal = [[task defaults] integerForKey:MTFSummaryWindowTotalKey];
			dayComputer = [[task defaults] integerForKey:MTFSummaryWindowComputerKey];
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

- (int)numberOfRowsInTableView:(NSTableView *)tableView {
    return kTableRows;
}

// Return an NSAttributedString for a cell in the percent performance table

- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row {

    long column;
    NSString *string;
	NSDictionary *attr = fontAttr;
 
    if (row == kNoRow) {							//  blank row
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
				case kLastEOTTypeDisplayed - kEOTFalseAlarm:
					string = @"FAlarm";
					break;
                default:
                    string = [NSString stringWithFormat:@"%@:", 
								[LLStandardDataEvents trialEndName:kLastEOTTypeDisplayed - row]];
                    break;
            }
            break;
        case kDayColumn:
            if (row == kTotalRow) {
                string = [NSString stringWithFormat:@"%d", dayEOTTotal];
            }
            else if (row == kRewardsRow) {
                string = [NSString stringWithFormat:@"%d", dayEOTs[kEOTCorrect]];
            }
            else if (dayEOTTotal == 0) {
                string = @" ";
            }
			else if (row == kComputerRow) {		// row reserved for computer failures
               string = [NSString stringWithFormat:@"%d", dayComputer];
			}
			else if (row == kLastEOTTypeDisplayed - kEOTFalseAlarm) {
				string = [NSString stringWithFormat:@"%d%%", 
						(long)round(dayEOTs[kLastEOTTypeDisplayed - row] * 100.0 / dayEOTTotal)];
			}
            else {
               string = [NSString stringWithFormat:@"%d%%", 
							(long)round(dayEOTs[kLastEOTTypeDisplayed - row] * 100.0 / dayEOTTotal)];
            }
            break;
       case kRecentColumn:
            if (row == kTotalRow) {
                string = [NSString stringWithFormat:@"%d", recentEOTTotal];
            }
            else if (row == kRewardsRow) {
                string = [NSString stringWithFormat:@"%d", recentEOTs[kEOTCorrect]];
            }
            else if (recentEOTTotal == 0) {
                string = @" ";
            }
			else if (row == kComputerRow) {		// row reserved for computer failures
               string = [NSString stringWithFormat:@"%d", recentComputer];
			}
           else {
				if (recentEOTTotal == 0) {
					string = @"";
				}
				else if (row == kLastEOTTypeDisplayed-kEOTFalseAlarm){
					string = [NSString stringWithFormat:@"%d%%", 
							(long)round(recentEOTs[kLastEOTTypeDisplayed - row] * 100.0 / recentEOTTotal)];
				}
				else {
					string = [NSString stringWithFormat:@"%d%%", 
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

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row {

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

- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn row:(int)rowIndex {

	long column;
	
	if (tableView == percentTable) { 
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
}

- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row {

    long column, remainingTrials, doneTrials;
    double timeLeftS;
    NSAttributedString *cellContents;
    NSString *string;
	StimParams *pStimParam;
	BlockStatus *pBS = &blockStatus;
	NSString *degrees;
	
// Do nothing if the data buffers have nothing in them

	if (stimParams.levels == 0) {
		return @"";
	}
    if ((column = [[tableColumn identifier] intValue]) != 0) {		// we only do column 0
        return @"";
    }
	
	pStimParam = &stimParams;
    switch (row) {
        case 0:
			if (experimentType == kExpAttend) {
				string = @"Direction Attention";
			}
			else {
				string = @"Normalization";
			}
			break;
		case 1:
			if (trial.instructTrial) {
				string = [NSString stringWithFormat:@"%@ trial: instruction trial", 
						  (newTrial) ? @"This" : @"Last", trial.targetCoherencePC];
			}
			else if (trial.catchTrial) {
				string = [NSString stringWithFormat:@"%@ trial: catch trial", 
						  (newTrial) ? @"This" : @"Last", trial.targetCoherencePC];
			}
			else {
				if (experimentType == kExpAttend) {
					degrees = [NSString stringWithUTF8String:"\xc2\xb0"];
					string = [NSString stringWithFormat:@"%@ trial: %.1f%@ change", 
							  (newTrial) ? @"This" : @"Last", fabs(trial.directionChangeDeg), degrees];
				}
				else {
					string = [NSString stringWithFormat:@"%@ trial: %.0f%% coherence", 
							  (newTrial) ? @"This" : @"Last", trial.targetCoherencePC];
				}
			}
			break;
        case 2:
            string = [NSString stringWithFormat:@"Stimulus %d of %d (%d reps of %d contrast pairs)", 
                MIN(pBS->presentationsPerDir, pBS->presentationsDoneThisDir + 1), pBS->presentationsPerDir,
					  pBS->presentationsPerDir / (stimParams.levels * stimParams.levels),
					  stimParams.levels * stimParams.levels];
            break;
        case 3:
 			if (experimentType == kExpAttend) {
				string = [NSString stringWithFormat:@"Direction %d of %d", pBS->dirsDoneThisBlock + 1, 
						  pBS->dirsPerBlock];
			}
			else {
				string = @"";
			}
            break;
        case 4:
            string = [NSString stringWithFormat:@"Block %d of %d", pBS->blocksDone + 1, 
									pBS->blockLimit];
			break;
        case 5:
            remainingTrials =  MAX(0, (pBS->blockLimit - pBS->blocksDone) * 
					(pBS->presentationsPerDir * pBS->dirsPerBlock) - 
					(pBS->dirsDoneThisBlock * pBS->presentationsPerDir + pBS->presentationsDoneThisDir));
            doneTrials = (pBS->blocksDone * pBS->dirsPerBlock + pBS->dirsDoneThisBlock)
						* pBS->presentationsPerDir + pBS->presentationsDoneThisDir;
            if (doneTrials == 0) {
                string = [NSString stringWithFormat:@"Remaining: %d stimuli", remainingTrials];
            }
            else {
                timeLeftS = ([LLSystemUtil getTimeS] - lastStartTimeS + accumulatedRunTimeS)
													/ doneTrials * remainingTrials;
                if (timeLeftS < 60.0) {
                    string = [NSString stringWithFormat:@"Remaining: %d stimuli (%.1f s)", 
                                remainingTrials, timeLeftS];
                }
                else if (timeLeftS < 3600.0) {
                    string = [NSString stringWithFormat:@"Remaining: %d stimuli (%.1f m)", 
                                remainingTrials, timeLeftS / 60.0];
                }
                else {
                    string = [NSString stringWithFormat:@"Remaining: %d stimuli (%.1f h)", 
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

	[eventData getBytes:&blockStatus];
}

- (void) contrastStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&stimParams];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long index;
    
    recentComputer = recentEOTTotal = 0;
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

- (void)expType:(NSData *)eventData eventTime:(NSNumber *)eventTime {
	
	[eventData getBytes:&experimentType];

}

- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&eotCode];
    if (eotCode <= kLastEOTTypeDisplayed) {
        recentEOTs[eotCode]++;
        recentEOTTotal++;  
        dayEOTs[eotCode]++;
        dayEOTTotal++;  
    }
    newTrial = NO;
	lastEOTCode = eotCode;
	[eotHistory addEOT:eotCode];
    [percentTable reloadData];
	[trialTable reloadData];
	[dayPlot setNeedsDisplay:YES];
	[recentPlot setNeedsDisplay:YES];
}

- (void) trial:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&trial];
    newTrial = YES;
	[trialTable reloadData];
    [percentTable reloadData];
}

@end
