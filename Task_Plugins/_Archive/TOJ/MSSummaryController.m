//
//  MSSummaryController.m
//  Experiment
//
//  Window with summary information trial events.
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2003. All rights reserved.
//

#define NoGlobals

#import "MSSummaryController.h"
#import "MS.h"
#import "UtilityFunctions.h"

#define kEOTDisplayTimeS		1.0
//#define kLastEOTTypeDisplayed   kEOTIgnored	+1	// Count everything up to kEOTIgnored
//#define kLastEOTTypeDisplayed   kEOTTypes + 1	
#define kLastEOTTypeDisplayed   kEOTTypesTotal - 1	

#define kPlotBinsDefault		10
#define kTableRows				(kLastEOTTypeDisplayed + 7) // extra for blank rows, total, etc.
#define	kXTickSpacing			100 

enum {kBlankRow0 = kLastEOTTypeDisplayed +1 , kComputerRow, kRewardsRow, kTotalRow}; //kBlankRow1 was removed to make room
//previously: kBlankRow0 = kLastEOTTypeDisplayed + 1
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

NSString *MSSummaryWindowBrokeKey = @"MSSummaryWindowBroke";
NSString *MSSummaryWindowComputerKey = @"MSSummaryWindowComputer";
NSString *MSSummaryWindowCorrectKey = @"MSSummaryWindowCorrect";
NSString *MSSummaryWindowDateKey = @"MSSummaryWindowDate";
NSString *MSSummaryWindowFailedKey = @"MSSummaryWindowFailed";
NSString *MSSummaryWindowIgnoredKey = @"MSSummaryWindowIgnored";
NSString *MSSummaryWindowTotalKey = @"MSSummaryWindowTotal";
NSString *MSSummaryWindowWrongKey = @"MSSummaryWindowWrong";
NSString *MSSummaryWindowLeverBrokeKey = @"MSSummaryWindowLeverBroke"; //sma added
NSString *MSSummaryWindowLeverEarlyKey = @"MSSummaryWindowLeverEarly";//sma added
NSString *MSSummaryWindowLeverNotReleasedKey = @"MSSummaryWindowLeverNotReleased";//sma added

@implementation MSSummaryController

- (void)dealloc {

	[[task defaults] setFloat:[NSDate timeIntervalSinceReferenceDate] forKey:MSSummaryWindowDateKey];
	[[task defaults] setInteger:dayEOTs[kEOTBroke] forKey:MSSummaryWindowBrokeKey];
	[[task defaults] setInteger:dayEOTs[kEOTLeverBroke] forKey:MSSummaryWindowLeverBrokeKey]; //sma added
	[[task defaults] setInteger:dayEOTs[kEOTLeverEarly] forKey:MSSummaryWindowLeverEarlyKey]; //sma added
	[[task defaults] setInteger:dayEOTs[kEOTLeverNotReleased] forKey:MSSummaryWindowLeverNotReleasedKey]; //sma added
	[[task defaults] setInteger:dayEOTs[kEOTCorrect] forKey:MSSummaryWindowCorrectKey];
	[[task defaults] setInteger:dayEOTs[kEOTFailed] forKey:MSSummaryWindowFailedKey];
	[[task defaults] setInteger:dayEOTs[kEOTIgnored] forKey:MSSummaryWindowIgnoredKey];
	[[task defaults] setInteger:dayEOTs[kEOTWrong] forKey:MSSummaryWindowWrongKey];
	[[task defaults] setInteger:dayEOTTotal forKey:MSSummaryWindowTotalKey];
	[[task defaults] setInteger:dayComputer forKey:MSSummaryWindowComputerKey];
    [fontAttr release];
    [labelFontAttr release];
    [leftFontAttr release];
    [super dealloc];
}
    
