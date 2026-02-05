//
//  LLMathUtil.h
//  Lablib
//
//  Created by John Maunsell on 2/8/07.
//  Copyright 2007-2023 All rights reserved.
//

#define kPI                  (atan(1) * 4)
#define k2PI                 (atan(1) * 4 * 2)
#define kRadiansPerDeg      (kPI / 180.0)
#define kDegPerRadian        (180.0 / kPI)

@interface LLMathUtil : NSObject {

}

+ (NSPoint)azimuthAndElevationFromEccentricity:(float)eccDeg andPolarAngleDeg:(float)polarAngleDeg;
+ (NSPoint)eccentricityAndPolarAngleFromAzimuth:(float)aziDeg andElevation:(float)eleDeg;

@end
