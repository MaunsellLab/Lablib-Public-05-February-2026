//
//  LLDiodeStimulus.m
//  Lablib
//
//  Created by John Maunsell on Thu Feb 12 2004.
//  Copyright (c) 2006. All rights reserved.
//

#import "LLDiodeStimulus.h"

#define kSlices     16

@implementation LLDiodeStimulus

// The draw function assumes than an OpenGL context has already been properly set up.

- (void)draw;
{    
    long index;
    float angle;

    if (!self.state) {
        return;
    }
    glPushMatrix();
    glColor4f(1.0, 1.0, 1.0, 1.0);
    glTranslatef(azimuthDeg, elevationDeg, 0);
    glBegin(GL_TRIANGLE_FAN);
    glVertex2f(0.0, 0.0);
    for (index = 0; index < kSlices; index++) {
        angle = index * (2.0 * kPI / kSlices);
        glVertex2f(cosf(angle) * radiusDeg, sinf(angle) * radiusDeg);
    }
    glVertex2f(radiusDeg, 0);
    glEnd();

    glPopMatrix();
}

@end