- (id)init;
{
	double timeNow, timeStored;
	    
    if ((self = [super initWithWindowNibName:@"MSSummaryController" defaults:[task defaults]]) != nil) {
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
		
		timeStored = [[task defaults] floatForKey:MSSummaryWindowDateKey];
		timeNow = [NSDate timeIntervalSinceReferenceDate];
		if (timeNow - timeStored < 1 * 60 * 60) {			//sma changed to 1 Less than 12 h old?
			dayEOTs[kEOTBroke] = [[task defaults] integerForKey:MSSummaryWindowBrokeKey];
			dayEOTs[kEOTCorrect] = [[task defaults] integerForKey:MSSummaryWindowCorrectKey];
			dayEOTs[kEOTFailed] = [[task defaults] integerForKey:MSSummaryWindowFailedKey];
			dayEOTs[kEOTIgnored] = [[task defaults] integerForKey:MSSummaryWindowIgnoredKey];
			dayEOTs[kEOTWrong] = [[task defaults] integerForKey:MSSummaryWindowWrongKey];
			dayEOTs[kEOTLeverBroke] = [[task defaults] integerForKey:MSSummaryWindowLeverBrokeKey];
			dayEOTs[kEOTLeverEarly] = [[task defaults] integerForKey:MSSummaryWindowLeverEarlyKey];
			dayEOTs[kEOTLeverNotReleased] = [[task defaults] integerForKey:MSSummaryWindowLeverNotReleasedKey];
			dayEOTTotal = [[task defaults] integerForKey:MSSummaryWindowTotalKey];
			dayComputer = [[task defaults] integerForKey:MSSummaryWindowComputerKey];
			NSLog(@"dayEOTTotal is %d", dayEOTTotal);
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
	//float errRatio;
 
    if (row == kBlankRow0 ) {		// the blank rows, sma removed: || row == kBlankRow1 since kBlankRow1 does not exist 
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
				case 0:
					string =  @"Lev Broke:";
				//string = [NSString stringWithFormat:@"%@:", 
				//				[LLStandardDataEvents trialEndName:kEOTLeverBroke]];
					break;
				case 1: 
					string =  @"Lev Early:";
					break;
				case 2: 
					string =  @"LevNotReleased:";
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
			else if (row==7) { // Wrongs will be the sum of LeverNotReleased and LeverEarly
				string = [NSString stringWithFormat:@"%d%%", 
						(long)round((recentEOTs[kEOTLeverNotReleased] + recentEOTs[kEOTLeverEarly]) * 100.0 / recentEOTTotal)];
				      //  (long)round(recentEOTs[kEOTWrong] * 100.0 / recentEOTTotal)];// for mani trianing, using wrong as the cases trial started with lever not released from prev. trial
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
				
				else if (row==7) { // Wrongs will be the sum of LeverNotReleased and LeverEarly
				    trial.errorRatio=(float)((recentEOTs[kEOTLeverNotReleased] + 0.0001) /(float) (recentEOTs[kEOTLeverEarly] + 0.0001));
				    //NSLog(@"ratio of the 2 errors is %f", trial.errorRatio);
					string = [NSString stringWithFormat:@"%d%%", 
						//	(long)round((recentEOTs[kEOTLeverNotReleased] + recentEOTs[kEOTLeverEarly]) * 100.0 / recentEOTTotal)];
					        (long)round(recentEOTs[kEOTWrong] * 100.0 / recentEOTTotal)];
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
	//NSLog(@"levNot releaed is %d",recentEOTs[kEOTLeverNotReleased]);
	//NSLog(@"lev Early is %d",recentEOTs[kEOTLeverEarly]);
	//NSLog(@"ratio of the two errors is %f", (float)(recentEOTs[kEOTLeverNotReleased] /(float) recentEOTs[kEOTLeverEarly]));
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

- (BOOL)tableView:(NSTableView *)tableView shouldSelectRow:(int)row {

	return NO;
}

// Display the color patches showing the EOT color coding, and highlight the text for the last EOT type

- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn  row:(int)rowIndex {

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

    long column;
	long remainingTrials;
	long doneTrials;
    double timeLeftS;
    NSString *string;
	
	//long juiceMS;
	//juiceMS = [[task defaults] integerForKey:MSRewardMSKey]; 
//	StimParams *pStimParam;

// Do nothing if the data buffers have nothing in them

    if ((column = [[tableColumn identifier] intValue]) != 0) {
        return @"";
    }
//    cellContents = [[NSAttributedString alloc] initWithString:@"Dummy string" attributes:leftFontAttr];
//	[cellContents autorelease];
 //   return cellContents;
	
    switch (row) {
        case 0:
            string = @"";
			break;
        case 1:
			string = [NSString stringWithFormat:@"%s trial SOA %d ms; tilt %3.1f Deg;  %s", newTrial ? "This" : "Last", 
					trial.SOAMS, trial.tiltRadian * 180/kPI, trial.leverMatchLong ? "non-match" : "match"];
			break;
        case 2:
           // string = @"";
		   string = [NSString stringWithFormat:@"juice just delivered: %d; baseline juice: %d ",
					trial.juiceInThisTrial, trial.juicemSec ];
            break;
        case 3:
            string = [NSString stringWithFormat:@"Trial %d of %d;  No of rewards: %d ",
					myParameters.totalTrialsDone+1, myParameters.totalTrialsInAllBlocks, dayEOTs[kEOTCorrect]];
	
		//	    string = [NSString stringWithFormat:@"Trial %d of %d ",
		//				myParameters.totalTrialsDone+1, myParameters.totalTrialsInAllBlocks];
		//	dayEOTs[kEOTCorrect]
			 break;
        case 4:
			//string = [NSString stringWithFormat:@"Block %d of %d", myParameters.myBlocksDone+1, myParameters.blockLimit];
			string = [NSString stringWithFormat:@"In this SESSION, trials shown %d; rewards: %d", sessionTrialsDone,recentEOTs[kEOTCorrect]];
			
			break;
        case 5:
		//	remainingTrials =  MAX(0, ( myParameters.blockLimit - myParameters.myBlocksDone) * pStimParam->levels - trialsDoneThisBlock);
		//	doneTrials = trialsDoneThisBlock + blocksDone * pStimParam->levels;
			remainingTrials= myParameters.totalTrialsInAllBlocks - myParameters.totalTrialsDone-1 ;//myParameters.totalTrialsDone
			doneTrials= myParameters.totalTrialsDone;
            if (doneTrials == 0) {
                string = [NSString stringWithFormat:@"Remaining: %d trials", remainingTrials];
            }
            else {
                timeLeftS = ([LLSystemUtil getTimeS] - lastStartTimeS + accumulatedRunTimeS)
													/ doneTrials * remainingTrials;
				
                if (timeLeftS < 60.0) {
                    string = [NSString stringWithFormat:@"Remaining: %d trials (%.1f s)", 
                                remainingTrials, timeLeftS];
                }
                else if (timeLeftS < 3600.0) {
                    string = [NSString stringWithFormat:@"Remaining: %d trials (%.1f m)", 
                                remainingTrials, timeLeftS / 60.0];
                }
                else {
                    string = [NSString stringWithFormat:@"Remaining: %d trials (%.1f h)", 
                               remainingTrials, timeLeftS / 3600.0];
                }

            } 
			
            break;
        default:
            string = @"???";
            break;
    }
    return [[[NSAttributedString alloc] initWithString:string attributes:leftFontAttr] autorelease];
}

// Methods related to data events follow:

- (void) blockLimit:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&blockLimit];
}

- (void) blocksDone:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&blocksDone];
}

- (void) blockTrialsDone:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&trialsDoneThisBlock];
}

- (void) parameters:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&myParameters];
	[trialTable reloadData];
    [percentTable reloadData];
    newTrial = YES;
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long index;
	 sessionTrialsDone=0;
	    
    recentComputer = recentEOTTotal = 0;
    for (index = 0; index <= kLastEOTTypeDisplayed; index++) {
        recentEOTs[index] = 0;
    }
    trial.stimulusType = -1;							// mark ourselves empty of data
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
    if (certifyCode != 0) { // -1 because computer errors stored separately
        recentComputer++;  
        dayComputer++;  
    }
}

- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime {
	
	[eventData getBytes:&eotCode];
    if (eotCode <= kLastEOTTypeDisplayed) {
        recentEOTs[eotCode]++;
        recentEOTTotal++;  
        dayEOTs[eotCode]++;
        dayEOTTotal++;  
		sessionTrialsDone++;
	//	NSLog(@"dayEOTTotal is equal to %d", dayEOTTotal);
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
}

@end
