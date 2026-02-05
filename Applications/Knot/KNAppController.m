//
// KNAppController.m
// Knot
//
// This controller is set to be a delegate for the application.
//
// Copyright 2003-2026. All rights reserved.

#import "KNAppController.h"
#import "KNSummaryController.h"
#import <Lablib/LLPhotodiodeTest.h>
#import <Lablib/LLMatlabController.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLTaskStatusTransformer.h>
#import <Lablib/LLTaskStatusImageTransformer.h>
#import <Lablib/LLTaskStatusTitleTransformer.h>
#import <Lablib/LLInchToCMTransformer.h>
#import <Lablib/LLDataToColorTransformer.h>

#include <dlfcn.h>

char *idString = "Knot Version 4.4";

#define kActiveTaskName         @"KNActiveTaskName"
#define kAOChannels             2
#define kAO0Calibration         @"KNAO0Calibration"
#define kAO1Calibration         @"KNAO1Calibration"
#define kDoDataDirectory        @"KNDoDataDirectory"
#define kLogLimit               9
#define kMenuInsertIndex        1
#define kPreviousTaskName       @"KNPreviousTaskName"
#define kSettingsMenuTitle      @"Settings"
#define kStimControllerFactor   5
#define kUseEyeLinkKey          @"KNUseEyeLink"
#define kUseMatlabKey           @"KNUseMatlab"
#define kUseNE500PumpKey        @"KNUseNE500Pump"
#define kWritingDataFile        @"KNWritingDataFile"


@interface KNAppController()

@property (retain, readonly) LLPhotodiodeTest *diodeTest;
@property (retain) LLDataDevice *nidaq;
@property long numSettingsMenuItems;
@property BOOL purgeMode;
@property (assign, nonatomic) BOOL queryActive;

@property (strong) LLNE500Pump *rewardPump;
@property (strong) LLSettingsController *settingsController;

@end

@implementation KNAppController

- (void)activateCurrentTask;
{
    if (self.currentTask != nil) {
        NSLog(@"Activating task %@", self.currentTask.name);
        [taskMenu itemWithTitle:self.currentTask.name].state = NSControlStateValueOn;
        self.currentDataKey = [NSString stringWithFormat:@"KNDataFolder%@", self.currentTask.name];
        if ([[NSUserDefaults standardUserDefaults] objectForKey:self.currentDataKey] == nil) {
            [self doPluginDefaultData:self];
        }
        [pluginDefaultDataText bind:@"value" toObject:[NSUserDefaultsController sharedUserDefaultsController]
            withKeyPath:[NSString stringWithFormat:@"values.%@", self.currentDataKey]
            options:[NSDictionary dictionaryWithObject:[NSNumber numberWithBool:YES]
            forKey:@"NSContinuouslyUpdatesValue"]];
        [stimController setDisplayMode:self.currentTask.requestedDisplayMode];
        stimController.view.clearColor = MTLClearColorMake(0.5, 0.5, 0.5, 1.0);
        [self.gitController updateRepository:self.currentTask];
        [self.currentTask.settingsController setMatlabLaunching:self.matlabLaunching];
        self.settingsController.currentTaskPrefix = self.currentTask.prefix;
        [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self
                forKeyPath:[NSString stringWithFormat:@"values.%@",
                [LLTextUtil capitalize:@"subjectNumber" prefix:self.currentTask.prefix]]
                options:NSKeyValueObservingOptionNew context:nil];

        [self.currentTask activate];
        
        if (self.currentTask.actionsMenu != nil) {
            [NSApp.mainMenu insertItem:self.currentTask.actionsMenu
                               atIndex:([NSApp.mainMenu indexOfItemWithTitle:kSettingsMenuTitle] + 1)];
        }
        // Insert the LLTaskPlugin's setting menu entries into Knot's setting menu. We aren't allow to have an
        // NSMenuItem in two menus at once, so we have to remove the items from the task's menu before putting them
        // in Knot's (and reverse the process when we deactivate. We keep Knot's Behavior Settings entry at
        // the top of the menu, with the plugin entries immediately following.
        if (self.currentTask.settingsMenu != nil) {
            NSMenuItem *settingsMenu = [NSApp.mainMenu itemWithTitle:kSettingsMenuTitle];
            while (self.currentTask.settingsMenu.submenu.itemArray.count > 0) {
                long count = self.currentTask.settingsMenu.submenu.itemArray.count;
                NSMenuItem *theItem = self.currentTask.settingsMenu.submenu.itemArray[count - 1];
                [self.currentTask.settingsMenu.submenu removeItem:theItem];
                [settingsMenu.submenu insertItem:theItem atIndex:kMenuInsertIndex];
            }
        }
        [self postDataParamEvents];
        [dataDeviceController enableDevicesAndChannels];
        [[NSUserDefaults standardUserDefaults] setObject:self.currentTask.name forKey:kActiveTaskName];
    }
}

