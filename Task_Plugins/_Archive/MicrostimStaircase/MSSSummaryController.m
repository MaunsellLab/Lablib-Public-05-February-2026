//
//  MSSSummaryController.m
//  Experiment
//
//  Window with summary information trial events.
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2003. All rights reserved.
//

#define NoGlobals

#import "MSSSummaryController.h"
#import "MSS.h"
#import "UtilityFunctions.h"

#define kEOTDisplayTimeS		1.0
#define kLastEOTTypeDisplayed   kEOTIgnored		// Count everything up to kEOTIgnored
#define kPlotBinsDefault		10
#define kTableRows				(kLastEOTTypeDisplayed + 6) // extra for blank rows, total, etc.
#define	kXTickSpacing			100

enum {kBlankRow0 = kLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

NSString *MSSSummaryWindowBrokeKey = @"MSSSummaryWindowBroke";
NSString *MSSSummaryWindowComputerKey = @"MSSSummaryWindowComputer";
NSString *MSSSummaryWindowCorrectKey = @"MSSSummaryWindowCorrect";
NSString *MSSSummaryWindowDateKey = @"MSSSummaryWindowDate";
NSString *MSSSummaryWindowFailedKey = @"MSSSummaryWindowFailed";
NSString *MSSSummaryWindowIgnoredKey = @"MSSSummaryWindowIgnored";
NSString *MSSSummaryWindowTotalKey = @"MSSSummaryWindowTotal";
NSString *MSSSummaryWindowWrongKey = @"MSSSummaryWindowWrong";

@implementation MSSSummaryController

- (void)dealloc {

	[[task defaults] setFloat:[NSDate timeIntervalSinceReferenceDate] forKey:MSSSummaryWindowDateKey];
	[[task defaults] setInteger:dayEOTs[kEOTBroke] forKey:MSSSummaryWindowBrokeKey];
	[[task defaults] setInteger:dayEOTs[kEOTCorrect] forKey:MSSSummaryWindowCorrectKey];
	[[task defaults] setInteger:dayEOTs[kEOTFailed] forKey:MSSSummaryWindowFailedKey];
	[[task defaults] setInteger:dayEOTs[kEOTIgnored] forKey:MSSSummaryWindowIgnoredKey];
	[[task defaults] setInteger:dayEOTs[kEOTWrong] forKey:MSSSummaryWindowWrongKey];
	[[task defaults] setInteger:dayEOTTotal forKey:MSSSummaryWindowTotalKey];
	[[task defaults] setInteger:dayComputer forKey:MSSSummaryWindowComputerKey];
    [fontAttr release];
    [labelFontAttr release];
    [leftFontAttr release];
    [super dealloc];
}
    
- (id)init;
{
    if ((self = [super initWithWindowNibName:@"MSSSummaryController" defaults:[task defaults]]) != nil) {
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
                    string = [NSString stringWithFormat:@"%@:", 
								[LLStandardDataEvents trialEndName:kLastEOTTypeDisplayed - row]];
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

- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn 					row:(int)rowIndex {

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

    long column, remainingTrials;
	float maxStim, minStim;
    double timeLeftS;
    NSAttributedString *cellContents;
    NSString *string;

// Do nothing if the data buffers have nothing in them

    if ((column = [[tableColumn identifier] intValue]) != 0 || trial.stimulusType < 0) {
        return @"";
    }
	
	maxStim = (stimulusType == kVisualStimulus) ? maxContrast : maxCurrent;
	minStim = (stimulusType == kVisualStimulus) ? minContrast : minCurrent;

    switch (row) {
        case 0:
			string = [NSString stringWithFormat:@"%s Stimulation", 
						(trial.stimulusType == kVisualStimulus) ? "Visual" : "Electrical"];
			break;
        case 1:
			string = [NSString stringWithFormat:@"%s trial %.*f%s", newTrial ? "This" : "Last", 
					[LLTextUtil precisionForValue:trial.stimulusValue significantDigits:3], 
					trial.stimulusValue, (trial.stimulusType == kVisualStimulus) ? "% contrast" : "\u03BCA"];
            break;
        case 2:
            string = @"";
            break;
        case 3:
            string = [NSString stringWithFormat:@"Trial %ld of %ld",
                MIN(trialLimit, trialsDone + 1), trialLimit];
            break;
        case 4:
            string = @"";
			break;
        case 5:
			remainingTrials =  MAX(0, (trialLimit - trialsDone));
            if (trialsDone == 0) {
                string = [NSString stringWithFormat:@"Remaining: %ld trials", remainingTrials];
            }
            else {
                timeLeftS = ([LLSystemUtil getTimeS] - lastStartTimeS + accumulatedRunTimeS)
													/ trialsDone * remainingTrials;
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
        default:
            string = @"???";
            break;
    }
    cellContents = [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
	[cellContents autorelease];
    return cellContents;
}

- (void)windowDidLoad;
{
	double timeNow, timeStored;
    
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
	
	timeStored = [[task defaults] floatForKey:MSSSummaryWindowDateKey];
	timeNow = [NSDate timeIntervalSinceReferenceDate];
	if (timeNow - timeStored < 12 * 60 * 60) {			// Less than 12 h old?
		dayEOTs[kEOTBroke] = [[task defaults] integerForKey:MSSSummaryWindowBrokeKey];
		dayEOTs[kEOTCorrect] = [[task defaults] integerForKey:MSSSummaryWindowCorrectKey];
		dayEOTs[kEOTFailed] = [[task defaults] integerForKey:MSSSummaryWindowFailedKey];
		dayEOTs[kEOTIgnored] = [[task defaults] integerForKey:MSSSummaryWindowIgnoredKey];
		dayEOTs[kEOTWrong] = [[task defaults] integerForKey:MSSSummaryWindowWrongKey];
		dayEOTTotal = [[task defaults] integerForKey:MSSSummaryWindowTotalKey];
		dayComputer = [[task defaults] integerForKey:MSSSummaryWindowComputerKey];
	}
	[super windowDidLoad];
}

// Methods related to data events follow:

- (void)maxContrast:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&maxContrast length:sizeof(maxContrast)];
}

- (void)minContrast:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&minContrast length:sizeof(minContrast)];
}


- (void)maxCurrent:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&maxCurrent length:sizeof(maxCurrent)];
}

