//
// ABSummaryController.m
//
// Window with summary information trial events.
//
// Copyright 2006-2026. All rights reserved.

#define NoGlobals

#import "AB.h"
#import "ABSummaryController.h"
#import "ABUtilities.h"
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLSettingsController.h>

#define kTrialTableRows     8

#define kABSummaryWindowComputerKey @"ABSummaryWindowComputer"
#define kABSummaryWindowCorrectKey @"ABSummaryWindowCorrect"
#define kABSummaryWindowCorrectRejectKey @"ABSummaryWindowCorrectReject"
#define kABSummaryWindowFalseAlarmKey @"ABSummaryWindowFalseAlarm"
#define kABSummaryWindowMissedKey @"ABSummaryWindowMissed"
#define kABSummaryWindowTotalKey @"ABSummaryWindowTotal"

#define FULLKEY(key) ([NSString stringWithFormat:@"%@%@", key, (type == kRightTarget) ? @"R" : @"L"])

enum {kBlankRow0 = kMaxNumEOTDisplayed, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow, kTableRows};
enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};
#define kEOTEarly   kEOTQuit

@interface ABSummaryController()

@property (assign, nonatomic) TrialDesc trial;

@end

@implementation ABSummaryController
{
    BlockStatus blockStatus;
    long eotCode;
    long reactTimeMS;
    char rightTargetChar;
    char leftTargetChar;
    long trialCount;
    TargetType type;
}

- (instancetype)initWithTask:(LLTaskPlugIn *)theTask targetType:(TargetType)summaryType;
{
    NSString *displayedNames[] = {@"Hit", @"Miss", @"Corr. Rej.", @"F. Alarm"};

    if ((self = [super initWithTask:theTask]) != nil) {
        dayPlot.eotTypes = recentPlot.eotTypes = self.numEOTDisplayed = sizeof(displayedNames) / sizeof(Ptr);
        for (long eot = 0; eot < self.numEOTDisplayed; eot++) {
            self.displayedEOTNames[eot] = displayedNames[eot];
        }
        type = summaryType;
        self.window.frameAutosaveName = (type == kRightTarget) ? @"ABSummaryRight" : @"ABSummaryLeft";
        self.countsKeys = [NSArray arrayWithObjects:
                    FULLKEY(kABSummaryWindowCorrectKey), FULLKEY(kABSummaryWindowMissedKey),
                    FULLKEY(kABSummaryWindowCorrectRejectKey), FULLKEY(kABSummaryWindowFalseAlarmKey),
                    FULLKEY(kABSummaryWindowTotalKey), FULLKEY(kABSummaryWindowComputerKey), nil];
        self.countsValues = [NSArray arrayWithObjects:
                    [NSValue valueWithPointer:&dayEOTs[kMyEOTHit]],
                    [NSValue valueWithPointer:&dayEOTs[kMyEOTMiss]],
                    [NSValue valueWithPointer:&dayEOTs[kMyEOTCorrectReject]],
                    [NSValue valueWithPointer:&dayEOTs[kMyEOTFalseAlarm]],
                    [NSValue valueWithPointer:&dayEOTTotal],
                    [NSValue valueWithPointer:&dayComputer], nil];
       [self readDayCounts];
    }
    return self;
}

// Table at the bottom of the display showing how many trials have been completed
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    NSAttributedString *cellContents;
    NSString *string;
    BlockStatus *pBS = &blockStatus;

    static BOOL initialized = NO;
    
    initialized = (initialized | newTrial);
    if (tableColumn.identifier.intValue != 0) {             // Do nothing if the data buffers are empty
        return @"";
    }
    string = @"";
    switch (row) {
        case 0:
            if (initialized) {
                if (self.trial.type == kRightTrial) {
                    string = [NSString stringWithFormat:@"%s Trial Right %ld", newTrial ? "This" : "Last",
                            self.trial.rightRespIndex];
                }
                else if (self.trial.type == kLeftTrial) {
                    string = [NSString stringWithFormat:@"%s Trial Left %ld", newTrial ? "This" : "Last",
                            self.trial.leftRespIndex];
                }
                else if (self.trial.type == kRightDelayTrial) {
                    string = [NSString stringWithFormat:@"%s Trial Left %ld Right %ld (delay %ld)",
                              newTrial ? "This" : "Last", self.trial.leftRespIndex, self.trial.rightRespIndex,
                              self.trial.rightRespIndex - self.trial.leftRespIndex];
                }
                else if (self.trial.type == kLeftDelayTrial) {
                    string = [NSString stringWithFormat:@"%s Trial Right %ld Left %ld (delay %ld)",
                              newTrial ? "This" : "Last", self.trial.rightRespIndex, self.trial.leftRespIndex,
                              self.trial.leftRespIndex - self.trial.rightRespIndex];
                }
            }
            break;
        case 1:
            if (initialized) {
                string = [NSString stringWithFormat:@"Trial %ld of %ld %@", pBS->numDoneThisBlock + 1,
                    pBS->totalRepsPerBlock, (pBS->numDoneFutureBlocks > 0) ?
                    [NSString stringWithFormat:@"(+%ld)", pBS->numDoneFutureBlocks] : @""];
            }
            break;
        case 2:
            string = [NSString stringWithFormat:@"Block %ld of %ld", pBS->blocksDone + 1, pBS->blockLimit];
            break;
        case 4:
            if (reactTimeMS > 0 && reactTimeMS < 10000) {
                string = [NSString stringWithFormat:@"Reaction Time %ld ms", reactTimeMS];
            }
            break;
        case 3:
        case 5:
        case 6:
        case 7:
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

- (void)rightRespEOT:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    if (type == kRightTarget) {
        [eventData getBytes:&eotCode length:sizeof(long)];
    }
}

- (void)rightReactMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    if (type == kRightTarget) {
        [eventData getBytes:&reactTimeMS length:sizeof(long)];
    }
}

- (void)rightTargetChar:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&rightTargetChar length:sizeof(char)];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    self.window.title = [NSString stringWithFormat:@"%@ Target (%c) Summary",
                        (type == kRightTarget) ? @"Right" : @"Left",
                        (type == kRightTarget) ? rightTargetChar : leftTargetChar];
    [super reset:eventData eventTime:eventTime];
}

- (void)leftReactMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    if (type == kLeftTarget) {
        [eventData getBytes:&reactTimeMS length:sizeof(long)];
    }
}

- (void)leftRespEOT:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    if (type == kLeftTarget) {
        [eventData getBytes:&eotCode length:sizeof(long)];
    }
}

- (void)leftTargetChar:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&leftTargetChar length:sizeof(char)];
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&_trial length:sizeof(TrialDesc)];
    newTrial = YES;
    [self->trialTable reloadData];
    [self->percentTable reloadData];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    newTrial = NO;
    [self->trialTable reloadData];
    [self->percentTable reloadData];
    
    if (eotCode >= kMyEOTHit && eotCode <= kMyEOTFalseAlarm) {
        recentEOTs[eotCode]++;
        recentEOTTotal++;
        dayEOTs[eotCode]++;
        dayEOTTotal++;
        [eotHistory addEOT:eotCode];
        dayPlot.needsDisplay = recentPlot.needsDisplay = YES;
        [self writeDayCounts];
    }
    newTrial = NO;
    [percentTable reloadData];
    [trialTable reloadData];
}

@end
