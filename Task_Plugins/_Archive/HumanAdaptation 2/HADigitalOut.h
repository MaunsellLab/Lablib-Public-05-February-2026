//
//  HADigitalOut.h
//  OrientationChange
//
//  Created by Marlene Cohen on 12/6/07.
//  Copyright 2007 . All rights reserved.
//

#import <LablibITC18/LablibITC18.h> 

@interface HADigitalOut : NSObject {

	LLITC18DataDevice		*digitalOutDevice;
	NSLock					*deviceLock;

}

- (BOOL)outputEvent:(long)event withData:(long)data;

@end