// The data are handled within a Cocoa NSDocument, which is created here. After it is created, we can load plugins

- (void)applicationWillFinishLaunching:(NSNotification *)notification;
{
    dataDoc = [[LLDataDoc alloc] init];
    self.settingsController = [[LLSettingsController alloc] init];
    summaryController = [[KNSummaryController alloc] initWithSettingsController:self.settingsController];
    [dataDoc addObserver:summaryController];
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kUseMatlabKey]) {
        [[NSNotificationCenter defaultCenter] addObserver:self
                        selector:NSSelectorFromString(@"matlabLaunchFinished") name:kLLMatlabDidLaunchKey object:nil];
        matlabEngine = [[LLMatlabEngine alloc] init];               // allocate before configurePlugins
        self.matlabLaunching = matlabEngine != nil;
        [matlabEngine addMatlabPathForApp];
    }
    [pluginController loadPlugins];
    [self configurePlugins];
    [self activateCurrentTask];
}

- (NSApplicationTerminateReply)applicationShouldTerminate:(NSApplication *)sender;
{
    long choice;
    BOOL writingDataFile = [[NSUserDefaults standardUserDefaults] boolForKey:kWritingDataFile];
    NSAlert *theAlert;
    NSString *message;
        
    // Nothing to worry about before quitting
    if (((self.currentTask.mode == kTaskIdle) && !writingDataFile) || self.currentTask.fatalError) {
        [self.currentTask deactivate:self];
        return NSTerminateNow;
    }

    // Task running and/or data file open.  Ask for permission to terminate
    if (self.queryActive) {
        return NSTerminateCancel;
    }
    self.queryActive = YES;
    if (!(self.currentTask.mode == kTaskIdle) && writingDataFile) {
        message = @"Task is running and data file is open.  Stop, close and quit?";
    }
    else if (writingDataFile) {
        message = @"Data file is open.  Close and quit?";
    }
    else {
        message = @"Task is running.  Stop and quit?";
    }
    theAlert = [[NSAlert alloc] init];
    [theAlert setMessageText:NSLocalizedString(@"Knot", @"Knot")];
    [theAlert addButtonWithTitle:NSLocalizedString(@"OK", @"OK")];
    [theAlert addButtonWithTitle:NSLocalizedString(@"Cancel", @"Cancel")];
    [theAlert setInformativeText:NSLocalizedString(message, nil)];
    choice = [theAlert runModal];
    self.queryActive = NO;
    if (choice == NSAlertFirstButtonReturn) {
        self.currentTask.mode = kTaskEnding;
        return NSTerminateNow;
    }
    else {
        return NSTerminateCancel;
    }
}

// The following are to stop the Apple Window Restoration system
- (BOOL)applicationShouldRestoreApplicationState:(NSApplication *)app {
    return NO;
}

- (BOOL)applicationShouldSaveApplicationState:(NSApplication *)app {
    return NO;
}

// Required since OS 14.2
- (BOOL)applicationSupportsSecureRestorableState:(NSApplication *)app;
{
    return YES;
}

// This is the place to put the clean up code for the application. As a delegate for the NSApplication, we are
// automatically registered for this notification.

- (void)applicationWillTerminate:(NSNotification *)aNotification;
{
    [LLSystemUtil allowIdleSleep];                              // let the computer sleep
    if (self.currentTask.mode != kTaskIdle) {                   // plugins can't always clean up, but wait a bit
        [NSThread sleepForTimeInterval:1.0];
    }
    [dataDeviceController disableDevices];

// We've already check it was ok to close open file in -applicationShouldTerminate

    if ([[NSUserDefaults standardUserDefaults] boolForKey:kWritingDataFile]) {
        [dataDoc closeDataFile];
        [[NSUserDefaults standardUserDefaults] setBool:NO forKey:kWritingDataFile];
    }
    [dataDoc removeObserver:summaryController];

    // I had been getting an intermittent crash when the following call was [summaryController close];
//    [summaryController.window performClose:self];

    [self.rewardPump close];
    [matlabEngine close];
    // Release the plugins before releasing the objects they might use as they clean up
    [dataDeviceController terminate];
}

