//
// LLMatlabEngine.m
// Lablib
//
// Copyright 2017-2026 All rights reserved.
//

#import "LLMatlabEngine.h"
typedef uint16_t char16_t;                  // Matlab engine.h refers to a type that isn't defined by CLANG
#import "engine.h"
#include "TargetConditionals.h"

#define kLLMatlabDoCommandsKey      @"LLMatlabDoCommands"
#define kLLMatlabDoResponsesKey     @"LLMatlabDoResponses"
#define kLLMatlabDoErrorsKey        @"LLMatlabDoErrors"
#define kLLMatlabWindowVisibleKey   @"kLLMatlabWindowVisible"

// pEngine is a class variable because there should only be one engine running at a time.  Additionally,
// this means that everyone who uses "Lablib" won't have to include the path to the folder containing the Matlab
// header, engine.h.

Engine  *pEngine;

@implementation LLMatlabEngine : NSWindowController

- (void)addMatlabPathForApp;
{
    NSString *appMatlabString;

    appMatlabString = [NSString stringWithFormat:@"addpath(genpath('%@/Matlab/'))", [NSBundle mainBundle].resourcePath];
    [self evalString:appMatlabString postResult:NO];
}

- (void)addMatlabPathForPlugin:(NSString *)pluginName;
{
    NSString *matlabPath;
    
    NSString *fullName = [pluginName stringByAppendingString:@".plugin"];
    NSString *pluginsDirectoryPath = [[NSBundle mainBundle] builtInPlugInsPath];
    NSArray<NSString *> *contentsOfPluginsDirectory =
                    [[NSFileManager defaultManager] contentsOfDirectoryAtPath:pluginsDirectoryPath  error:nil];
    for (matlabPath in contentsOfPluginsDirectory) {
        if ([matlabPath hasSuffix:fullName]) {
            matlabPath = [matlabPath stringByAppendingString:@"/Contents/Resources/Matlab/"];
             [self evalString:[NSString stringWithFormat:@"addpath(genpath('%@/%@'))", 
                pluginsDirectoryPath, matlabPath] postResult:NO];
            break;
        }
    }
    if (matlabPath == nil) {
        NSLog(@"LLMatlabEngine: Failed to find Matlab resources for %@", pluginName);
    }
}

- (IBAction)clearData:(id)sender;
{
    SEL clearMatlabData = NSSelectorFromString(@"clearMatlabData:");
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
    if ([NSApp respondsToSelector:clearMatlabData]) {
        [NSApp performSelector:clearMatlabData withObject:self.window];
    }
#pragma clang diagnostic pop
}

- (void)close;
{
#if TARGET_CPU_X86_64
  // Code meant for the arm64 architecture here.
   if (pEngine != nil) {
        engClose(pEngine);
    }
#endif
    pEngine = nil;
}

- (void)dealloc;
{
    self.launchLock = nil;
    self.commandBuffer = nil;
    self.postBuffer = nil;
    [[NSUserDefaults standardUserDefaults] setBool:self.window.visible forKey:kLLMatlabWindowVisibleKey];
}

// LLMatlabEngine requires that symbolic link files be set up to access the correct Matlab files.  Generally we
// need one for Intel machines, and one for Apple machines.  The Unix commands are typically:
// ln -s MATLAB_2023b.app MATLAB_A64
// ln -s MATLAB_2023a.app MATLAB_I64
// where A64 and I64 point to the Apple and Intel versions, respectively.  This can be removed when either
// Mathworks provides universal versions, or we stop supporting Intel machines.

