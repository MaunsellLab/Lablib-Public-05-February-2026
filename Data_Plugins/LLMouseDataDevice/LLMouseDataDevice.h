//
// LLMouseDataDevice.h
// Lablib
//
// Copyright 2005-2026. All rights reserved.
//

#import <Lablib/LLDataDevice.h>

#define kLLMouseADChannels				8
#define kLLMouseAOPeriodMS              0.1

#define kLLMouseButtonBitsKey           @"LLMouseButtonBits"
#define kLLMouseGainKey                 @"LLMouseGain"
#define LLMouseXBitsKey                 @"LLMouseXBits"
#define LLMouseYBitsKey                 @"LLMouseYBits"

@interface LLMouseDataDevice : LLDataDevice {

	BOOL				buttonWasDown;
	double 				nextSampleTimeS;
	NSPoint				origin;
    double				timestampRefS;
}

- (void)setMouseState:(long)state;
- (void)setOrigin:(NSPoint)point;

@end
