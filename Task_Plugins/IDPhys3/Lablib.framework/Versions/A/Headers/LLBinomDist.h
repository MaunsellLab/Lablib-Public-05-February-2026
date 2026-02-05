//
//  LLBinomDist.h
//  Lablib
//
//  Created by John Maunsell on Sep 24, 2004.
//  Copyright 2004-2023 All rights reserved.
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
