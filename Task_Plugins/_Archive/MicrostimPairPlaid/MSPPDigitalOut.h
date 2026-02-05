/*
 *  MSPPDigitalOut.h
 *  MicrostimPairPlaid
 *
 *  Created by Kang and Ghose on 7/8/10.
 *  Based on GRFDigitalOut
 */

#import "MSPP.h"
#import <LablibITC18/LablibITC18.h>

@interface MSPPDigitalOut : NSObject {
	
	LLITC18DataDevice		*digitalOutDevice;
	NSLock					*lock;
	
}

- (BOOL)outputEvent:(long)event withData:(long)data;

@end