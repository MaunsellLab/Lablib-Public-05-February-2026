//
//  JLNormDist.m
//  MTAttention
//
//  Created by Joonyeol Lee on 9/12/05.
//  Copyright 2005 __MyCompanyName__. All rights reserved.
//

#import "JLNormDist.h"


@implementation JLNormDist

- (void)addValue:(double)value Ss:(double)ss Count:(long)count;
{
    n += (float)count;
    sum += value;
    sumsq += ss;
}


@end
