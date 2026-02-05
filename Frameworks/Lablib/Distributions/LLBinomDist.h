//
// LLBinomDist.h
// Lablib
//
// Copyright 2004-2026 All rights reserved.
//

#import <Lablib/LLDistribution.h>

@interface LLBinomDist : NSObject <LLDistribution> {

    @protected
    long	errorType;
    double 	n;
    double	sumsq;
}

@property (readonly) double sum;

@end
