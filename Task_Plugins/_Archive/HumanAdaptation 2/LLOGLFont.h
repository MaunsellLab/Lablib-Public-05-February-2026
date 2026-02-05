//
//  LLOGLFont.h
//  CGL
//
//  Created by kat on Sat Jun 15 2002.
//  Copyright (c) 2001 Katherine Tattersall. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <Cocoa/Cocoa.h>

#import <OpenGL/OpenGL.h>
#include <OpenGL/gl.h>
#include <OpenGL/glu.h>
#include <OpenGL/glext.h>

#define kMaxChar 96

@interface LLOGLFont:NSObject 
{
    GLuint			base;
    unsigned char 	*data[kMaxChar];
    NSFont			*font;
    size_t			height[kMaxChar];
    size_t			max_height;
    size_t			max_width;
    size_t			width[kMaxChar];
    unsigned int    x_offset[kMaxChar];
}

- (id) 	initFont:(NSString *)fontname size:(long)size;		// fontName as defined in NSFont documentation
- (void) writeString:(NSString *)s;
- (void) convertBitmap:(long)number;
-(void)drawLetter:(char)ch context: (CGContextRef)cg_context azimuthDeg:(float)xpos elevationDeg:(float)ypos
            withFont:(const char *)fontname size:(int)size;

@end

void glPrint(LLOGLFont *f, double x, double y, double z, const char *fmt, ...);

