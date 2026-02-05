/*
ARFStimuli.h
*/

#import "ARF.h"

@interface ARFStimuli : NSObject {

	float					fixSizePix;
	LLFixTarget				*fixSpot;
	BOOL					fixSpotOn;
	BOOL					stimulusOn;
    NSTimeInterval      expireTime;
}

- (void)drawFixSpot;
- (void)erase;
- (LLFixTarget *)fixSpot;
- (void)startStimSequence:(BOOL)state;
- (BOOL)stimulusOn;

@end
