//
//  DRFSpikeController.h
//  DotsRFMap
//
//  Copyright 2006-2012. All rights reserved.
//

#import "DRF.h"
#import <Lablib/LLScrollZoomWindow.h>

#define kMaxSpikeMS				10000
#define	kLocations				3

@interface DRFSpikeController : LLScrollZoomWindow {

}

- (void)checkParams;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end

