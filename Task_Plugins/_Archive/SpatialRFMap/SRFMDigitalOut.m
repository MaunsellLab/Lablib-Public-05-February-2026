//
//  SRFMDigitalOut.m
//
//  Copyright 2008. All rights reserved.
//

#import "SRFMDigitalOut.h"

#define kMinPeriodS			0.000150
#define kStrobeBit			0x8000
#define kStrobeMask			(~kStrobeBit)

@implementation SRFMDigitalOut

-(void)dealloc;
{
	[lock release];
	[super dealloc];
}

-(id) init;
{
	if ((self = [super init])) {
		digitalOutDevice = (LLITC18DataDevice *)[[task dataController] deviceWithName:@"ITC-18 1"];
		if (digitalOutDevice == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:@"SRFMDigitalOut" informativeText:
                        @"Can't find data device named \"ITC-18 1\", trying \"ITC-18\" instead." ];
//			NSRunAlertPanel(@"SRFMDigitalOut",  @"Can't find data device named \"%@\", trying ITC-18 instead.",
//						@"OK", nil, nil, @"ITC-18 1");
			digitalOutDevice = (LLITC18DataDevice *)[[task dataController] deviceWithName:@"ITC-18"];
			if (digitalOutDevice == nil) {
                [LLSystemUtil runAlertPanelWithMessageText:@"SRFMDigitalOut" informativeText:
                            @"Can't find data device named \"ITC-18\". (Quitting)" ];
//				NSRunAlertPanel(@"SRFMDigitalOut",  @"Can't find data device named \"%@\" (Quitting)",
//							@"OK", nil, nil, @"ITC-18");
				exit(0);
			}
		}
		lock = [[NSLock alloc] init];
	}
	return self;
}

- (BOOL)outputEvent:(long)event withData:(long)data;
{
	if (digitalOutDevice == nil) {
		return NO;
	}
	[lock lock];
	[self outputWord:event];
	[self outputWord:data];
	[lock unlock];
	NSLog(@"Digital out %lx %lx", (event | 0x8000), (data & 0x7fff));
	return YES;
}

- (void)outputWord:(long)word;
{
	word &= kStrobeMask;
	[digitalOutDevice digitalOutputBits:word];
	while (([LLSystemUtil getTimeS] - lastTime) < kMinPeriodS) {};		// Plexon can't think very fast
	[digitalOutDevice digitalOutputBits:word | kStrobeBit];
	lastTime = [LLSystemUtil getTimeS];
	[digitalOutDevice digitalOutputBits:0x0000];
}

@end
