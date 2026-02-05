//
// LLGitController.m
// Lablib
//
// Copyright 2017-2026 All rights reserved.
//
/* We put ssh key on the lab computers.  It goes on the home directory of mouseuser.
 Although the key is in the name of LablibDaemon, it gives mouseuser permission to read and write into GitHub.
 It is necessary that each new repository on GitHub to give write access to the team mouseReadWrite, which has
 LablibDaemon as a member.
 
 Git is deleting from respository.  I probably need to stop using git commit -a.  Should do git add -a and then git commit?
 
 210818 Git deprecated password support, so we are using SSH everywhere for Knot.  To set this up on a new computer:
 Follow the instructions on GitHub for checking/creating a new SSH key.  Use maunsell@uchicago.edu, install the
 new key into the maunsell account on GitHub. NB: For SSH to work, git must clone the repository using the SSH
 code, not the HTTPS code.
 */

#import <Lablib/LLGitController.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLProgressIndicator.h>
#import "NSString+ShellExecution.h"

@implementation LLGitController

- (void)addAllFiles;
{
    [self doGitCommand:[NSString stringWithFormat:@"%@ add .", self.commandPreamble]];    // add without deleting
}

- (void)commit;
{
    NSString *dateTime = [NSDateFormatter localizedStringFromDate:[NSDate date]
                dateStyle:NSDateFormatterLongStyle timeStyle:NSDateFormatterLongStyle];

    [self doGitCommand:[NSString stringWithFormat:@"%@ commit -m \"Lablib Commit %@\"",
                self.commandPreamble, dateTime]];
}

- (NSString *)doGitCommand:(NSString *)theCommand;
{
    return [self doGitCommand:theCommand logResponse:YES];
}

- (NSString *)doGitCommand:(NSString *)theCommand logResponse:(BOOL)logResponse;
{
    NSString *response;

    response = [theCommand runAsCommand];
    NSLog(@"doGitCommand %@", theCommand);
    if (logResponse) {
        NSLog(@" response: %@", response);
    }
    return response;
}

- (BOOL)pull;
{
    NSString *response;

    response = [self doGitCommand:[NSString stringWithFormat:@"%@ pull", self.commandPreamble]];
    if ([response containsString:@"failed"]) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLGitController: Pull Failed"
                                   informativeText:response];
        return NO;
    }
    return YES;
}

- (void)push;
{
    [self doGitCommand:[NSString stringWithFormat:@"%@ push", self.commandPreamble]];
}

// Check whether a repository exists.  First check that it exists on GitHub, then check locally.
- (BOOL)repositoryExists:(LLTaskPlugIn *)task;
{
    NSString *output, *folderPath;
    NSFileManager *fM;
    BOOL isDirectory;
    static BOOL alreadyWarned = NO;

    output = [self doGitCommand:[NSString stringWithFormat:@"git ls-remote https://github.com/MaunsellLab/%@.git",
                                 task.name] logResponse:NO];
    if (![output containsString:@"HEAD"]) {
        if (alreadyWarned) {
            return NO;
        }
        [LLSystemUtil runAlertPanelWithMessageText:@"No GitHub repository" informativeText:
            [NSString stringWithFormat:@"Could not access a repository named \"%@\" on GitHub", task.name]];
        alreadyWarned = YES;
        return NO;
    }
    folderPath = [NSString stringWithFormat:@"/Users/Shared/Data/%@", task.name];
    fM = [[NSFileManager alloc] init];
    if ([fM fileExistsAtPath:folderPath isDirectory:&isDirectory]) {
        if (!isDirectory) {                                 // file instead of folder at local repository location
            if (!alreadyWarned) {
                [LLSystemUtil runAlertPanelWithMessageText:@"No local GitHub repository" informativeText:
                 [NSString stringWithFormat:@"\"%@\" is not a folder", folderPath]];
                alreadyWarned = YES;
            }
            return NO;
        }
        output = [self doGitCommand:[NSString stringWithFormat:@"git rev-parse --resolve-git-dir %@/.git", folderPath]
                            logResponse:NO];
        if ([output containsString:@"fatal: not a gitdir"]) {             // folder, but it's not a repository
            if (!alreadyWarned) {
                [LLSystemUtil runAlertPanelWithMessageText:@"No local GitHub repository" informativeText:
                 [NSString stringWithFormat:@"\"%@\" is not a git repository. If you move it, a respository will be \
created the next time Knot is launched.", folderPath]];
                alreadyWarned = YES;
            }
            return NO;
        }
        return YES;                                         // local repository exists
    }
    // Nothing at the local repository site.  Clone the repository from GitHub
    [self doGitCommand:[NSString stringWithFormat:
            @"cd /Users/Shared/Data; git clone https://github.com/MaunsellLab/%@.git", task.name] logResponse:NO];
    return YES;
}

- (NSString *)status:(NSString *)taskName;
{
    return [self doGitCommand:[NSString stringWithFormat:@"%@ status", self.commandPreamble]];
}

// Pull any new files in the repository, then push any new files to the repository

- (void)updateRepository:(LLTaskPlugIn *)task;
{
    NSString *status, *URLString;
    NSString *workTree = [NSString stringWithFormat:@"/Users/Shared/Data/%@", task.name];
    
    // Check that the plugin uses git, that gitHub is accessible, and that the plugin repository exists.
    if (!task.usesGit) {
        return;
    }
    URLString = [NSString stringWithContentsOfURL:[NSURL URLWithString:@"https://github.com/MaunsellLab"]
                                         encoding:NSUTF8StringEncoding error:NULL];
    if (URLString == nil) {
        return;
    }
    if (![self repositoryExists:task]) {
        return;
    }
    self.commandPreamble = [NSString stringWithFormat:@"git -C \"%@\"", workTree];
    [self doGitCommand:[NSString stringWithFormat:@"%@ fetch", self.commandPreamble]];
    status = [self status:task.name];
    if ([status containsString:@"use \"git pull\" to merge the remote branch"]) {  // changes to pull
        NSLog(@"LLGitController: doing pull for %@", task.name);
        if (![self pull]) {
            return;
        }
        status = [self status:task.name];
    }
    if ([status containsString:@"Untracked files:"] || [status containsString:@"Changes not staged for commit:"]) {
        NSLog(@"LLGitController: adding, committing, pulling and pushing %@", task.name);
        [self addAllFiles];
        [self commit];
        [self pull];
        [self push];
        [self status:task.name];
    }
    else if (![status containsString:@"Your branch is up-to-date with 'origin/master'."]) {
        if (![self pull]) {
            return;
        }
        [self status:task.name];
    }
    else {
        NSLog(@"LLGitController: %@ is clean and up to date", task.name);
    }
}

@end
