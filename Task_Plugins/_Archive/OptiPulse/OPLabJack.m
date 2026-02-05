//
//  OPLabJack.m
//  OptiPulse
//  Copyright 2016. All rights reserved.
//

#import "OPLabJack.h"

@implementation OPLabJack

-(void)dealloc;
{
	[lock release];
	[super dealloc];
}

-(id) init;
{
	if ((self = [super init])) {
		labJackDevice = (LabJackU6DataDevice *)[[task dataController] deviceWithName:@"LabJackU6"];
		if (labJackDevice == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:@"OPLabJack" informativeText:
                                                    @"Can't find data device named \"LabJackU6\""];
				exit(0);
		}
		lock = [[NSLock alloc] init];
	}
	return self;
}

- (BOOL)outputEvent:(long)event withData:(long)data;
{
	if (labJackDevice == nil) {
		return NO;
	}
	[lock lock];
	[labJackDevice digitalOutputBits:(event | 0x800)];
	[labJackDevice digitalOutputBits:(data & 0x7ff)];
	[lock unlock];
//	NSLog(@"LabJack %lx %lx", (event | 0x800), (data & 0x7ff));
	return YES;
}

@end
