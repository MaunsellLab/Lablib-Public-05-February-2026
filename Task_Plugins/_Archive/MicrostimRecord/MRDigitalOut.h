//
//  MRDigitalOut.h
//  MicrostimRecord
//
//  Created by Marlene Cohen on 12/6/07.
//  Copyright 2007 . All rights reserved.
//

#import "MR.h"
#import "MRITC18StimTrainDevice.h"

@interface MRDigitalOut : NSObject {

	MRITC18StimTrainDevice	*digitalOutDevice;
	NSLock					*lock;

}

- (BOOL)outputEvent:(long)event withData:(long)data;
- (void)setDevice:(MRITC18StimTrainDevice *)device;

@end