// The main nib has been loaded now, so we can initialize with impunity
- (void)awakeFromNib;
{
    if (initialized) {
        return;
    }
    initialized = YES;
    
    NSMenuItem *settingsMenu = [NSApp.mainMenu itemWithTitle:kSettingsMenuTitle];
    self.numSettingsMenuItems = settingsMenu.submenu.itemArray.count;

    // Creating the settings controller was causing a crash when it was in the -init. JHRM 110623
    pluginController = [[LLPluginController alloc] init];

    // Set up a report controller.  This must be done before things that attach reportables (e.g., stimulus Window)
    monitorController = [[LLMonitorController alloc] init];
    
    // We used to load data plugins after the stim window and eye calibrator, but the Eyelink API throws up a modal
    // alert behind the stimulus window if it cannot find the EyeLink.
    NSArray *dataPlugins = [self loadDataDevicePlugins];
   
    // Set up the stimulus window.  This needs to be done before setting up the mouseData (below).
    stimController = [[LLVisualStimController alloc] init];
    
    // Set up the eye calibration system and a fixation window
    eyeCalibration = [[LLBinocCalibrator alloc] init]; 
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kUseNE500PumpKey]) {
        self.rewardPump = [[LLNE500Pump alloc] init];
    }

    // Set up the LLDataDevice controller that will handle getting data from input devices, files, etc.
    dataDeviceController = [[LLDataDeviceController alloc] initWithDataPlugins:dataPlugins rewardPump:self.rewardPump];
    _diodeTest = [[LLPhotodiodeTest alloc] initWithSocket:self.nidaq.socket  dataController:dataDeviceController visualStimController:stimController];

    // Set up to test the photodiode. We need to get a notification from the stimController to tell us when
    // the stimulus window becomes visible.  This is not simple.  Its visible variable is not reliable.  The only
    // robust way I found was to use the windowDidChangeOcclusionState notification from the window. Unfortunately
    // this notification gets absorbed by the stimController, which is the window delegate, so we have stimController
    // relay a new notification to us.  We only need to do this once at launch time. We also test the photodiode if the
    // user enables it in Knot preferences, but that is done immediately (long after the stimulus window is up).
    // Occlusion works only for onscreen windows.
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(windowDidChangeOcclusionState:)
                                                 name:@"windowDidChangeOcclusionState" object:stimController];
}

- (IBAction)changeDataSource:(id)sender;
{    
    [dataDeviceController assignmentDialog];
    [self postDataParamEvents];
}

// Clear out old, deprecated files that might be lingering on the machine
- (void)cleanup;
{
    NSError *error;
    
    NSString *logPath = @"~/Documents/KnotLog.txt";
    logPath = logPath.stringByExpandingTildeInPath;
    NSFileManager *fM = [NSFileManager defaultManager];
    if ([fM fileExistsAtPath:logPath]) {
        [fM removeItemAtPath:logPath error:&error];
    }
}

- (IBAction)clearMatlabData:(NSWindow *)theWindow;
{
    [self.currentTask.matlabController clearMatlabData:theWindow];
}

// Initialize any plugins that have not been initialized and update the task menu

- (void)configurePlugins;
{
    long index;
    NSString *activeTaskName;
    NSArray *taskPlugIns;
    LLTaskPlugIn *task;
    
    // Empty the task menu
    for (index = taskMenu.numberOfItems - 1; index >= 0; index--) {
        [taskMenu removeItemAtIndex:index];
    }

    // Get the list of loaded plugins and initialize any that appear for the first time
    taskPlugIns = pluginController.loadedPlugins;                // Get the list of all loaded plugins
    self.currentTask = nil;
    if (taskPlugIns.count == 0) {
        if (pluginController.numberOfValidPlugins == 0) {
            [LLSystemUtil runAlertPanelWithMessageText:@"Knot: No suitable plugins found." informativeText:
             @"Knot has no embedded task plugins. At least on is required."];
        }
        else {
            [LLSystemUtil runAlertPanelWithMessageText:@"Knot: No enabled plugins" informativeText:
                        @"You can enable plugins using the Plugin Manager in the File menu."];
        }
    }
    else {
        NSSortDescriptor *sortDescriptor = [[NSSortDescriptor alloc] initWithKey:@"name" ascending:YES];
        taskPlugIns = [taskPlugIns sortedArrayUsingDescriptors:@[sortDescriptor]];
        pluginController.loadedPlugins = [[NSMutableArray alloc] initWithArray:taskPlugIns];
        activeTaskName = [[NSUserDefaults standardUserDefaults] stringForKey:kActiveTaskName];
        for (task in taskPlugIns) {
            if (!task.initialized) {
                task.host = self;
                task.defaults = [NSUserDefaults standardUserDefaults];
                task.dataController = dataDeviceController;
                task.dataDoc = dataDoc;
                task.eyeCalibrator = eyeCalibration;
                task.matlabEngine = matlabEngine;
                task.monitorController = monitorController;
                task.rewardPump = self.rewardPump;
                task.settingsController = self.settingsController;
                task.stimController = stimController;
                task.synthDataDevice = synthDataDevice;
                [task registerDefaults];
                [task initializationDidFinish];                 // allow plugin to set its variables
                task.initialized = YES;
            }
            [taskMenu addItemWithTitle:task.name action:@selector(doTaskMenu:) keyEquivalent:@""];
            if ([task.name isEqualToString:activeTaskName]) {
                self.currentTask = task;
            }
        }
    }

// If we didn't find the desired plugin, revert to the first

    if (self.currentTask == nil && taskPlugIns.count > 0) {
        self.currentTask = taskPlugIns[0];
    }
    [taskMenu addItem:[NSMenuItem separatorItem]];
    [taskMenu addItemWithTitle:NSLocalizedString(@"Previous Task", nil)
                                                    action:@selector(doPreviousTask:) keyEquivalent:@"/"];
}

