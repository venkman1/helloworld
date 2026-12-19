#pragma once

#import <Cocoa/Cocoa.h>
#import "../AppDelegate.h"

// Every widget supplies a stable ID and a label for its launcher button.
@protocol WidgetDefinition <NSObject>
+ (NSString *)widgetID;
+ (NSString *)launcherTitle;
@end

@interface WidgetWindowController : NSWindowController

- (instancetype)initWithTitle:(NSString *)title
                  contentSize:(NSSize)contentSize;

@end
