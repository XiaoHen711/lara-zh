#import <Foundation/Foundation.h>
#import "partial.h"

int main(void) {
    @autoreleasepool {
        NSString *urlString = @"https://updates.cdn-apple.com/2025FallFCS/patches/093-53850/56965A4D-4412-47AB-AD42-BFB5EB2ACA34/com_apple_MobileAsset_SoftwareUpdate/7aea184a3f99ca9320fac51dcca608afc84df710.zip";
        NSError *error = nil;
        Partial *zip = [Partial partialZipWithURL:[NSURL URLWithString:urlString] error:&error];
        if (!zip) {
            fprintf(stderr, "PATCHED_PARTIAL_TEST_FAIL_INIT: %s\n", error.localizedDescription.UTF8String ?: "(nil)");
            return 1;
        }

        NSData *data = [zip getFileForPath:@"AssetData/boot/BuildManifest.plist" error:&error];
        if (!data) {
            fprintf(stderr, "PATCHED_PARTIAL_TEST_FAIL_FETCH: %s\n", error.localizedDescription.UTF8String ?: "(nil)");
            return 2;
        }

        id plist = [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:&error];
        if (!plist) {
            fprintf(stderr, "PATCHED_PARTIAL_TEST_FAIL_PARSE: %s\n", error.localizedDescription.UTF8String ?: "(nil)");
            return 3;
        }

        printf("PATCHED_PARTIAL_TEST_OK bytes=%lu keys=%lu\n",
               (unsigned long)data.length,
               (unsigned long)((NSDictionary *)plist).count);
        return 0;
    }
}
