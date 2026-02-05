//
// ARFDigitalOut.h
// ARFMap
//
// Copyright 2018-2025 All rights reserved.
//
//

#import "ARF.h"
//#import <LablibITC18/LablibITC18.h>

@interface ARFDigitalOut : NSObject {
    
//    LLITC18DataDevice        *digitalOutDevice;
    LLDataDevice        *digitalOutDevice;
    NSLock					*lock;
    
}

- (BOOL)outputEvent:(long)event withData:(long)data;

@end

