#pragma once

#import <Cocoa/Cocoa.h>

@interface AppDelegate : NSObject <NSApplicationDelegate, NSWindowDelegate>

- (void)ShowOpacitySettings:(id)sender;
- (void)RunOnStartupToggle:(id)sender;
- (void)RunMinimizedToggle:(id)sender;
@end
