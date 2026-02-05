//
//  LLSettingsLegacy.h
//  Lablib
//
//  Created by John Maunsell on Sun Jun 06 2021.
//  Copyright 2021-2022. All rights reserved.
//

@import AppKit;

@interface LLSettingsLegacy : NSWindowController {

    BOOL                    allowNextSelectionChange;
}

@property (readonly, copy) NSString *settingsFileName;
@property (retain) NSMutableArray   *settingsFileNames;

- (instancetype)initForPlugin:(NSBundle *)thePlugin prefix:(NSString *)prefix;
- (void)loadSettingsFileNames;
- (NSString *)pathToDomain:(NSString *)name;
- (NSString *)pathToFile:(NSString *)name;
- (NSDictionary *)selectSettings;

- (IBAction)deleteSettings:(id)sender;
- (IBAction)ok:(id)sender;

@end
