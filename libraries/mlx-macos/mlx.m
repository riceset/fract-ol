#import <AppKit/AppKit.h>
#import <ImageIO/ImageIO.h>
#include <limits.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include "mlx.h"

typedef struct {
    int width;
    int height;
    uint32_t *pixels;
} MLXImage;

@class MLXContext;

@interface MLXView : NSView
@property (nonatomic, weak) MLXContext *context;
@end

@interface MLXContext : NSObject <NSWindowDelegate> {
@public
    int (*keyCallback)(int, void *);
    int (*closeCallback)(void *);
    int (*mouseCallback)(int, int, int, void *);
    void *keyParam;
    void *closeParam;
    void *mouseParam;
    CGImageRef frame;
}
@property (nonatomic, strong) NSWindow *window;
@property (nonatomic, strong) MLXView *view;
@property (nonatomic, copy) NSString *capturePath;
@property (nonatomic) BOOL running;
@end

@implementation MLXContext
- (void)dealloc {
    if (frame)
        CGImageRelease(frame);
}

- (BOOL)windowShouldClose:(NSWindow *)sender {
    (void)sender;
    if (closeCallback)
        closeCallback(closeParam);
    else
        self.running = NO;
    return NO; // C code owns cleanup after the event loop returns.
}
@end

@implementation MLXView
- (BOOL)isFlipped { return YES; }
- (BOOL)acceptsFirstResponder { return YES; }
- (BOOL)isOpaque { return YES; }

- (void)drawRect:(NSRect)dirtyRect {
    (void)dirtyRect;
    [[NSColor blackColor] setFill];
    NSRectFill(self.bounds);
    MLXContext *context = self.context;
    if (!context || !context->frame)
        return;
    NSImage *image = [[NSImage alloc] initWithCGImage:context->frame
        size:NSMakeSize(CGImageGetWidth(context->frame),
                        CGImageGetHeight(context->frame))];
    [[NSGraphicsContext currentContext] setImageInterpolation:NSImageInterpolationNone];
    [image drawInRect:self.bounds fromRect:NSZeroRect
        operation:NSCompositingOperationCopy fraction:1.0
        respectFlipped:YES hints:nil];
}

- (void)keyDown:(NSEvent *)event {
    MLXContext *context = self.context;
    if (context && context->keyCallback)
        context->keyCallback(event.keyCode, context->keyParam);
}

- (void)scrollWheel:(NSEvent *)event {
    MLXContext *context = self.context;
    if (!context || !context->mouseCallback || event.scrollingDeltaY == 0)
        return;
    NSPoint point = [self convertPoint:event.locationInWindow fromView:nil];
    // Match the two scroll button values used by the Linux MiniLibX backend.
    context->mouseCallback(event.scrollingDeltaY > 0 ? 4 : 5,
        (int)point.x, (int)point.y, context->mouseParam);
}
@end

static MLXContext *context_for(void *ptr) {
    return (__bridge MLXContext *)ptr;
}

void *mlx_init(void) {
    MLXContext *context = [MLXContext new];
    const char *capture = getenv("MLX_SCREENSHOT");
    if (capture && *capture) {
        context.capturePath = [[NSFileManager defaultManager]
            stringWithFileSystemRepresentation:capture length:strlen(capture)];
        if (!context.capturePath)
            return NULL;
    } else {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
    }
    return (__bridge_retained void *)context;
}

void *mlx_new_window(void *mlx, int width, int height, const char *title) {
    MLXContext *context = context_for(mlx);
    if (!context || width <= 0 || height <= 0 || context.window)
        return NULL;
    if (context.capturePath)
        return mlx;
    NSRect rect = NSMakeRect(0, 0, width, height);
    context.window = [[NSWindow alloc] initWithContentRect:rect
        styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable
            | NSWindowStyleMaskMiniaturizable
        backing:NSBackingStoreBuffered defer:NO];
    context.window.releasedWhenClosed = NO;
    context.window.title = [NSString stringWithUTF8String:title];
    context.view = [[MLXView alloc] initWithFrame:rect];
    context.view.context = context;
    context.window.contentView = context.view;
    context.window.delegate = context;
    [context.window center];
    [context.window makeFirstResponder:context.view];
    return mlx;
}

void *mlx_new_image(void *mlx, int width, int height) {
    if (!mlx || width <= 0 || width > INT_MAX / 4 || height <= 0
        || (size_t)height > SIZE_MAX / ((size_t)width * 4))
        return NULL;
    MLXImage *image = calloc(1, sizeof(*image));
    if (!image)
        return NULL;
    image->width = width;
    image->height = height;
    image->pixels = calloc((size_t)width * height, sizeof(uint32_t));
    if (!image->pixels) {
        free(image);
        return NULL;
    }
    return image;
}