- (instancetype)init;
{
    NSString *matlabPath = nil;
    NSString *macString;

    // First check that Matlab is installed on this machine
    NSFileManager *fm = [NSFileManager defaultManager];
#if TARGET_CPU_ARM64
    matlabPath = @"/Applications/MATLAB_A64";
    macString = @"maca64";
#else // TARGET_CPU_X86_64
    matlabPath = @"/Applications/MATLAB_I64";
    macString = @"maci64";
#endif
    if (![fm fileExistsAtPath:matlabPath]) {
        NSError *error;
        NSLog(@"LLMatlabEngine: Failed to find architecture-specific Matlab path");
        NSArray<NSString *>*appNames = [fm contentsOfDirectoryAtPath:@"/Applications" error:&error];
        if ([appNames containsObject:@"MATLAB"]) {
            matlabPath = @"/Applications/MATLAB";
        }
        // If link doesn't exist search for a Intel configuration, take the most recent Matlab version
        else {
            matlabPath = nil;
            NSString *pattern = @"^MATLAB_R[0-9]{4}[ab]\\.app$";
            NSRegularExpression* regex = [NSRegularExpression regularExpressionWithPattern:pattern options:0 error:&error];
            for (NSString *appName in appNames) {
                if ([appName rangeOfString:@"MATLAB_R20"].location != NSNotFound) {
                    if ([regex numberOfMatchesInString:appName options:0 range:NSMakeRange(0, [appName length])] == 1) {
                        if (matlabPath == nil) {
                            matlabPath = appName;
                        }
                        else if ([matlabPath compare:appName] == NSOrderedAscending) {
                            matlabPath = appName;
                        }
                    }
                }
            }
            if (matlabPath != nil) {
                matlabPath = [@"/Applications/" stringByAppendingString:matlabPath];
            }
        }
    }
    if (matlabPath == nil) {
        NSLog(@"LLMatlabEngine: Matlab app not found");
        NSAlert *theAlert = [[NSAlert alloc] init];
        theAlert.messageText = @"LLMatlabEngine";
        theAlert.informativeText = @"Matlab resources were requested, but Matlab not found on this machine";
        [theAlert runModal];
        return nil;
    }
    if (![fm fileExistsAtPath:[NSString stringWithFormat:@"%@/bin/%@/libeng.dylib", matlabPath, macString]]) {
        NSLog(@"LLMatlabEngine: libeng.dylib not found");
        NSAlert *theAlert = [[NSAlert alloc] init];
        theAlert.messageText = @"LLMatlabEngine";
        theAlert.informativeText = @"Matlab resources were requested, but Matlab has not been configured on this machine";
        [theAlert runModal];
        return nil;
    }
    
    // Matlab installed, safe to initialize
    if ((self = [super init]) == nil) {
        return nil;
    }
    if (pEngine == nil) {
        NSArray *theArray;
        NSMutableDictionary *defaultSettings = [[NSMutableDictionary alloc] init];
        defaultSettings[kLLMatlabDoCommandsKey] = @YES;
        defaultSettings[kLLMatlabDoResponsesKey] = @YES;
        defaultSettings[kLLMatlabDoErrorsKey] = @YES;
        [[NSUserDefaults standardUserDefaults] registerDefaults:defaultSettings];

        attrBlack = @{NSForegroundColorAttributeName: [NSColor blackColor]};
        attrBlue = @{NSForegroundColorAttributeName: [NSColor blueColor]};
        attrRed = @{NSForegroundColorAttributeName: [NSColor redColor]};

        _commandBuffer = [[NSMutableArray alloc] init];
        _postBuffer = [[NSMutableArray alloc] init];
        _launchLock = [[NSLock alloc] init];

        engineLock = [[NSLock alloc] init];
        [[NSBundle bundleForClass:[self class]] loadNibNamed:@"LLMatlabEngine" owner:self topLevelObjects:&theArray];
        topLevelObjects = theArray;
        if ([[NSUserDefaults standardUserDefaults] boolForKey:kLLMatlabWindowVisibleKey] || YES) {
            [self.window makeKeyAndOrderFront:self];
        }
        _launching = YES;                               // set here, takes a while for NSThread to run
        [NSThread detachNewThreadSelector:@selector(launchMatlabEngine:) toTarget:self withObject:matlabPath];
    }
    return self;
}

- (NSString *)evalString:(NSString *)string;
{
    return [self evalString:string postResult:YES];
}

