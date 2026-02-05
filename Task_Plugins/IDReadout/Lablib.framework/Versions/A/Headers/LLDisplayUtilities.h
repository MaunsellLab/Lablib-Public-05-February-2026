/*
 *  DisplayUtilities.h
 *  Lablib
 *
 *  Created by Geoff Ghose on Sat Dec 06 2003.
 *  Copyright 2003-2023. All rights reserved.
 *
 */

typedef struct {
    double red;
    double green;
    double blue;
} RGBDouble;

typedef struct {
    float red;
    float green;
    float blue;
} RGBFloat;

typedef struct {
	RGBDouble	cardinalGreen;
	RGBDouble	cardinalYellow;
	RGBDouble	equalEnergy;
} ColorPatches;

ColorPatches computeKdlColors(RGBDouble CIEx, RGBDouble CIEy);
