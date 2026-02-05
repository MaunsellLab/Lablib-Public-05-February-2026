//
// LLSummaryController.m
// Lablib Framework
//
// Window with summary information trial events.
//
// Copyright 2021-2026. All rights reserved.

#define NoGlobals

#import <Lablib/LLSummaryController.h>
#import <Lablib/LLSettingsController.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLTextUtil.h>

#define kTrialTableRows         8

#define makeKey(string)             [LLTextUtil capitalize:string prefix:self.task.prefix]

#define kSummaryWindowAutosaveKey   makeKey(@"SummaryWindowFrame")
#define kSummaryWindowBrokeKey      makeKey(@"SummaryWindowBroke")
#define kSummaryWindowComputerKey   makeKey(@"SummaryWindowComputer")
#define kSummaryWindowCorrectKey    makeKey(@"SummaryWindowCorrect")
#define kSummaryWindowDateKey       makeKey(@"SummaryWindowDate")
#define kSummaryWindowEarlyKey      makeKey(@"SummaryWindowEarly")
#define kSummaryWindowFailedKey     makeKey(@"SummaryWindowFailed")
#define kSummaryWindowIgnoredKey    makeKey(@"SummaryWindowIgnored")
#define kSummaryWindowSavedDateKey  makeKey(@"SummaryWindowSavedDate")
#define kSummaryWindowTotalKey      makeKey(@"SummaryWindowTotal")
#define kSummaryWindowVisibleKey    makeKey(@"SummaryWindowVisible")
#define kSummaryWindowWrongKey      makeKey(@"SummaryWindowWrong")

#define kBlankRow0  self.numEOTDisplayed
#define kComputerRow  (kBlankRow0 + 1)
#define kBlankRow1  (kComputerRow + 1)
#define kRewardsRow  (kBlankRow1 + 1)
#define kTotalRow  (kRewardsRow + 1)
#define kTableRows  (int)(kTotalRow + 1)

enum {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};
NSString *initDisplayedEOTStrings[kMaxNumEOTDisplayed] =
                                        {@"Correct", @"Distract.", @"Failed", @"Broke", @"Ignored", @"Early"};
#define kEOTEarly   kEOTQuit

@interface LLSummaryController()
{
}

@property long lastEOTCode;
@property LLTaskPlugIn *task;

@end

@implementation LLSummaryController

// Close is called before the LLSummaryController is to be released.  Save all the values, and close the
// window so that it doesn't get closed and set to an invisible state when Knot cleans up
- (void)close;
{
    [[NSUserDefaults standardUserDefaults] removeObserver:self forKeyPath:kLLSubjectNumberKey];
    self.window.delegate = nil;                         // stop responding to window changes
    [self.window orderOut:self];                        // remove window from the display
}

// Subclasses for LLSummaryController are generally in LLTaskPlugin bundles, and they won't be able to find the
// nib files for LLSummaryController without a bit of help.  We pull the path for the Lablib framework to provide
// a route to the LLSumaryController nib.

- (instancetype)initWithTask:(LLTaskPlugIn *)theTask;
{
    NSString *nibPath;
    
    NSBundle *thisBundle = [NSBundle bundleForClass:[LLSummaryController class]];
    if (!(nibPath = [thisBundle pathForResource:@"LLSummaryController" ofType:@"nib"])) {
        return nil;
    }
    if ((self = [super initWithWindowNibPath:nibPath owner:self]) != nil) {
        _task = theTask;
        _displayedEOTNames = [[NSMutableArray alloc] init];
        for (long name = 0; name < kMaxNumEOTDisplayed; name++) {
            [_displayedEOTNames addObject:initDisplayedEOTStrings[name]];
        }
        [self window];                          // create the IBOutlets
        [self setShouldCascadeWindows:NO];
        [percentTable reloadData];
        fontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentRight tailIndex:-12];
        labelFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentRight tailIndex:0];
        leftFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentLeft tailIndex:0];
        dayPlot.eotData = dayEOTs;
        recentPlot.eotData = recentEOTs;
        dayPlot.eotTypes = recentPlot.eotTypes = _numEOTDisplayed = kMaxNumEOTDisplayed;
        _lastEOTCode = -1;
        
        _countsKeys = [NSArray arrayWithObjects:
                    kSummaryWindowBrokeKey, kSummaryWindowCorrectKey, kSummaryWindowFailedKey,
                    kSummaryWindowIgnoredKey, kSummaryWindowWrongKey, kSummaryWindowTotalKey,
                    kSummaryWindowComputerKey, nil];
        _countsValues = [NSArray arrayWithObjects:
                    [NSValue valueWithPointer:&dayEOTs[kEOTBroke]], [NSValue valueWithPointer:&dayEOTs[kEOTCorrect]],
                    [NSValue valueWithPointer:&dayEOTs[kEOTFailed]], [NSValue valueWithPointer:&dayEOTs[kEOTIgnored]],
                    [NSValue valueWithPointer:&dayEOTs[kEOTWrong]], [NSValue valueWithPointer:&dayEOTTotal],
                    [NSValue valueWithPointer:&dayComputer], nil];
        [self readDayCounts];
        [[NSUserDefaults standardUserDefaults] addObserver:self forKeyPath:kLLSubjectNumberKey
                                                   options:NSKeyValueObservingOptionNew context:NULL];
   }
    return self;
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent {

    NSMutableParagraphStyle *para; 
    NSMutableDictionary *attr;
    
        para = [[NSMutableParagraphStyle alloc] init];
        [para setParagraphStyle:[NSParagraphStyle defaultParagraphStyle]];
        para.alignment = align;
        para.tailIndent = indent;
        
        attr = [[NSMutableDictionary alloc] init];
        attr[NSFontAttributeName] = font;
        attr[NSParagraphStyleAttributeName] = para;
        return attr;
}