- (NSString *)evalString:(NSString *)string postResult:(BOOL)doPosting;
{
    return [self evalString:string postResult:doPosting ignoreLaunchLock:NO];
}

// Ask Matlab to evaluate a string.  We bundle every string in a "try/catch" block, so that if there is an error the
// text will return to us, rather than going to stderr.  We include a diagnostic "disp()" command, which lets us
// distinguish Matlab errors from other other Matlab responses.

// Note: For some reason, some of the exceptions coming back from Matlab seems to have no "stack" entry.  In that
// case, the command to ask for the information at ex.stack(1) causes Matlab to give up and send a message about
// 'index exceeds matrix limit' to stderr.  So I've put in a check on the length of the stack.

- (NSString *)evalString:(NSString *)string postResult:(BOOL)doPosting ignoreLaunchLock:(BOOL)ignoreLock;
{
    NSRange errorCodeRange;
    NSString *commandStr, *outputStr, *subStr, *formatting;

    // If we are still launching, buffer the commands. They will be executed by -launchMatlabEngine once it has
    // the engine launched. -launchMatlabEngine locks _launchLock and sets ignoreLaunchLock to YES when it sends
    // the buffered commands. _launchLock is used here to make sure that the string and doPosting arguments are
    // stored in the same order. If it is locked, that means that -launchMatlabEngine is currently draining the buffers,
    // so we just wait for that to complete.

    if (!ignoreLock && self.launching) {
        [self.launchLock lock];                 // get the lock
        if (self.launching) {                   // locked and still launching
            [self.commandBuffer addObject:string];
            [self.postBuffer addObject:[NSNumber numberWithBool:doPosting]];
            [self.launchLock unlock];
            return nil;
        }
        [self.launchLock unlock];               // launch finished before we got the lock, do evalString now
    }
    if (pEngine == nil) {       // there might be no Matlab engine to run. If so, just return.
        return nil;
    }
    [engineLock lock];
    formatting = @"'File: %s, Function: %s, Line: %djhrmNEWLINE'";
    commandStr = [NSString stringWithFormat:
                  @"try,%@,"
                  "catch ex,"
                  "display('jhrmERROR'),"
                  "if length(ex.stack) > 0,"
                    "[~,name,~]=fileparts(ex.stack(1).file);,"
                    "display(sprintf(%@, name, ex.stack(1).name, ex.stack(1).line)),"
                  "end,"
                  "display(ex.message),"
                  "end",
                  string, formatting];
    int result = engEvalString(pEngine, commandStr.UTF8String);
    if (result != 0) {
        NSLog(@"LLMatlabEngine:evalString: engEvalString returned %d", result);
    }
    [engineLock unlock];
    
    [self preparePosting:[string stringByAppendingString:@"\n"] enabledKey:kLLMatlabDoCommandsKey];
    if (strlen(outputBuffer) > 0) {
        outputStr = [@(outputBuffer)   // prettify: remove '\n's and '  's
                        stringByReplacingOccurrencesOfString:@"\n" withString:@" "];
        outputStr = [outputStr stringByReplacingOccurrencesOfString:@"  " withString:@" "];
        outputStr = [outputStr stringByReplacingOccurrencesOfString:@"jhrmNEWLINE" withString:@"\n\t"];
        if (doPosting) {
            errorCodeRange = [outputStr rangeOfString:@" jhrmERROR"];
            if (errorCodeRange.length == 0) {
                [self preparePosting:[NSString stringWithFormat:@"  %@\n", outputStr]
                                                                            enabledKey:kLLMatlabDoResponsesKey];
            }
            else if (errorCodeRange.location == 2) {                // whole message is an error message
                subStr = [outputStr substringFromIndex:(errorCodeRange.length + 3)];    // strip error code
                [self preparePosting:[NSString stringWithFormat:@"  >>%@\n", subStr] enabledKey:kLLMatlabDoErrorsKey];
            }
            else {                                                  // normal message precedes error message
                subStr = [outputStr substringToIndex:errorCodeRange.location];    // strip error code
                [self preparePosting:[NSString stringWithFormat:@"  %@\n", subStr] enabledKey:kLLMatlabDoResponsesKey];
                subStr = [outputStr substringFromIndex:(errorCodeRange.location + errorCodeRange.length + 1)];
                [self preparePosting:[NSString stringWithFormat:@"  >>%@\n", subStr] enabledKey:kLLMatlabDoErrorsKey];
            }
        }
        return outputStr;
    }
    else {
        return nil;
    }
}

