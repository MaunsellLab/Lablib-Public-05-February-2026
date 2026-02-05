//
// OKSummaryController.m
//
// Window with summary information trial events.
//
// Copyright 2006-2026 All rights reserved.
//

#define NoGlobals

#import "OKSummaryController.h"
#import <Lablib/LLSystemUtil.h>

#define kEOTDisplayTimeS        1.0
#define kLastEOTTypeDisplayed   kEOTIgnored                // Count everything up to kEOTIgnored
#define kPlotBinsDefault        10
#define kTableRows              (kLastEOTTypeDisplayed + 6) // extra for blank rows, total, etc.
#define kTrialTableRows         6
#define kXTickSpacing           100

enum {kBlankRow0 = kLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

#define kOKSummaryAutosaveKey       @"OKSummaryAutosave"
#define kOKSummaryWindowVisibleKey  @"OKSummaryWindowVisible"

#define kOKSummaryWindowBrokeKey    @"OKSummaryWindowBroke"
#define kOKSummaryWindowComputerKey @"OKSummaryWindowComputer"
#define kOKSummaryWindowCorrectKey  @"OKSummaryWindowCorrect"
#define kOKSummaryWindowFailedKey   @"OKSummaryWindowFailed"
#define kOKSummaryWindowIgnoredKey  @"OKSummaryWindowIgnored"
#define kOKSummaryWindowTotalKey    @"OKSummaryWindowTotal"
#define kOKSummaryWindowWrongKey    @"OKSummaryWindowWrong"

@interface OKSummaryController()

@property long acquireN;
@property float acquireTimeS;
@property float lastAcquireTimeS;
@property float sumAcquireTimeS;

@end

@implementation OKSummaryController

float rewardUL;

//- (instancetype)initWithPrefix:(NSString *)taskPrefix;
//{
//    if ((self = [super initWithPrefix:taskPrefix]) != nil) {
//    }
//    return self;
//}

- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    long remainingTrials, doneTrials;
    double timeLeftS;
    NSAttributedString *cellContents;
    NSString *string, *whichString, *rewardString;
    BlockStatus *pBS = &blockStatus;
    
    static BOOL initialized = NO;
    
    initialized = (initialized | newTrial);
    if (tableColumn.identifier.intValue != 0) {     // Return nothing if the data buffers have nothing in them
        return @"";
    }
    switch (row) {
        case 0:
            if (!initialized) {
                string = @" ";
            }
            else {
                if (newTrial) {
                    whichString = @"This";
                    rewardString = @"";
                }
                else {
                    whichString = @"Last";
                    rewardString = (lastEOTCode != kEOTCorrect) ? @"" :
                                                    [NSString stringWithFormat:@" (%.1f µl)", rewardUL];
                }
                if (trial.visualStimType == kGaborType) {
                    string = [NSString stringWithFormat:@"%@ trial %.0f%% contrast %@%@", whichString,
                        trial.visualStimValue, (trial.optoIndex == 0) ? @"" : @"Opto Stim", rewardString];
                }
                else {
                    string = [NSString stringWithFormat:@"%@ trial %.3f mW %@%@", whichString,
                          trial.visualStimValue, (trial.optoIndex == 0) ? @"" : @"Opto Stim", rewardString];
                }
            }
            break;
        case 1:
            string = [NSString stringWithFormat:@"Trial %ld of %ld", pBS->repsDoneThisBlock + 1, pBS->repsPerBlock];
            break;
        case 2:
            string = [NSString stringWithFormat:@"Block %ld of %ld", pBS->blocksDone + 1, pBS->blockLimit];
            break;
        case 3:
            remainingTrials = MAX(0, (pBS->blockLimit - pBS->blocksDone) * pBS->repsPerBlock - pBS->repsDoneThisBlock);
            doneTrials = pBS->blocksDone * pBS->repsPerBlock + pBS->repsDoneThisBlock;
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
        case 4:
            string = @"";
            break;
        case 5:
            if (self.acquireN > 0) {
                string = [NSString stringWithFormat:@"Settle Time %.1f s, Average %.1f s (n = %ld)",
                          newTrial ? self.lastAcquireTimeS : self.acquireTimeS,
                          self.sumAcquireTimeS / self.acquireN, self.acquireN];
            }
            break;
        default:
            string = @"";
            break;
    }
    cellContents = [[NSAttributedString alloc] initWithString:NSLocalizedString(string, nil) attributes:leftFontAttr];
    return cellContents;
}

// MARK: Lablib event handlers

- (void)acquireTimeS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_acquireTimeS length:sizeof(float)];
}

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
}

- (void)reward:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&rewardUL length:sizeof(rewardUL)];
}

- (void)stimulusOnTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [symbolView setVisualStimState:kSymbolOn optoStimState:((trial.optoIndex == 0) ? kSymbolBlank : kSymbolOn)];
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&trial length:sizeof(TrialDesc)];
    newTrial = YES;
    self.lastAcquireTimeS = self.acquireTimeS;
    self.acquireTimeS = 0;
    [symbolView setVisualStimState:kSymbolOff optoStimState:((trial.optoIndex == 0) ? kSymbolBlank : kSymbolOff)];
    [symbolView setNeedsDisplay:YES];
    [self->trialTable reloadData];
    [self->percentTable reloadData];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode;
    
    [eventData getBytes:&eotCode length:sizeof(long)];
    lastEOTCode = eotCode;
    if (eotCode <= kLastEOTTypeDisplayed) {
        recentEOTs[eotCode]++;
        recentEOTTotal++;  
        dayEOTs[eotCode]++;
        dayEOTTotal++;  
    }
    newTrial = NO;
    [eotHistory addEOT:eotCode];
    dispatch_async(dispatch_get_main_queue(), ^{
        [self->percentTable reloadData];
        [self->trialTable reloadData];
        [self->dayPlot setNeedsDisplay:YES];
        [self->recentPlot setNeedsDisplay:YES];
    });
    [symbolView setVisualStimState:kSymbolBlank optoStimState:kSymbolBlank];
    [symbolView setNeedsDisplay:YES];
}

- (void)trialLeverDown:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    self.acquireN++;
    self.sumAcquireTimeS += self.acquireTimeS;
    [symbolView setVisualStimState:kSymbolOff optoStimState:((trial.optoIndex == 0) ? kSymbolBlank : kSymbolOn)];
    [symbolView setNeedsDisplay:YES];
}

@end
