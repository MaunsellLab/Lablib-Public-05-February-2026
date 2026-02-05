//
//  ViewController.h
//  EyelinkDemo
//
//  Created by eyelink on 2022-05-27.
//

#import <Cocoa/Cocoa.h>

@interface ViewController : NSViewController

@property (weak) IBOutlet NSButton *connect_eyelink;
@property (weak) IBOutlet NSButton *disconnect_eyelink;
@property (weak) IBOutlet NSTextField *display_eyelink;
@property (weak) IBOutlet NSTextField *ip_address;


@property (nonatomic, assign) BOOL connected;
@property (nonatomic, assign) BOOL recording;

@end

