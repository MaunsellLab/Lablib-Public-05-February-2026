//
//  Utilities.m
//  SpatialRFMap
//
//  Created by maunsell on 9/22/09.
//  Copyright 2009 Harvard Medical School. All rights reserved.
//

#import "Utilities.h"


void announceEvents(void) {
    long longValue;
	
	longValue = [[task defaults] integerForKey:SRFMTaskTypeKey];
	[[task dataDoc] putEvent:@"taskType" withData:&longValue];
}

