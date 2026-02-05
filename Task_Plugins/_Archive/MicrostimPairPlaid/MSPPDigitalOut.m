/*
 *  MSPPDigitalOut.m
 *  MicrostimPairPlaid
 *
 *  Created by Kang and Ghose on 7/8/10.
 *  Based on GRFDigitalOut.m
 *
 */

#import "MSPP.h" //for task
#import "MSPPDigitalOut.h" 

@implementation MSPPDigitalOut

-(void)dealloc;
{
	[lock release];
	[super dealloc];
}

-(id) init;
{
	if ((self = [super init])) {
		NSLog(@"Trying to initialize event stamper");
		//For MicrostimPairPlaid on rig Maunsell Lab 2 we should use the second ITC for this thing
		digitalOutDevice = (LLITC18DataDevice *)[[task dataController] deviceWithName:@"ITC-18 1"];
		if (digitalOutDevice == nil) {
			NSRunAlertPanel(@"MSPPDigitalOut",  @"Can't find data device named \"%@\", Will quit.", 
							@"OK", nil, nil, @"ITC-18 1");
				exit(0);
			}
		lock = [[NSLock alloc] init];
	}
	return self;
}

- (BOOL)outputEvent:(long)event withData:(long)data;
{
	if (digitalOutDevice == nil) {
		NSLog(@"No event stamper device");	
		return NO;
	}
	[lock lock];
	[digitalOutDevice digitalOutputBits:(event | 0x8000)];
	[digitalOutDevice digitalOutputBits:(data & 0x7fff)];
	[lock unlock];
	NSLog(@"Digital out %x %x", (event | 0x8000), (data & 0x7fff));
	return YES;
}

@end