// Deactivate the current LLTaskPlugin, closing any windows that it left open

- (void)deactivateCurrentTask;
{
    long index, numWindows;
    NSWindow *window;
    NSArray *windows;
    NSString *className;

    if (self.currentTask == nil) {
        return;
    }
    
    NSLog(@"Deactivating task %@", self.currentTask.name);
    [self.currentTask deactivate:self];
    
    [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:
        [NSString stringWithFormat:@"values.%@",
        [LLTextUtil capitalize:@"subjectNumber" prefix:self.currentTask.prefix]]  ];
    // Remove or reassign menu entries
    [taskMenu itemWithTitle:self.currentTask.name].state = NSControlStateValueOff;
    NSMenuItem *settingsMenu = [NSApp.mainMenu itemWithTitle:kSettingsMenuTitle];
    while (settingsMenu.submenu.itemArray.count > self.numSettingsMenuItems) {
        NSMenuItem *theItem = [settingsMenu.submenu
                               itemAtIndex:settingsMenu.submenu.itemArray.count - self.numSettingsMenuItems];
        [settingsMenu.submenu removeItem:theItem];
        [self.currentTask.settingsMenu.submenu insertItem:theItem atIndex:0];
    }
    if (self.currentTask.actionsMenu != nil) {
        [NSApp.mainMenu removeItem:self.currentTask.actionsMenu];
    }
    [[NSUserDefaults standardUserDefaults] setObject:self.currentTask.name forKey:kPreviousTaskName];
    [dataDeviceController removeTaskAssignments];
    [dataDoc clearEventDefinitions];                    // clear out any lingering LLDataEvents
    [stimController deleteTaskStimuli];                 // clear out any lingering LLVisualStimuli

    // close any left over windows
    windows = NSApp.windows;
    numWindows = windows.count;
    for (index = 0; index < numWindows; index++) {
        window = windows[index];
        if (window.visible) {
            if ((window != stimController.window) && (window != summaryController.window) &&
                            (window != monitorController.window) && (window != eyeCalibration.window)) {
                
                // Seems the system sometimes throws up an _NSOrderOutAnimationProxyWindow during transitions,
                // and these don't like being told to close
                className = NSStringFromClass([window class]);
                if (![className isEqualToString:@"_NSOrderOutAnimationProxyWindow"]) {
                    [window performClose:self];
                }
            }
        }
    }
    [self.gitController updateRepository:self.currentTask];
    self.currentTask = nil;
}

- (IBAction)doBehaviorMonitorController:(id)sender;
{
    [self.currentTask.behaveMonitor doSettingsDialog:sender];
}

// Called when stimulus window first displays (via windowDidChangeOcclusionState) and whenever the
// preference photodiode checkbox is changed

- (IBAction)doPhotodiode:(id)sender;
{
    BOOL photodiodeActive = [[NSUserDefaults standardUserDefaults] boolForKey:@"LLUsePhotodiode"];

    [stimController setPhotodiodeState:photodiodeActive];
    if (photodiodeActive) {
        self.currentTask.behaveMonitor.disable = YES;
        if (![self.diodeTest oneShotTest]) {
                [LLSystemUtil runAlertPanelWithMessageText:@"Knot"
                    informativeText:@"Photodiode triggering is selected in Preferences, \
but the photodiode did not detect the visual stimulus. \
Check the fiber output, photodiode, visual stimulus window and lab I/O hardware."];
        }
        self.currentTask.behaveMonitor.disable = NO;
    }
}

