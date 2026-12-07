#import "system_headers.h"

@interface NSObject (TestMethodLookup)
+ (int (*)(id, SEL))instanceMethodForSelector:(SEL)selector;
- (int (*)(id, SEL))methodForSelector:(SEL)selector;
- (id)methodSignatureForSelector:(SEL)selector;
+ (BOOL)conformsToProtocol:(Protocol *)protocol;
- (BOOL)conformsToProtocol:(Protocol *)protocol;
@end

@protocol TestParentProtocol
@end

@protocol TestChildProtocol <TestParentProtocol>
@end

@protocol TestUnusedProtocol
@end

@interface TestClass : NSObject <TestChildProtocol>
- (int)testMethodLookup;
@end

@implementation TestClass
+ (void)classSelector {
}
- (void)instanceSelector {
}
- (int)testMethodLookup {
  return 42;
}
@end

@interface TestSubclass : TestClass
@end

@implementation TestSubclass
@end

int test_RespondsToSelector(void) {
  TestClass *instance = [TestClass new];
  SEL instance_sel =
      NSSelectorFromString([NSString stringWithUTF8String:"instanceSelector"]);
  SEL class_sel =
      NSSelectorFromString([NSString stringWithUTF8String:"classSelector"]);
  if (![instance respondsToSelector:instance_sel] ||
      [instance respondsToSelector:class_sel]) {
    return -1;
  }
  if ([TestClass respondsToSelector:instance_sel] ||
      ![TestClass respondsToSelector:class_sel]) {
    return -2;
  }

  TestSubclass *subclass = [TestSubclass new];
  SEL inherited_sel = @selector(testMethodLookup);
  int (*implementation)(id, SEL) = [subclass methodForSelector:inherited_sel];
  int result = -3;
  if (implementation && implementation(subclass, inherited_sel) == 42 &&
      [TestSubclass instanceMethodForSelector:inherited_sel] == implementation &&
      [subclass methodSignatureForSelector:inherited_sel] != nil &&
      [subclass methodSignatureForSelector:class_sel] == nil) {
    result = 0;
  }
  if (![subclass conformsToProtocol:@protocol(TestChildProtocol)] ||
      ![TestSubclass conformsToProtocol:@protocol(TestParentProtocol)] ||
      [subclass conformsToProtocol:@protocol(TestUnusedProtocol)]) {
    result = -4;
  }
  [subclass release];
  [instance release];
  return result;
}
