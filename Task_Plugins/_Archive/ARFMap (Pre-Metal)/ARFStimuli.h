/*
ARFStimuli.h
*/

#import "ARF.h"

@interface ARFStimuli : NSObject <LLVisualStimOwner>  {

	float					fixSizePix;
}

@property (retain) LLFixTarget *fixSpot;
@property BOOL fixSpotOn;
@property BOOL stimulusOn;

- (void)releaseStimuli;
- (void)setFixSpotState:(BOOL)state;
- (void)startStimSequence:(BOOL)state;
- (BOOL)stimulusOn;
- (void)stopAllStimuli;


@end
