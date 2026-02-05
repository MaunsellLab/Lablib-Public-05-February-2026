//
// LLNormDist.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLDistribution.h>

@interface LLNormDist : NSObject  <LLDistribution> {

long	errorType;
double 	n;
double	sum;
double	sumsq;

}

@end
