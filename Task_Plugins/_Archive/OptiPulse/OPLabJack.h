//
//  OPLabJack.h
//  OptiPulse
//  Copyright 2016. All rights reserved.
//
// It's a bit clumbsy, but we have to include the header file for the LabJackU6DataDevice to handle the
// compilation here.  It would be better if the relevant text could somehow get embedded into Lablib.
//

#import "OP.h"
#import "LabJackU6DataDevice.h"

@interface OPLabJack : NSObject {

	LabJackU6DataDevice		*labJackDevice;
	NSLock					*lock;
}

- (BOOL)outputEvent:(long)event withData:(long)data;

@end
