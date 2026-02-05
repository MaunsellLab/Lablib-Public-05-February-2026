//
//  MSDigitalOut.h
//  MemorySaccade
//
//  Created by Marlene Cohen on 12/6/07.
//  Copyright 2007-2020. All rights reserved.
//

#import "MS.h"
#import "LablibITC18.h" 

@interface MSDigitalOut : NSObject {

	LLITC18DataDevice		*digitalOutDevice;
	NSLock					*lock;

}

- (BOOL)outputEvent:(long)event withData:(long)data;

@end