- (int)numberOfRowsInTableView:(NSTableView *)tableView;
{
    return (tableView == trialTable) ? kTrialTableRows : kTableRows;
}

// Return an NSAttributedString for a cell in the percent performance table
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row {

    NSString *string;
    NSDictionary *attr = fontAttr;

    if (row == kBlankRow0 || row == kBlankRow1) {        // the blank rows
        return @" ";
    }
    switch (tableColumn.identifier.intValue) {
        case kColorColumn:
            string = NSLocalizedString(@" ", @"Blank String");
            break;
        case kEOTColumn:
            attr = labelFontAttr;
            if (row < self.numEOTDisplayed) {
                string = [NSString stringWithFormat:@"%@:", self.displayedEOTNames[self.numEOTDisplayed - row - 1]];
            }
            else if (row == kTotalRow) {
                string = NSLocalizedString(@"Total:", @"Total");
            }
            else if (row == kRewardsRow) {
                string = NSLocalizedString(@"Rewards:", @"Rewards");
            }
            else if (row == kComputerRow) {
                string = NSLocalizedString(@"Computer:", @"Computer");
            }
            else {
                string = [NSString stringWithFormat:@"Unparsed row number %ld", row];
            }
            break;
            ;
        case kDayColumn:
            if (row == kTotalRow) {
                string = [NSString stringWithFormat:@"%ld", dayEOTTotal];
            }
            else if (row == kRewardsRow) {
                string = [NSString stringWithFormat:@"%ld", dayEOTs[kEOTCorrect]];
            }
            else if (dayEOTTotal == 0) {
                string = @"0%";
            }
            else if (row == kComputerRow) {        // row reserved for computer failures
               string = [NSString stringWithFormat:@"%ld", dayComputer];
            }
            else {
               string = [NSString stringWithFormat:@"%ld%%",
                         (long)round(dayEOTs[self.numEOTDisplayed - row - 1] * 100.0 / dayEOTTotal)];
            }
            break;
       case kRecentColumn:
            if (row == kTotalRow) {
                string = [NSString stringWithFormat:@"%ld", recentEOTTotal];
            }
            else if (row == kRewardsRow) {
                string = [NSString stringWithFormat:@"%ld", recentEOTs[kEOTCorrect]];
            }
            else if (recentEOTTotal == 0) {
                string = @"0%";
            }
            else if (row == kComputerRow) {        // row reserved for computer failures
               string = [NSString stringWithFormat:@"%ld", recentComputer];
            }
            else {
                string = [NSString stringWithFormat:@"%ld%%",
                          (long)round(recentEOTs[self.numEOTDisplayed - row - 1] * 100.0 / recentEOTTotal)];
            }
            break;
        default:
            string = NSLocalizedString(@"???", @"Unknown String");
            break;
    }
    return [[NSAttributedString alloc] initWithString:string attributes:attr];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                       context:(void *)context;
{
    if ([keyPath isEqualTo:kLLSubjectNumberKey]) {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            @synchronized(self) {
                [self readDayCounts];
            }
        });
    }
}

- (void)readDayCounts;
{
    [self.task.settingsController readDayCounts:self.countsKeys countsValues:self.countsValues];
    // The only time we readCounts is when we initialize or when the subject number changes. The latter
    // calls for a reset.
    [self reset:nil eventTime:nil];
    // needsDisplay must be set on main thread
    dispatch_async(dispatch_get_main_queue(), ^{
        self->dayPlot.needsDisplay = YES;
    });
    self.lastEOTCode = -1;
}

// When colorOrder is set, update the color order for all the plots in the summary window
- (void)setColorOrder:(NSArray<NSColor *> *)cArray;
{
    _colorOrder = dayPlot.colorOrder = recentPlot.colorOrder = eotHistory.colorOrder = cArray;
}

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
{
    if (tableView == percentTable) {
        return [self percentTableColumn:tableColumn row:row];
    }
    else if (tableView == trialTable) {
        return [self trialTableColumn:tableColumn row:row];
    }
    else {
        return @"";
    }
}

