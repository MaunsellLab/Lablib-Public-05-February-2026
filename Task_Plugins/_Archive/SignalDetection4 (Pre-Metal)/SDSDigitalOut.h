//
//  SDSDigitalOut.h
//  SignalDetection4
//
//  Created by Marlene Cohen on 12/6/07.
//  Copyright 2007-2020. All rights reserved.
//

#import "SDS.h"
#import <LablibITC18/LablibITC18.h>

@interface SDSDigitalOut : NSObject {

	LLITC18DataDevice		*digitalOutDevice;
	NSLock					*lock;

}

- (BOOL)outputEvent:(long)event withData:(long)data;

@end