// Called when the user chanbges the location of the photodiode on the display screen

- (IBAction)doPhotodiodePosition:(id)sender;
{
    [[NSUserDefaults standardUserDefaults] setBool:(sender == leftRadioButton) forKey:@"LLPhotodiodeOnLeft"];
    [stimController setPhotodiodeScreenPosition];
}

- (IBAction)doPhotodiodeTest:(id)sender;
{
    self.currentTask.behaveMonitor.disable = YES;
    [self.diodeTest doTests];
    self.currentTask.behaveMonitor.disable = NO;
}

- (IBAction)doPluginController:(id)sender;
{
    [self deactivateCurrentTask];                            // no tasks active
    [pluginController runDialog];                            // modify active tasks
    [self configurePlugins];
    [self activateCurrentTask];
}

// Respond to the button for setting the default plugin data file

- (IBAction)doPluginDefaultData:(id)sender;
{
    [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"/Users/Shared/Data/%@/",
                                                      self.currentTask.name] forKey:self.currentDataKey];
}

- (IBAction)doPreviousTask:(id)sender;
{
    NSString *taskName = [[NSUserDefaults standardUserDefaults] objectForKey:kPreviousTaskName];
    if (taskName == nil || [self.currentTask.name isEqualToString:taskName]) {
        return;
    }
    [self switchToTaskWithName:taskName];
}

- (void)doRFMap;
{
    [self switchToTaskWithName:@"RFMap"];
}

- (IBAction)doTaskMenu:(id)sender;
{
    long taskIndex = [taskMenu indexOfItem:sender];
    NSArray *taskPlugIns = pluginController.loadedPlugins;

    if (self.currentTask != taskPlugIns[taskIndex]) {
        [self deactivateCurrentTask];
        self.currentTask = taskPlugIns[taskIndex];
        [self activateCurrentTask];
    }
}

- (instancetype)init;
{
    NSString *userDefaultsValuesPath;
    NSDictionary *userDefaultsValuesDict;
    LLTaskStatusTransformer *transformer;

    if ((self = [super init]) == nil) {
        return nil;
    }
    _queryActive = NO;
    [self cleanup];
    
    // In normal runs, we want to redirect NSLog statements to a file.  But not when debugging with Xcode.
    // In Xcode we set an argument in the scheme to signal that we should not redirect log statements.
    NSDictionary<NSString *, NSString *> *env = [NSProcessInfo processInfo].environment;
    if ([env objectForKey:@"RUN_FROM_XCODE"] == nil) {
        NSLog(@"Redirecting NSLog output to file");
        [self redirectLogToDocuments];                  // send NSLog output to log file
    }
    self.delegate = self;
    [LLSystemUtil preventIdleSleep];                // don't let the computer sleep

    // Load the defaults for the user defaults.  These are the values that are used the first time
    // the program is run.  Subsequent changes to values are preserved and used.  The default values are
    // kept in UserDefaults.plist, which is in the application folder.  It is easier to edit this file with the
    // XML Editor rather than the XCode editor (although that is possible for quick changes).

    userDefaultsValuesPath = [[NSBundle mainBundle] pathForResource:@"UserDefaults" ofType:@"plist"];
    userDefaultsValuesDict = [NSDictionary dictionaryWithContentsOfFile:userDefaultsValuesPath];
    [[NSUserDefaults standardUserDefaults] registerDefaults:userDefaultsValuesDict];
    
// Set up the value transformers that are needed for some of the key bindings used by tasks

    [NSValueTransformer setValueTransformer:[[LLTaskStatusImageTransformer alloc] init]
                                    forName:@"TaskStatusImageTransformer"];
    [NSValueTransformer setValueTransformer:[[LLTaskStatusTitleTransformer alloc] init]
                                    forName:@"TaskStatusTitleTransformer"];
    [NSValueTransformer setValueTransformer:[[LLDataToColorTransformer alloc] init]
                                    forName:@"DataToColorTransformer"];
    transformer = [[LLTaskStatusTransformer alloc] init];
    [transformer setTransformerType:kLLTaskStatusIdleAndNoFile];
    transformer = [[LLTaskStatusTransformer alloc] init];
    [transformer setTransformerType:kLLTaskStatusNoFile];
    _gitController = [[LLGitController alloc] init];
    return self;
}

