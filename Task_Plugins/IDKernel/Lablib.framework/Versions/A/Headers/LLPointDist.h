//
//  LLPointDist.h
//  Lablib
//
//  Created by John Maunsell on 4/21/07.
//  Copyright 2007-2023 All rights reserved.
//

#import <Lablib/LLDistribution.h>

@interface LLPointDist : NSObject  <LLDistribution> {

	double	value;
	double	sum;
	double	sumsq;
}

@property double lowerError;
@property (readonly) double mean;
@property (readonly) double n;
@property (readonly) double se;
@property (readonly) double std;
@property double upperError;
@property (readonly) double var;

@end
