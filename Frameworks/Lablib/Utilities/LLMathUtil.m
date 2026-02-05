//
// LLMathUtil.m
// Lablib
//
// Copyright 2007-2026 All rights reserved.
//

#import <AppKit/AppKit.h>
#import <Lablib/LLMathUtil.h>

@implementation LLMathUtil

+ (NSPoint)azimuthAndElevationFromEccentricity:(float)eccDeg andPolarAngleDeg:(float)polarAngleDeg;
{
	float polarAngleRad;
	NSPoint aziEle;

	polarAngleRad = polarAngleDeg / kDegPerRadian;
	aziEle.x = eccDeg * cos(polarAngleRad);
	aziEle.y = eccDeg * sin(polarAngleRad);
	return aziEle;
}

+ (NSPoint)eccentricityAndPolarAngleFromAzimuth:(float)aziDeg andElevation:(float)eleDeg;
{
	NSPoint eccPol;

	eccPol.x = sqrt(aziDeg * aziDeg + eleDeg * eleDeg);
	eccPol.y = kDegPerRadian * atan2(aziDeg / kDegPerRadian, eleDeg / kDegPerRadian);
	return eccPol;
}

@end
