//
// LLNIDAQConfigure.m
// Lablib
//
// Copyright 2020-2025 All rights reserved.
//

@import AppKit;
#import "LLNIDAQConfigure.h"

#define kAIChannels             16
#define kDigitalBits            16

typedef enum {kSampleTable = 0, kTimestampTable} LLTableType;

@interface LLNIDAQConfigure()

@property (retain) LLDataDevice *nidaq;
@property (retain) NSArray *topLevelObjects;

@end

@implementation LLNIDAQConfigure

- (void)configure;
{
    [NSApp runModalForWindow:self.settingsWindow];
    [self.settingsWindow orderOut:self];
}

- (instancetype)init:(LLDataDevice *)nidaqDataDevice;
{
    NSArray *theArray;

    if ((self = [super init]) != nil) {
        _nidaq = nidaqDataDevice;
        [[NSBundle bundleForClass:[_nidaq class]] loadNibNamed:@"LLNIDAQDataSettings" owner:self topLevelObjects:&theArray];
        _topLevelObjects = theArray;
    }
    return self;
}

- (int)numberOfRowsInTableView:(NSTableView *)tableView;
{
    switch (tableView.tag) {
        case kSampleTable:
            return kAIChannels;
            break;
        case kTimestampTable:
            return kDigitalBits;
            break;
        default:
            return 0;
            break;
    }
}

- (IBAction)ok:(id)sender;
{
    [NSApp stopModal];
}

// Delegate method that supplies the table in the configuration dialog with values to display

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
{
    unsigned long rows, enabledBits;
    NSArray *valueArray;
    
    switch (tableView.tag) {
        case kSampleTable:
            rows = kAIChannels;
            valueArray = [self.nidaq AIPeriodMS];
            enabledBits = [self.nidaq enabledAIChannels];
            break;
        case kTimestampTable:
            rows = kDigitalBits;
            valueArray = self.nidaq.DIPeriodMS;
            enabledBits = [self.nidaq enabledDIChannels];
            break;
        default:
            return nil;
            break;
    }
    NSParameterAssert(row >= 0 && row < rows);
    if ([tableColumn.identifier isEqual:@"enabled"]) {
        return [NSNumber numberWithBool:((enabledBits & (0x1 << row)) > 0)];
    }
    if ([tableColumn.identifier isEqual:@"channel"]) {
        return @(row);
    }
    if ([tableColumn.identifier isEqual:@"periodMS"] || [tableColumn.identifier isEqual:@"DIPeriodMS"]) {
        return valueArray[row];
    }
    return @"???";
}

// Delegate method called when the user changes values in the sample or timestamp tables in the
// configuration dialog.

- (void)tableView:(NSTableView *)aTableView setObjectValue:(id)anObject
                                        forTableColumn:(NSTableColumn *)aTableColumn row:(int)rowIndex;
{
    unsigned long rows, enabledBits;
    
    switch (aTableView.tag) {
        case kSampleTable:
            rows = kAIChannels;
            enabledBits = [self.nidaq enabledAIChannels];
            break;
        case kTimestampTable:
            rows = kDigitalBits;
            enabledBits = [self.nidaq enabledDIChannels];
            break;
        default:
            return;
            break;
    }
    NSParameterAssert(rowIndex >= 0 && rowIndex < rows);
    if ([aTableColumn.identifier isEqual:@"enabled"]) {
        if ([anObject boolValue]) {
            enabledBits |= (0x01 << rowIndex);
        }
        else {
            enabledBits &= ~(0x01 << rowIndex);
        }
        if (aTableView.tag == kSampleTable) {
            self.nidaq.enabledAIChannels = enabledBits;
        }
        else {
            self.nidaq.enabledDIChannels = enabledBits;
        }
    }
    else {
        // All rates are linked for now, so propagate the value across channels.
        if ([aTableColumn.identifier isEqual:@"periodMS"]) {
            for (long c = 0; c < kAIChannels; c++) {
                [[self.nidaq AIPeriodMS] replaceObjectAtIndex:c withObject:anObject];
            }
        }
        else if ([aTableColumn.identifier isEqual:@"DIPeriodMS"]) {
            for (long b = 0; b < kDigitalBits; b++) {
                [[self.nidaq DIPeriodMS] replaceObjectAtIndex:b withObject:anObject];
            }
        }
        [aTableView setNeedsDisplay:YES];                       // display all the changed values
    }
}

@end