- (NSArray *)loadDataDevicePlugins;
{
    NSMutableArray *pluginPaths = [[NSMutableArray alloc] init];
    NSMutableArray *dataPlugins = [[NSMutableArray alloc] init];
    NSString *pluginsDirectoryPath = [[NSBundle mainBundle] builtInPlugInsPath];
    NSArray<NSString *> *contentsOfPluginsDirectory =
                    [[NSFileManager defaultManager] contentsOfDirectoryAtPath:pluginsDirectoryPath  error:nil];
    for (NSString *pluginPath in contentsOfPluginsDirectory) {
        if ([pluginPath.pathExtension isEqualToString:@"plugin"]) {
            [pluginPaths addObject:[pluginsDirectoryPath stringByAppendingPathComponent:pluginPath]];
        }
    }
    for (NSString *currPath in pluginPaths) {
        NSBundle *currBundle;
        if ((currBundle = [NSBundle bundleWithPath:currPath]) != nil) {
            NSError *error;
            if (![currBundle preflightAndReturnError:&error]) {
                continue;
            }
            Class theClass = currBundle.principalClass;
            if ([theClass isSubclassOfClass:[LLDataDevice class]]) {
                LLDataDevice *theDevice;
                do {
                    if ((theDevice = [[theClass alloc] init]) == nil) {    // we get a nil return if device can't load
                        continue;
                    }
                    [dataPlugins addObject:theDevice];
                    if ([theDevice respondsToSelector:@selector(monitor)]) {
                        [monitorController addMonitor:[theDevice performSelector:@selector(monitor)]];
                    }
                } while (theDevice.shouldCreateAnotherDevice);      // Some plugins makes multiple instances

                // We need some special handing of some data devices when they are present.
                if ([theClass isSubclassOfClass:[LLSynthDataDevice class]]) {
                    synthDataDevice = (LLSynthDataDevice *)theDevice;
                }
                else {
                    NSString *stringFromClass = NSStringFromClass(theClass); // NSString to avoid need for header
                    if ([stringFromClass isEqualToString:@"LLMouseDataDevice"]) {
                        mouseDataDevice = theDevice;
                        SEL selector = NSSelectorFromString(@"setOrigin:");
                        IMP imp = [mouseDataDevice methodForSelector:selector];
                        void (*func)(id, SEL, NSPoint) = (void *)imp;
                        func(mouseDataDevice, selector, stimController.centerPointPixLLOrigin);
                    }
                    else if ([stringFromClass isEqualToString:@"LLNIDAQDataDevice"]) {
                        self.nidaq = (LLDataDevice *)theDevice;
                        self.nidaq.visualStimController = stimController;
                    }
                }
            }
        }
    }
    return dataPlugins;
}

- (void)matlabLaunchFinished;
{
    NSLog(@"KNAppController: -matlabLaunchFinished");
    self.matlabLaunching = NO;
    [self.currentTask.settingsController setMatlabLaunching:self.matlabLaunching];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:kLLMatlabDidLaunchKey object:nil];
}

// OSX does not document how its NSWindow frame autosavig handles which screen a window will appear on.  I worked
// hard on this, but it was too difficult to sort out when the frames get updated based on the saved frame in
// NSUserDefaults. It is apparently long after the call to windowDidLoad. In the end I gave up and put a button
// in Knot's preferences to save users when windows get positioned unders the stimulus window on a second screen.
- (IBAction)moveWindowsToMenuScreen:(id)sender;
{
    NSArray *windowMenuArray = [NSApp.windowsMenu itemArray];
    NSMutableArray *windowArray = [NSMutableArray arrayWithObject:self.currentTask.controlPanel.window];
    // load an array with all the window
    for (NSMenuItem *item in windowMenuArray) {
        if ([item.target isKindOfClass:[NSWindow class]]) {
            if ([(((NSWindow *)item.target)).title isEqualTo:@"Stimulus"]) {
                continue;
            }
            [windowArray addObject:item.target];
        }
    }
    // check that each window is on the menu screen
    NSScreen *menuScreen = [[NSScreen screens] firstObject];
    for (NSWindow *theWindow in windowArray) {
        if (theWindow.screen != menuScreen) {
            [theWindow setFrame:NSMakeRect(NSMidX(menuScreen.visibleFrame), NSMidY(menuScreen.visibleFrame), 200, 200)
                        display:YES animate:YES];
            [theWindow center];
            [theWindow orderFront:self];
            [theWindow orderFrontRegardless];
        }
    }
}

