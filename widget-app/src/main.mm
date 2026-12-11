#import <Foundation/Foundation.h>

@interface SampleClass:NSObject
- (void)sampleMethod;
@end

@implementation SampleClass

-(void)sampleMethod {
	NSLog(@"Hello world!\n");
}

@end

int main() {
	SampleClass *sample = [[SampleClass alloc]init];
	[sample sampleMethod];
	return 0;
}