- (BOOL)tableView:(NSTableView *)tableView shouldSelectRow:(int)row;
{
    return NO;
}

- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn
               row:(int)rowIndex;
{
    if (tableView != percentTable) {
        return;
    }
    [cell setDrawsBackground:YES];
    NSColor *backColor = [NSColor whiteColor];
    if (tableColumn.identifier.intValue == kColorColumn) {
        if (rowIndex < self.numEOTDisplayed) {
            backColor = [LLStandardDataEvents eotColor:self.numEOTDisplayed - rowIndex - 1];
        }
    }
    else if (!newTrial && (self.lastEOTCode == rowIndex) && (rowIndex < kMaxNumEOTDisplayed)) {
        backColor = [NSColor selectedControlColor];
    }
    [cell setBackgroundColor:backColor];
}

// Fill table at the bottom of the display showing how many trials have been completed.  This method must be
// overridden to fill with task specific information.

- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    return nil;
}

- (void)windowDidBecomeKey:(NSNotification *)aNotification;
{
    [[NSUserDefaults standardUserDefaults] setObject:@YES forKey:kSummaryWindowVisibleKey];
}

- (void)windowDidLoad;
{
    [super windowDidLoad];
    self.colorOrder = [LLStandardDataEvents standardEOTColorOrder];
    self.window.delegate = self;
    self.windowFrameAutosaveName = kSummaryWindowAutosaveKey;
    [self.window setFrameUsingName:kSummaryWindowAutosaveKey];                // needed when opened a second time
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kSummaryWindowVisibleKey]) {
        [self.window makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    }

    [trialTable reloadData];
    [percentTable reloadData];
}

- (BOOL)windowShouldClose:(NSNotification *)aNotification;
{
    [self.window orderOut:self];
    [[NSUserDefaults standardUserDefaults] setObject:@NO forKey:kSummaryWindowVisibleKey];
    [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    return NO;
}

- (void)writeDayCounts;
{
    [self.task.settingsController writeDayCounts:self.countsKeys countsValues:self.countsValues];
}

// MARK: Lablib event handlers

- (void)extendedEOT:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long extEotCode;
    long mappedCode;
    long mapToDisplayedEOT[kExtendedEOTTypes] = {0, 1, 2, 3, 4, -1, 5};

    [eventData getBytes:&extEotCode length:sizeof(long)];
    mappedCode = mapToDisplayedEOT[extEotCode];
    self.lastEOTCode = self.numEOTDisplayed - mappedCode - 1;
    if (mappedCode >= 0) {
        recentEOTs[mappedCode]++;
        recentEOTTotal++;
        dayEOTs[mappedCode]++;
        dayEOTTotal++;
        [eotHistory addEOT:mappedCode];
        recentPlot.needsDisplay = dayPlot.needsDisplay = YES;
        [self writeDayCounts];
    }
    newTrial = NO;
    [percentTable reloadData];
    [trialTable reloadData];
}

- (void)leverDown:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    symbolView.leverState = kSymbolOn;
    [symbolView setNeedsDisplay:YES];
}

- (void)leverUp:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    symbolView.leverState = kSymbolOff;
    [symbolView setNeedsDisplay:YES];
}

- (void)lickStartTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [symbolView setLickState:kSymbolOn];
}

- (void)lickEndTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [symbolView setLickState:kSymbolOff];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    recentComputer = recentEOTTotal = 0;
    for (long index = 0; index < kMaxNumEOTDisplayed; index++) {
        recentEOTs[index] = 0;
    }
    accumulatedRunTimeS = 0;
    if (taskMode == kTaskRunning) {
        lastStartTimeS = [LLSystemUtil getTimeS];
    }
    [self->percentTable reloadData];
    [self->trialTable reloadData];
    [eotHistory reset];
    // needsDisplay must be set on main thread
    dispatch_async(dispatch_get_main_queue(), ^{
        self->recentPlot.needsDisplay = self->eotHistory.needsDisplay = YES;
    });
}

// Respond to a new subject by either clearing the day counts or reading existing day counts for the new subject.
// We need to pause (sleep) briefly before doing this, because sometimes the subjectNumber event gets posted long
// before all the other changes have been made to standardUserDefaults.  Waiting a second or so seems to do the
// trick

- (void)setNumEOTDisplayed:(long)numDisplayed;
{
    _numEOTDisplayed = MIN(kMaxNumEOTDisplayed, numDisplayed);
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&taskMode length:sizeof(long)];
    switch (taskMode) {
        case kTaskRunning:
            lastStartTimeS = [LLSystemUtil getTimeS];
            break;
        case kTaskStopping:
            accumulatedRunTimeS += [LLSystemUtil getTimeS] - lastStartTimeS;
            break;
        default:
            break;
    }
}

- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long certifyCode; 
    
    [eventData getBytes:&certifyCode length:sizeof(long)];
    if (certifyCode != 0) { // -1 because computer errors stored separately
        recentComputer++;  
        dayComputer++;  
    }
}

@end
