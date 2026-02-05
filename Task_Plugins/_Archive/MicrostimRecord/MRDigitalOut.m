//
//  MRDigitalOut.m
//  MicrostimRecord
//
//  Created by Marlene Cohen on 12/6/07.
//  Copyright 2007. All rights reserved.
//

#import "MRDigitalOut.h" 
#import "MRITC18StimTrainDevice.h"

@implementation MRDigitalOut

-(void)dealloc;
{
	[lock release];
	[super dealloc];
}

- (id)init;
{
	if ((self = [super init])) {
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
	[digitalOutDevice digitalOutputBits:(event | 0x8000)];
	[digitalOutDevice digitalOutputBits:(data & 0x7fff)];
	[lock unlock];
	return YES;
}

- (void)setDevice:(MRITC18StimTrainDevice *)device;
{
	digitalOutDevice = device;
}

@end