- (void)launchMatlabEngine:(NSString *)path;
{
#if TARGET_CPU_ARM64
  // Code meant for the arm64 architecture here.
    NSLog(@"LLMatlabEngine: Launching Apple Silicon Matlab");
#elif TARGET_CPU_X86_64
    // Code meant for the x86_64 architecture.
    NSLog(@"LLMatlabEngine: Launching Intel Matlab");
#endif
    NSString *outputStr;
    NSNumber *doPost;

    [engineLock lock];
    NSString *openString = [NSString stringWithFormat:@"/bin/csh -c %@/bin/matlab", path];
    if (!(pEngine = engOpen([openString UTF8String]))) {
        NSLog(@"LLMatlabEngine: Can't start Matlab engine");
        [engineLock unlock];
        _launching = NO;
        return;
    }
    NSLog(@"LLMatlabEngine: Matlab launched");
    outputBuffer[kBufferLength - 1] = '\0';                     // Matlab won't null terminate C strings
    engOutputBuffer(pEngine, (char *)outputBuffer, kBufferLength);

    // Display the Matlab version that's running

    engEvalString(pEngine, "builtin('version')");
    [engineLock unlock];
    if (strlen(outputBuffer) > 0) {
        outputStr = [@(outputBuffer)   // prettify: remove '\n's and '  's
                     stringByReplacingOccurrencesOfString:@"\n" withString:@""];
        outputStr = [outputStr stringByReplacingOccurrencesOfString:@">> ans =" withString:@""];
        [self preparePosting:[NSString stringWithFormat:@"Matlab Version %@\n", outputStr]
                  enabledKey:kLLMatlabDoResponsesKey];
    }
    // Any commands that arrived while we were launching Matlab will have been buffered.  Execute them now in the
    // order that they were received.
    [self.launchLock lock];
    while ([self.commandBuffer count] > 0) {
        doPost = [self.postBuffer objectAtIndex:0];
        [self evalString:[self.commandBuffer objectAtIndex:0] postResult:[doPost boolValue] ignoreLaunchLock:YES];
        [self.commandBuffer removeObjectAtIndex:0];
        [self.postBuffer removeObjectAtIndex:0];
    }
    _launching = NO;
    [self.launchLock unlock];
    [[NSNotificationCenter defaultCenter] postNotificationName:kLLMatlabDidLaunchKey object:self];
}

- (void)post:(NSAttributedString *)attrStr;
{
    [consoleView.textStorage appendAttributedString:attrStr];
    [consoleView scrollRangeToVisible:NSMakeRange(consoleView.textStorage.length, 0)];
}

- (void)preparePosting:(NSString *)string enabledKey:(NSString *)key
{
    NSAttributedString *attrStr;

    if ([string isEqualToString:@"  >> \n"]) {                          // don't post the Matlab prompt
        return;
    }
    if (![[NSUserDefaults standardUserDefaults] boolForKey:key]) {
        return;
    }
    if ([key isEqualToString:kLLMatlabDoErrorsKey]) {
        attrStr = [[NSAttributedString alloc] initWithString:string attributes:attrRed];
    }
    else if ([key isEqualToString:kLLMatlabDoResponsesKey]) {
        attrStr = [[NSAttributedString alloc] initWithString:string attributes:attrBlue];
    }
    else  {
        attrStr = [[NSAttributedString alloc] initWithString:string attributes:attrBlack];
    }
    [self performSelectorOnMainThread:@selector(post:) withObject:attrStr waitUntilDone:NO];
}

- (IBAction)windowFront:(id)sender;
{
    [self evalString:@"shg"];
}

@end 
