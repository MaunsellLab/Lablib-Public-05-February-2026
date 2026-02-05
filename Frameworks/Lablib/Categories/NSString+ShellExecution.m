//
// NSString+ShellExecution.m
// Lablib
//
// Copyright 2017-2026 All rights reserved.
//

#import "NSString+ShellExecution.h"

@implementation NSString (ShellExecution)

-(NSString *)runAsCommand;
{
    NSTask *task;
    NSFileHandle *file;
    NSPipe *pipe;

    pipe = [NSPipe pipe];
    task = [[NSTask alloc] init];
    [task setLaunchPath: @"/bin/sh"];
    [task setArguments:@[@"-c", [NSString stringWithFormat:@"%@", self]]];
    [task setStandardOutput:pipe];
    file = [pipe fileHandleForReading];
    [task launch];

    return [[NSString alloc] initWithData:[file readDataToEndOfFile] encoding:NSUTF8StringEncoding];
}

@end
