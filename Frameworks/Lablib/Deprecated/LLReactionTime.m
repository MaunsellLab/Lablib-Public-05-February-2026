//
//  LLReactionTime.m
//  Lablib
//
//  Created by John Maunsell on 9/1/20.
//

#import <Lablib/LLReactionTime.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLTextUtil.h>

@interface LLReactionTime()

@property (retain, readonly) NSString *taskPrefix;

@end

@implementation LLReactionTime

- (instancetype)initWithPrefix:(NSString *)prefix;
{
    NSString *theName;
    NSArray *bindNames = @[@"tooFastMS", @"reactMS"];
    
    if ((self = [super init]) != nil) {
        _taskPrefix = prefix;
        NSUserDefaultsController *defaultsController = [NSUserDefaultsController sharedUserDefaultsController];
        for (theName in bindNames) {
            NSString *prefixedName = [LLTextUtil capitalize:theName prefix:_taskPrefix];
            [self bind:theName toObject:defaultsController
                    withKeyPath:[NSString stringWithFormat:@"values.%@", prefixedName]
                    options:(@{NSContinuouslyUpdatesValueBindingOption:@YES})];
        }
    }
    return self;
}

- (void)markLeverDown;
{
    self.leverDownDayTimeS = [LLSystemUtil getTimeS];
}

// Mark the time of the response. Calls are ignored if the leverDownDayTimeS has not been set yet.

- (void)markResponseTrialTime:(long)responseTrialTimeMS;
{
    if (self.leverDownDayTimeS >= 0 && self.responseTrialTimeMS < 0) {  // lever-time based response time
        self.responseTrialTimeMS = responseTrialTimeMS;
    }
}

- (void)markStimulusOn;
{
    self.stimulusOnDayTimeS = [LLSystemUtil getTimeS];
}

- (EOTType)processResponse;
{
    EOTType eotCode;
    
    if (self.leverDownDayTimeS < 0) {                           // no lever down on this trial
        return kEOTIgnored;
    }

    // If the stimulus hasn't been presented, this is a false alarm during the pre-stimulus period.  This will
    // get a negative reaction time assigned.
    
    if (self.stimulusOnDayTimeS < 0) {                         // stim never presented -- false alarm; negative RT
        self.reactTimeMS = ([LLSystemUtil getTimeS] - self.leverDownDayTimeS) * 1000.0 - self.prestimTimeMS;
        return kEOTWrong;
    }
    
    // If no response was made, this was a miss.  Set the reaction time to a fixed interval beyond the limit
    
    if (self.responseTrialTimeMS < 0) {                         // no lever response, use current time
        self.reactTimeMS = self.reactMS + 10000;
        return kEOTFailed;
    }

    // Given the stimulus has been presented and response was made, compute the reaction time and decide whether it
    // was too fast.  If we have a photodiode time, use that directly because it will be more accurate than
    // stimulusOnDataTimeS.
     
    if (self.diodeTrialTimeMS > 0) {
        self.reactTimeMS = self.responseTrialTimeMS - self.diodeTrialTimeMS;
    }
    else {
        self.reactTimeMS = self.responseTrialTimeMS - (self.stimulusOnDayTimeS - self.trialStartDayTimeS) * 1000.0;
    }
    if (self.reactTimeMS < self.tooFastMS) {
        eotCode = kEOTWrong;
    }
    else if (self.reactTimeMS > self.reactMS) {
        eotCode = kEOTFailed;
    }
    else {
        eotCode = kEOTCorrect;
    }
    return eotCode;
}

- (void)startTrial:(long)prestimMS;
{
    self.trialStartDayTimeS = [LLSystemUtil getTimeS];              // save time data events started
    self.prestimTimeMS = prestimMS;
    self.diodeTrialTimeMS = -1;
    self.responseTrialTimeMS = -1;
    self.stimulusOnDayTimeS = -1.0;
    self.leverDownDayTimeS = -1.0;
}

@end

