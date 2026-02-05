//
// LLPointDist.m
// Lablib
//
// Copyright 2007-2026 All rights reserved.
//
// LLPointDist isn't a distribution at all, it is just a value with upper and lower
// confidence intervals (errors).  It exists to simplify plotting, where LLPlotView
// expects to receive an NSArray containing <LLDistribution> objects.  Using LLPointDist,
// you can get LLPlotView to plot a line with error bars, even if you don't have a 
// real distribution 

#import <Lablib/LLPointDist.h>

@implementation LLPointDist

- (void)addValue:(double)newValue;
{
	value = _mean = newValue;
	_n = 1.0;
    _std = _var = 0.0;
}

- (void)clear;
{
	_n = value = _lowerError = _upperError = 0;
}

- (double)se;
{
	return fabs(self.upperError + self.lowerError) / 2.0;
}
	
- (void)setErrorType:(long)errorType;
{
}

- (void)subtractValue:(double)value;
{
}

@end
