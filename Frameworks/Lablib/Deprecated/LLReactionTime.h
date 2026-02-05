//
//  LLReactionTime.h
//  Lablib
//
//  Created by John Maunsell on 9/1/20.
//

#ifndef LLReactionTime_h
#define LLReactionTime_h

#import <Foundation/Foundation.h>
#import <Lablib/LLStandardDataEvents.h>

@interface LLReactionTime : NSObject {

}

@property long diodeTrialTimeMS;                            // photodiode trial time (pd time - lever down time)
@property double leverDownDayTimeS;                         // time of day lever went down for current trial
@property long prestimTimeMS;                               // expected delay between lever down and stimulus on
@property long reactMS;                                     // end of reaction time window
@property long reactTimeMS;                                 // reaction time (response time - stim time)
@property long responseTrialTimeMS;                         // response trial time (response time - lever down time)
@property double stimulusOnDayTimeS;
@property double trialStartDayTimeS;                        // time of day collection started at beginning of trial
@property long tooFastMS;

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithPrefix:(NSString *)prefix;
- (void)markLeverDown;
- (void)markResponseTrialTime:(long)responseTrialTimeMS;    // mark the time of the response
- (void)markStimulusOn;
- (EOTType)processResponse;
- (void)startTrial:(long)prestimMS;

@end
#endif /* LLReactionTime_h */
