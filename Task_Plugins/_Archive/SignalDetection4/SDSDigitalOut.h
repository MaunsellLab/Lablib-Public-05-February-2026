//
//  SDSDigitalOut.h
//  SignalDetection4
//
//  Copyright 2007 . All rights reserved.
//

#import "SDS.h"
#import <LablibITC18/LablibITC18.h>

@interface SDSDigitalOut : NSObject {

	LLITC18DataDevice		*digitalOutDevice;
	NSLock					*lock;

}

- (BOOL)outputEvent:(long)event withData:(long)data;

@end