- (void)minCurrent:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&minCurrent length:sizeof(minCurrent)];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long index;
    
    recentComputer = recentEOTTotal = 0;
    for (index = 0; index <= kLastEOTTypeDisplayed; index++) {
        recentEOTs[index] = 0;
    }
    trial.stimulusType = -1;							// mark ourselves empty of data
    accumulatedRunTimeS = trialsDone = 0;
    if (taskMode == kTaskRunning) {
        lastStartTimeS = [LLSystemUtil getTimeS];
    }
	[eotHistory reset];
	[percentTable reloadData];
	[trialTable reloadData];
}

- (void)stimulusType:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{    
    [eventData getBytes:&stimulusType length:sizeof(stimulusType)];
}

- (void) taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&taskMode length:sizeof(taskMode)];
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

- (void) trial:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&trial length:sizeof(trial)];
    newTrial = YES;
	[trialTable reloadData];
    [percentTable reloadData];
}

- (void) trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long certifyCode; 
	
	[eventData getBytes:&certifyCode length:sizeof(certifyCode)];
    if (certifyCode != 0) { // -1 because computer errors stored separately
        recentComputer++;  
        dayComputer++;  
    }
}

- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&eotCode length:sizeof(eotCode)];
    if (eotCode <= kLastEOTTypeDisplayed) {
        recentEOTs[eotCode]++;
        recentEOTTotal++;  
        dayEOTs[eotCode]++;
        dayEOTTotal++;  
    }
	if (eotCode == kEOTCorrect || eotCode == kEOTWrong) {
		trialsDone++;
	}
    newTrial = NO;
	lastEOTCode = eotCode;
	[eotHistory addEOT:eotCode];
    [percentTable reloadData];
	[trialTable reloadData];
	[dayPlot setNeedsDisplay:YES];
	[recentPlot setNeedsDisplay:YES];
}

- (void)trialLimit:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&trialLimit length:sizeof(trialLimit)];
}

@end