char *mlx_get_data_addr(void *ptr, int *bpp, int *stride, int *endian) {
    MLXImage *image = ptr;
    if (!image)
        return NULL;
    *bpp = 32;
    *stride = image->width * 4;
    *endian = 0;
    return (char *)image->pixels;
}

int mlx_put_image_to_window(void *mlx, void *window, void *ptr, int x, int y) {
    MLXContext *context = context_for(mlx);
    MLXImage *image = ptr;
    if (!context || window != mlx || !image || x != 0 || y != 0)
        return 1;
    // Copy the frame: cub3d may destroy/reuse its buffer before AppKit draws.
    CFDataRef pixels = CFDataCreate(kCFAllocatorDefault,
        (const UInt8 *)image->pixels, (CFIndex)image->width * image->height * 4);
    if (!pixels)
        return 1;
    CGDataProviderRef provider = CGDataProviderCreateWithCFData(pixels);
    CFRelease(pixels);
    if (!provider)
        return 1;
    CGColorSpaceRef color = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    if (!color) {
        CGDataProviderRelease(provider);
        return 1;
    }
    CGImageRef next = CGImageCreate(image->width, image->height, 8, 32,
        image->width * 4, color, kCGBitmapByteOrder32Little | kCGImageAlphaNoneSkipFirst,
        provider, NULL, false, kCGRenderingIntentDefault);
    CGColorSpaceRelease(color);
    CGDataProviderRelease(provider);
    if (!next)
        return 1;
    if (context->frame)
        CGImageRelease(context->frame);
    context->frame = next;
    [context.view setNeedsDisplay:YES];
    return 0;
}

int mlx_key_hook(void *window, int (*callback)(int, void *), void *param) {
    MLXContext *context = context_for(window);
    context->keyCallback = callback;
    context->keyParam = param;
    return 0;
}

int mlx_close_hook(void *window, int (*callback)(void *), void *param) {
    MLXContext *context = context_for(window);
    context->closeCallback = callback;
    context->closeParam = param;
    return 0;
}

int mlx_mouse_hook(void *window, int (*callback)(int, int, int, void *),
    void *param) {
    MLXContext *context = context_for(window);
    context->mouseCallback = callback;
    context->mouseParam = param;
    return 0;
}

static int save_frame(MLXContext *context) {
    if (!context->frame)
        return 1;
    NSURL *url = [NSURL fileURLWithPath:context.capturePath];
    CGImageDestinationRef destination = CGImageDestinationCreateWithURL(
        (__bridge CFURLRef)url, CFSTR("public.png"), 1, NULL);
    if (!destination)
        return 1;
    CGImageDestinationAddImage(destination, context->frame, NULL);
    BOOL ok = CGImageDestinationFinalize(destination);
    CFRelease(destination);
    return ok ? 0 : 1;
}

int mlx_loop(void *mlx) {
    MLXContext *context = context_for(mlx);
    if (context.capturePath)
        return save_frame(context);
    [NSApp finishLaunching];
    [context.window makeKeyAndOrderFront:nil];
    if (@available(macOS 14.0, *))
        [NSApp activate];
    else {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        [NSApp activateIgnoringOtherApps:YES];
#pragma clang diagnostic pop
    }
    context.running = YES;
    while (context.running) {
        @autoreleasepool {
            NSEvent *event = [NSApp nextEventMatchingMask:NSEventMaskAny
                untilDate:[NSDate distantFuture] inMode:NSDefaultRunLoopMode
                dequeue:YES];
            if (event)
                [NSApp sendEvent:event];
            [NSApp updateWindows];
        }
    }
    return 0;
}

int mlx_loop_end(void *mlx) {
    context_for(mlx).running = NO;
    return 0;
}

int mlx_destroy_image(void *mlx, void *ptr) {
    (void)mlx;
    MLXImage *image = ptr;
    if (image) {
        free(image->pixels);
        free(image);
    }
    return 0;
}

int mlx_destroy_window(void *mlx, void *window) {
    (void)window;
    MLXContext *context = context_for(mlx);
    context.window.delegate = nil;
    [context.window close];
    context.window = nil;
    context.view = nil;
    return 0;
}

int mlx_destroy_display(void *mlx) {
    if (mlx)
        (void)CFBridgingRelease(mlx);
    return 0;
}