- (void)postDataParamEvents;
{
    DataParam dataParam;
    NSArray *assignmentArray;
    NSValue *paramValue;
    NSEnumerator *enumerator;

    if ([dataDoc eventNamed:@"dataParam"]) {
        assignmentArray = [dataDeviceController allDataParam];
        enumerator = [assignmentArray objectEnumerator];
        while ((paramValue = [enumerator nextObject])) {
            [paramValue getValue:&dataParam];
            [dataDoc putEvent:@"dataParam" withData:(Ptr)&dataParam];
        }
    }
}

- (IBAction)recordDontRecord:(id)sender;
{
    const char *pluginName;

    // Start recording
    if (![[NSUserDefaults standardUserDefaults] boolForKey:kWritingDataFile]) {
        [dataDoc setUseDefaultDataDirectory:[[NSUserDefaults standardUserDefaults] boolForKey:kDoDataDirectory]];
        [dataDeviceController disableDevices];
        if (dataDoc.createDataFile) {
            [[NSUserDefaults standardUserDefaults] setBool:YES forKey:kWritingDataFile];
            if ([dataDoc eventNamed:@"text"]) {
                [dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
                pluginName = self.currentTask.name.UTF8String;
                [dataDoc putEvent:@"text" withData:(Ptr)pluginName lengthBytes:strlen(pluginName)];
            }
            if ([dataDoc eventNamed:@"displayCalibration"]) {
                [dataDoc putEvent:@"displayCalibration" withData:stimController.displayParameters];
            }
            [self postDataParamEvents];
            [self.currentTask setWritingDataFile:YES];
            [recordDontRecordMenuItem setTitle:NSLocalizedString(@"Stop Recording Data", nil)];
            recordDontRecordMenuItem.keyEquivalent = @"W";   // NB: Implies command-shift-w
        }
    }
    else {                                                        // stop recording
        [[NSUserDefaults standardUserDefaults] setBool:NO forKey:kWritingDataFile];
        [self.currentTask setWritingDataFile:NO];
        [dataDoc closeDataFile];
        [recordDontRecordMenuItem setTitle:NSLocalizedString(@"Record Data To File", nil)];
        recordDontRecordMenuItem.keyEquivalent = @"s";        // NB: Implies command-s (no shift)
    }
}

- (void)redirectLogToDocuments;
{
    NSString *targetName, *targetPath;
    NSError *error;
    
    NSString *dirPath = @"/Library/Application Support/Knot/Logs";
    NSFileManager *fM = [NSFileManager defaultManager];
    [fM createDirectoryAtPath:dirPath withIntermediateDirectories:YES attributes:nil error:&error];
    NSArray *logDirContents = [fM contentsOfDirectoryAtPath:dirPath error:&error];
    for (long index = kLogLimit; index >= 0; index--) {
        targetName = [NSString stringWithFormat:@"Knot Log %ld", index];
        targetPath = [NSString stringWithFormat:@"%@/%@", dirPath, targetName];
        for (NSString *fileName in logDirContents) {
            if ([fileName isEqualToString:targetName]) {
                if (index == kLogLimit) {
                    [fM removeItemAtPath:targetPath error:&error];
                }
                else {
                    NSString *destPath = [NSString stringWithFormat:@"%@/Knot Log %ld", dirPath, index + 1];
                    [fM moveItemAtPath:targetPath toPath:destPath error:&error];
                }
            }
        }
    }
    freopen([targetPath cStringUsingEncoding:NSASCIIStringEncoding], "a+", stderr);
}

// Reset all entries for the current task in standardUserDefaults to the values specified by the task's
// default registration values
- (IBAction)resetTaskDefaults:(id)sender;
{
    NSModalResponse theResponse = [LLSystemUtil
                            runAlertPanelWithMessageText:@"Reset all settings for current task to default values?"
                            informativeText:@"This reset cannot be undone." allowCancel:YES];
    if (theResponse == NSAlertFirstButtonReturn) {
        [self.currentTask resetDefaults];
    }
}

// As the NSApp, we get all OS events via sendEvent.  We pass these along to LLTaskPlugins that want
// them.  We also track the state of the mouse, for those objects that need to know that (e.g., LLMouseDataDevice).
- (void)sendEvent:(NSEvent *)theEvent;
{
    // Monitor the state of the mouse button. We do this with selectors so we know need the header file
    if (theEvent.type == NSEventTypeLeftMouseDown && mouseDataDevice != nil) {
        SEL selector = NSSelectorFromString(@"setMouseState:");
        IMP imp = [mouseDataDevice methodForSelector:selector];
        void (*func)(id, SEL, long) = (void *)imp;
        func(mouseDataDevice, selector, kLLLeftMouseDown);
    }
    else if (theEvent.type == NSEventTypeLeftMouseUp && mouseDataDevice != nil) { // NB: Clicks absorb mouseUp events
        SEL selector = NSSelectorFromString(@"setMouseState:");
        IMP imp = [mouseDataDevice methodForSelector:selector];
        void (*func)(id, SEL, long) = (void *)imp;
        func(mouseDataDevice, selector, NO);
    }
    if (theEvent.type == NSEventTypeFlagsChanged) {
        BOOL newPurgeMode = theEvent.modifierFlags & NSEventModifierFlagCommand &&
                                                            theEvent.modifierFlags & NSEventModifierFlagOption;
        if (self.purgeMode != newPurgeMode) {
            if (!newPurgeMode || self.currentTask.taskStatus.mode == kTaskIdle) {
                self.purgeMode = newPurgeMode;
                self.currentTask.controlPanel.purgeMode = self.purgeMode;
                self.rewardPump.purgeMode = self.purgeMode;
            }
        }
    }
    // Pass the event to the current task, if it handles such events, otherwise hand it up the chain
    if (!self.currentTask.handlesEvents || ![self.currentTask handleEvent:theEvent]) {
        [super sendEvent:theEvent];
    }
}

- (IBAction)showDisplayCalibratorPanel:(id)sender { 

    [stimController showDisplayParametersPanel];
}

- (IBAction)showEyeCalibratorPanel:(id)sender;
{
    [eyeCalibration showWindow:self];
    [eyeCalibration.window makeKeyAndOrderFront:self];
}

- (IBAction)showMatlabWindow:(id)sender;
{
    [matlabEngine showWindow:self];
}

- (IBAction)showReportPanel:(id)sender;
{
    [monitorController showWindow:self];
}

- (IBAction)showSocketsWindow:(id)sender;
{
    [self.nidaq.socket showWindow:self];
}

- (IBAction)showRewardPumpWindow:(id)sender;
{
    [self.rewardPump showWindow:self];
}

- (void)switchToTaskWithName:(NSString *)newTaskName;
{
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kWritingDataFile] || (self.currentTask.mode != kTaskIdle)) {
        return;
    }
    if (newTaskName == nil || [self.currentTask.name isEqualToString:newTaskName]) {
        return;
    }
    NSArray *taskPlugins = pluginController.loadedPlugins;
    for (LLTaskPlugIn *thePlugin in taskPlugins) {
        if ([thePlugin.name isEqualToString:newTaskName]) {
            [self deactivateCurrentTask];
            self.currentTask = thePlugin;
            [self activateCurrentTask];
            break;
        }
    }
}

