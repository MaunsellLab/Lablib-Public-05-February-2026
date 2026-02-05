//
//  ARFDigitalOut.h
//  ARFMap
//
//  Created by Poseidon on 1/5/18.
//
//

#import "ARF.h"
#import "LablibITC18.h"

@interface ARFDigitalOut : NSObject {
    
    LLITC18DataDevice		*digitalOutDevice;
    NSLock					*lock;
    
}

- (BOOL)outputEvent:(long)event withData:(long)data;

@end

