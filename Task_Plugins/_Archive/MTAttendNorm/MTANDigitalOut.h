//
//  MTANDigitalOut.h
//
//  Created by Marlene Cohen on 12/6/07.
//  Copyright 2007 . All rights reserved.
//

#import "MTAN.h"
#import <LablibITC18/LablibITC18.h>

@interface MTANDigitalOut : NSObject {

	LLITC18DataDevice		*digitalOutDevice;
	double					lastTime;
	NSLock					*lock;
}

- (BOOL)outputEvent:(long)event withData:(long)data;
- (void)outputWord:(long)word;

@end