// Disable certain menu items according to task state
- (BOOL)validateMenuItem:(NSMenuItem *)menuItem;
{
    SEL action = menuItem.action;
    BOOL writingDataFile = [[NSUserDefaults standardUserDefaults] boolForKey:kWritingDataFile];
    
    if (action == @selector(changeDataSource:)) {                   // data source
        return (!writingDataFile && (self.currentTask.mode == kTaskIdle));
    }
    else if (action == @selector(recordDontRecord:)) {              // create or close data file
        return (self.currentTask.mode == kTaskIdle);
    }
    else if (action == @selector(doPreviousTask:)) {                // return to previous
        return (!self.matlabLaunching && !writingDataFile && self.currentTask != nil &&
                                (self.currentTask.mode == kTaskIdle));
    }
    else if (action == @selector(doTaskMenu:)) {                    // change to a different task
        return (!self.matlabLaunching && !writingDataFile && (self.currentTask.mode == kTaskIdle));
    }
    else if (action == @selector(doPluginController:)) {            // enable/disable plugins
        return (!writingDataFile && (self.currentTask.mode == kTaskIdle));
    }
    else if (action == @selector(showMatlabWindow:)) {              // show the Matlab window
        return (matlabEngine != nil);
    }
    return YES;
}

// The following method is called by the notification from LLVisualStimController when the stimulus window becomes
// visible. We need the window visible before we can test the photodiode.  We only do this once at application launch,
// so we remove the notification observing once we have finished.

- (void)windowDidChangeOcclusionState:(NSNotification *)notification
{
    [self doPhotodiode:self];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:@"windowDidChangeOcclusionState"
                                                  object:stimController];
}

@end
