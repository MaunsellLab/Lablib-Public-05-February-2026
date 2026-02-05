//
// MTSSummaryController.m
//
// Window with summary information trial events.
//
// Copyright 2006-2026. All rights reserved.

#define NoGlobals

#import "MTS.h"
#import "MTSSummaryController.h"
#import "MTSUtilities.h"
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLSettingsController.h>
#import <Lablib/LLEOTView.h>
#import <Lablib/LLEOTHistoryView.h>

#define kTrialTableRows         8


enum {kBlankRow0 = kMaxNumEOTDisplayed, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow, kTableRows};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};
NSString *eotStrings[] = {@"Correct", @"Distract.", @"Failed", @"Broke", @"Ignored"};
NSString *displayedEOTNames[kMaxNumEOTDisplayed] = {@"Correct", @"Distract.", @"Failed", @"Broke", @"Ignored", @"Early"};
#define kEOTEarly   kEOTQuit

@interface MTSSummaryController()

@end

@implementation MTSSummaryController
{
    BlockStatus blockStatus;
    QuestResults questResults;
    long reactTimeMS;
    float rewardMS;
    TrialDesc trial;
}

- (void)targetOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [symbolView setVisualStimState:kSymbolOn optoStimState:kSymbolBlank];
    symbolView.needsDisplay = YES;
}

// Table at the bottom of the display showing how many trials have been completed
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    NSAttributedString *cellContents;
    NSString *string;
    BlockStatus *pBS = &blockStatus;
    
    static BOOL initialized = NO;
    
    initialized = (initialized | newTrial);
    if (tableColumn.identifier.intValue != 0) {         // Do nothing if the data buffers have nothing in them
        return @"";
    }
    string = @"";
    switch (row) {
        case 0:
            if (initialized) {
                if (trial.catchTrial) {
                    string = [NSString stringWithFormat:@"%s trial catch trial", newTrial ? "This" : "Last"];
                }
                else {
                    string = [NSString stringWithFormat:@"%s trial %.*f\u00B0 change", newTrial ? "This" : "Last",
                        (int)[LLTextUtil precisionForValue:trial.directionChangeDeg significantDigits:2],
                        trial.directionChangeDeg];
                }
                if (trial.instructTrial) {
                    string = [string stringByAppendingString:@" (Instruction)"];
                }
            }
            break;
        case 1:
            if (!newTrial && reactTimeMS > 0 && reactTimeMS < 10000) {
                string = [NSString stringWithFormat:@"Reaction time %ld ms, %@", reactTimeMS,
                    (rewardMS == 0) ? @"No reward" : [NSString stringWithFormat:@"Reward %.0f ms", rewardMS]];
            }
            break;
        case 2:
            if ([[NSUserDefaults standardUserDefaults] boolForKey:kMTSNoStaircaseKey]) {
                break;
            }
            if (questResults.trials >= 5) {
                if (questResults.confidenceInterval < 30) {
                    string = [NSString stringWithFormat:@"Threshold %.0f\u00B0±%.0f\u00B0, n = %ld",
                              MAX(0, questResults.threshold), questResults.confidenceInterval,
                              questResults.trials];
                }
                else {
                    string = [NSString stringWithFormat:@"Threshold %.0f\u00B0, n = %ld",
                              MAX(0, questResults.threshold), questResults.trials];
                }
            }
            break;
        case 3:
            string = @"";
            break;
        case 4:
            string = [NSString stringWithFormat:@"Mapping Stimulus %ld of %ld",
                      pBS->stimPerBlock - pBS->stimRemainingInBlock + 1, pBS->stimPerBlock];
            break;
        case 5:
            string = [NSString stringWithFormat:@"Block %ld of %ld", pBS->blocksDone + 1, pBS->blockLimit];
            break;
        case 6:
            break;
        case 7:
            string = [NSString stringWithFormat:@"Remaining: %ld stimuli",
                        pBS->stimPerBlock * (pBS->blockLimit - pBS->blocksDone - 1) + pBS->stimRemainingInBlock];
            break;
       default:
            string = NSLocalizedString(@"???", @"Unknown String");
            break;
    }
    cellContents = [[NSAttributedString alloc] initWithString:string attributes:leftFontAttr];
    return cellContents;
}

// MARK: Lablib event handlers

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
}

- (void)questResults:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&questResults length:sizeof(BlockStatus)];
}

- (void)reactTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&reactTimeMS length:sizeof(long)];
}

- (void)reward:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&rewardMS length:sizeof(long)];
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&trial length:sizeof(TrialDesc)];
    newTrial = YES;
    rewardMS = 0;
    reactTimeMS = LONG_MIN;
    [self->trialTable reloadData];
    [self->percentTable reloadData];
    [symbolView setVisualStimState:kSymbolBlank optoStimState:kSymbolBlank];
    symbolView.needsDisplay = YES;
    [self writeDayCounts]; 
}

@end
