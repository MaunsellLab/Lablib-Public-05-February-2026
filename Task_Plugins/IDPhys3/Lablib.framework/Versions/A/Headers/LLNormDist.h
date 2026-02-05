//
//  LLNormDist.h
//  Lablib
//
//  Created by John Maunsell on Fri May 09 2003.
//  Copyright 2003-2023. All rights reserved.
//

#import <Lablib/LLDistribution.h>

@interface LLNormDist : NSObject  <LLDistribution> {

long	errorType;
double 	n;
double	sum;
double	sumsq;

}

@end
