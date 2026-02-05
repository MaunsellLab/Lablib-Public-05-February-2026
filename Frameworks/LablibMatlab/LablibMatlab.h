//
// LablibMatlab.h
// LablibMatlab
//
// Copyright 2017-2026 All rights reserved.
//
// LablibMatlab.framework builds without reference to Lablib, and get embedded
// in Knot.  At run time it checks for the presence of the Matlab dylib, returning nil if it's not there. So Knot
// will now run gracefully on machines with or without Matlab support.
//
// Knot will not build on machines without Matlab, however. To deal with this, the Lablib
// workspace includes a build scheme called "Build All No Matlab".  This will build a version of Knot that doesn't
// include any Matlab support, but will run normally otherwise. Knot plugins will also run, and simply
// not provide any Matlab services or displays.
//
// The weak library link described below probably isn't needed at all any more.


// Lablib Matlab support is put in a separate framework to make it easier for Lablib to run on machines that do not
// have a Matlab license. Plugins that use Matlab should link against LablibMatlab, but not link any Matlab files
// directly. Further, plugins linking with LablibMatlab should use a weak link. That way, if Matlab is not available
// on a machine, they will work (without Matlab).  The weak-link is in the AllPlugins.xcconfig file, which all
// Lablib plugins should use. That xcconfig, plus the AllProjects.xconfig, will provide the following, which will
// provide access to LablibMatlab, but not require that Matlab libraries be present at run time:
//
// OTHER_LDFLAGS = -weak_framework LablibMatlab
// HEADER_SEARCH_PATHS = $(inherited) /Users/Shared/Lablib/Lablib-Core/Frameworks/LablibMatlab
// FRAMEWORK_SEARCH_PATHS = $(inherited) /Users/Shared/Lablib/Lablib-Core/Frameworks/LablibITC18/build/Development
//                                      /Users/Shared/Lablib/Lablib-Core/Frameworks/LablibMatlab/build/Development
////
// This works because LablibMatlab is the only part of Lablib that links directly against Matlab code, linking
// against libeng.dylib.
//
// Matlab library files can be found using the command "fullfile(matlabroot,'bin',computer('arch'))".  Typically,
// this is something like /Applications/MATLAB_R2021a.app/bin/maci64. LablibMatlab also needs "engine.h", which is a
// location Matlab identifies when queried with "fullfile(matlabroot,'extern','include')".  It will be something like
// "/Applications/MATLAB_R2021a.app/extern/include". These settings should be set in the LablibMatlab xcconfig,
// FrameworkMatlab.xcconfig
//
// HEADER_SEARCH_PATHS = $(LL_MATLAB_PATH)/extern/include
// LIBRARY_SEARCH_PATHS = $(LL_MATLAB_PATH)/bin/maci64 /Applications/MATLAB/sys/os/maci64
// where $(LL_MATLAB_PATH) is defined to be /Applications/MATLAB_R2021a.app, or whatever the current version
// of Matlab is.  This variable is set in the common xcconfig file

#import <Cocoa/Cocoa.h>

// Project version number and string for LablibMatlab.
FOUNDATION_EXPORT double LablibMatlabVersionNumber;
FOUNDATION_EXPORT const unsigned char LablibMatlabVersionString[];

// In this header, you should import all the public headers of your framework

#import <LablibMatlab/LLMatlabEngine.h>
