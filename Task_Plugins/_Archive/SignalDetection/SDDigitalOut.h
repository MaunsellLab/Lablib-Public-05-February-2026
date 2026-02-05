//
//  SDDigitalOut.h
//  SignalDetection
//
//  Created by Marlene Cohen on 12/6/07.
//  Copyright 2007 . All rights reserved.
//

#import "SD.h"
#import "LablibITC18.h" 

@interface SDDigitalOut : NSObject {

	LLITC18DataDevice		*digitalOutDevice;
	NSLock					*lock;

}

- (BOOL)outputEvent:(long)event withData:(long)data;

@end
