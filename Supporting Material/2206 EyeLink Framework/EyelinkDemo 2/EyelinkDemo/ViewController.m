//
//  ViewController.m
//  EyelinkDemo
//
//  Created by eyelink on 2022-05-27.
//

#import "ViewController.h"
#include <eyelink_core/core_expt.h>

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.ip_address.stringValue = @"100.1.1.1";
    // Do any additional setup after loading the view.
    self.recording= FALSE;
    self.connected= FALSE;
}

- (IBAction)connectEyelink:(id)sender {
    const char* utf8String = [self.ip_address.stringValue UTF8String];
    size_t len = strlen(utf8String) + 1;
    char mac [len];
    memcpy(mac, utf8String, len);
    set_eyelink_address(mac);
    if(open_eyelink_connection(0) !=0) // connect to the tracker
    {
        self.display_eyelink.stringValue = @"Connection failed";
        self.connected= FALSE;
        return;
    }
    self.connected = TRUE;
    self.display_eyelink.stringValue = @"Connection Success";
    eyecmd_printf("link_sample_data  = LEFT,RIGHT,GAZE"); // tell tracker to send data over the link
    eyecmd_printf("binocular_enabled =YES"); // enable binocular
    set_offline_mode();
        
}
- (IBAction)disConnectEyelink:(id)sender {
    if(self.connected)
    {
        close_eyelink_system(); // disconnect from tracker
        self.display_eyelink.stringValue = @"Disconnected";
        self.recording = FALSE;
        self.connected = FALSE;
    }
}

- (void)setRepresentedObject:(id)representedObject {
    [super setRepresentedObject:representedObject];

    // Update the view, if already loaded.
}


@end
