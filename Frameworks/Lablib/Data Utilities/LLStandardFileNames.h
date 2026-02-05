//
// LLStandardFileNames.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <AppKit/AppKit.h>

extern NSString	*LLLastFileNameKey;
extern NSString	*LLDataFileExtention;

@interface LLStandardFileNames : NSObject {

}

+ (NSArray *)allowedFileTypes;
+ (BOOL)alphaIncrement:(const char *)cString characters:(long)length;
+ (NSString *)defaultDirPath;
+ (NSString *)defaultFileExtension;
+ (NSString *)defaultFileName;
+ (BOOL)findOrCreateDirectory:(NSString *)path;
+ (BOOL)numIncrement:(const char *)cString characters:(long)length;
+ (BOOL)standardNameFormat:(NSString *)fileName;

@end
