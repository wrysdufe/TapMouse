#import <Cocoa/Cocoa.h>
#import <ApplicationServices/ApplicationServices.h>
typedef struct {int frame,pad;double time;int ident,state,a,b;float x,y,other[14];} Touch;
_Static_assert(sizeof(Touch)==96,"touch");
extern NSArray *MTDeviceCreateList(void) __attribute__((ns_returns_retained));
extern int MTDeviceGetFamilyID(id,int*);
extern int MTDeviceGetDeviceID(id,uint64_t*);
typedef void (*Handler)(void*,Touch*,int,double,int);
extern void MTRegisterContactFrameCallback(id,Handler);
extern void MTUnregisterContactFrameCallback(id,Handler);
extern void MTDeviceStart(id,int);
extern void MTDeviceStop(id);
typedef struct {int i;float x,y;} PointT;
typedef struct {int n; PointT p[8]; double t; CGPoint cursor; BOOL blocked;} Frame;
typedef struct {Frame prev; int candidate; double start; PointT origin; CGPoint cursor; BOOL active;} Detector;
static double distanceP(CGPoint a,CGPoint b){return hypot(a.x-b.x,a.y-b.y);}
static PointT *findP(Frame *f,int i){for(int j=0;j<f->n;j++)if(f->p[j].i==i)return &f->p[j];return NULL;}
static BOOL detect(Detector *d,Frame f,double limit){
 Frame old=d->prev; d->prev=f;
 if(f.blocked||f.n>2||f.t<old.t){d->active=NO;return NO;}
 int added=0;PointT fresh={0};
 for(int j=0;j<f.n;j++){
 PointT p=f.p[j],*q=findP(&old,p.i);
 if(!q){added++;fresh=p;}
 else if(d->active&&p.i!=d->candidate&&hypot(p.x-q->x,p.y-q->y)>.035)d->active=NO;
 }
 if(f.t-d->start>limit)d->active=NO; if(added){
 d->active=added==1&&old.n==f.n-1&&!d->active&&fresh.y>.31&&fresh.x>.05&&fresh.x<.95;
 d->origin=fresh;d->candidate=fresh.i;d->start=f.t;d->cursor=f.cursor;return NO;
 }
 if(!d->active)return NO;
 PointT *p=findP(&f,d->candidate);
 double dt=f.t-d->start;
 if(dt>limit||distanceP(d->cursor,f.cursor)>5||(p&&hypot((p->x-d->origin.x)*42,(p->y-d->origin.y)*75)>2.6)){d->active=NO;return NO;}
 if(!p){d->active=NO;return dt>=.025&&old.n==f.n+1;}
 if(f.n<old.n)d->active=NO;
 return NO;
}
static Detector det;
static BOOL enabled,allowed;
static void *current;
static double lastClick;
static CGPoint lastPos;
static int clicks,hits;
static NSTextField *countLabel;
#include "pad.h"
static void clickAt(CGPoint pos){
 double now=NSProcessInfo.processInfo.systemUptime;
 clicks=(now-lastClick<NSEvent.doubleClickInterval&&distanceP(pos,lastPos)<5)?clicks+1:1;
 lastClick=now;lastPos=pos;
 for(int i=0;i<2;i++){
 CGEventRef e=CGEventCreateMouseEvent(NULL,i?kCGEventLeftMouseUp:kCGEventLeftMouseDown,pos,kCGMouseButtonLeft);
 CGEventSetIntegerValueField(e,kCGMouseEventClickState,clicks);
 CGEventSetFlags(e,CGEventSourceFlagsState(kCGEventSourceStateHIDSystemState));
 CGEventPost(kCGHIDEventTap,e);CFRelease(e);}
}
static BOOL busy(void){
 for(int i=0;i<3;i++)if(CGEventSourceButtonState(kCGEventSourceStateHIDSystemState,i))return YES;
 for(int i=0;i<3;i++)if(CGEventSourceSecondsSinceLastEventType(kCGEventSourceStateHIDSystemState,(CGEventType[]){kCGEventLeftMouseDown,kCGEventRightMouseDown,kCGEventScrollWheel}[i])<.24)return YES;
 return NO;
}
static void input(void *dev,Touch *t,int n,double time,int frame){
 Frame f={.t=time};
 if(n>8||n<0)return;
 for(int i=0;i<n;i++)if(t[i].state==3||t[i].state==4)f.p[f.n++]=(PointT){t[i].ident,t[i].x,t[i].y};
 CGEventRef e=CGEventCreate(NULL);f.cursor=CGEventGetLocation(e);CFRelease(e);f.blocked=busy();
 double received=NSProcessInfo.processInfo.systemUptime;
 dispatch_async(dispatch_get_main_queue(),^{
 if(current!=dev||!enabled)return;
 if(uptime()-received>.09){pad=(Pad){0};det.active=NO;return;}
 slide(f);
 if(detect(&det,f,[NSUserDefaults.standardUserDefaults boolForKey:@"slow"]?.245:.185)&&NSProcessInfo.processInfo.systemUptime-received<.12&&!busy()){
 countLabel.stringValue=[NSString stringWithFormat:@"已识别轻点  ·  %d 次",++hits];
 if(allowed&&CGPreflightPostEventAccess())clickAt(f.cursor);
 }
 });
}
@interface App:NSObject<NSApplicationDelegate>
@end
@implementation App{
 NSStatusItem *item;NSMenuItem *toggle,*status,*slow;
 NSMenuItem *mode; NSButton *check; NSSlider *slider; NSTextField *caption; NSWindow *win;NSTextField *info;NSButton *grant,*test;
 id device;uint64_t uid;int tests;
}
-(void)disconnect{
 pad=(Pad){0};until=0;current=NULL;det=(Detector){0};
 if(device){MTUnregisterContactFrameCallback(device,input);MTDeviceStop(device);device=nil;}
}
-(void)refresh{
 id found=nil;uint64_t key=0;
 for(id dev in MTDeviceCreateList()){
 int family=0;MTDeviceGetFamilyID(dev,&family);
 if(family==0x70){found=dev;MTDeviceGetDeviceID(dev,&key);break;}}
 if(!found||uid!=key)[self disconnect];
 if(found&&!device){uid=key;device=found;current=(__bridge void*)device;MTRegisterContactFrameCallback(device,input);MTDeviceStart(device,0);}
 allowed=CGPreflightPostEventAccess();
 configure(enabled&&device&&allowed&&padMode);
 mode.state=check.state=padMode;
 slider.enabled=padMode;
 caption.stringValue=[NSString stringWithFormat:@"指针速度  %.1f×",speed];
 meter.stringValue=[NSString stringWithFormat:@"滑动 %d 次    ·    已拦截 %d 个滚动事件",strokes,filtered];
 NSString *s=!enabled?@"已暂停":!device?@"等待 Magic Mouse 连接":!allowed?@"需要开启辅助功能权限":tracking?@"Magic Mouse 已连接，触摸板模式已开启":padMode?@"无法拦截滚动，请检查权限并重启应用":@"Magic Mouse 已连接，仅轻点单击";
 status.title=s;info.stringValue=s;item.button.toolTip=s;
 grant.hidden=allowed;toggle.state=enabled;slow.state=[NSUserDefaults.standardUserDefaults boolForKey:@"slow"];
 item.button.image=[NSImage imageWithSystemSymbolName:enabled&&allowed&&device?@"computermouse.fill":@"computermouse" accessibilityDescription:@"轻点鼠标"];
}
-(void)changeMode:(id)sender{
 padMode=!padMode;[NSUserDefaults.standardUserDefaults setBool:!padMode forKey:@"tapOnly"];det=(Detector){0};[self refresh];
}
-(void)changeSpeed:(NSSlider*)sender{
 speed=sender.doubleValue;[NSUserDefaults.standardUserDefaults setDouble:speed forKey:@"speed"];
 caption.stringValue=[NSString stringWithFormat:@"指针速度  %.1f×",speed];
}
-(void)flip:(id)sender{enabled=!enabled;[NSUserDefaults.standardUserDefaults setBool:!enabled forKey:@"paused"];det=(Detector){0};[self refresh];}
-(void)sensitivity:(id)sender{[NSUserDefaults.standardUserDefaults setBool:!slow.state forKey:@"slow"];[self refresh];}
-(void)permission:(id)sender{
 if(![NSUserDefaults.standardUserDefaults boolForKey:@"requested"]){
 [NSUserDefaults.standardUserDefaults setBool:YES forKey:@"requested"];
 AXIsProcessTrustedWithOptions((__bridge CFDictionaryRef)@{(__bridge NSString*)kAXTrustedCheckOptionPrompt:@YES});
 }else [NSWorkspace.sharedWorkspace openURL:[NSURL URLWithString:@"x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"]];
}
-(void)show:(id)sender{[win center];[win makeKeyAndOrderFront:nil];[NSApp activateIgnoringOtherApps:YES];}
-(void)trial:(id)sender{test.title=[NSString stringWithFormat:@"单击成功  ✓  %d",++tests];}
-(NSTextField*)label:(NSString*)str y:(int)y size:(int)size{
 NSTextField *l=[NSTextField labelWithString:str];l.frame=NSMakeRect(12,y,436,size+10);l.alignment=NSTextAlignmentCenter;l.font=[NSFont systemFontOfSize:size weight:size>18?NSFontWeightBold:NSFontWeightRegular];[win.contentView addSubview:l];return l;
}
-(NSMenuItem*)entry:(NSString*)title action:(SEL)sel{NSMenuItem *m=[item.menu addItemWithTitle:title action:sel keyEquivalent:@""];m.target=self;return m;}
-(void)applicationDidFinishLaunching:(NSNotification*)note{
 padMode=![NSUserDefaults.standardUserDefaults boolForKey:@"tapOnly"];
 speed=[NSUserDefaults.standardUserDefaults doubleForKey:@"speed"];if(speed<.4||speed>2)speed=1;
 enabled=![NSUserDefaults.standardUserDefaults boolForKey:@"paused"];
 item=[NSStatusBar.systemStatusBar statusItemWithLength:NSVariableStatusItemLength];item.menu=[NSMenu new];
 status=[self entry:@"连接中" action:NULL];
 toggle=[self entry:@"启用轻点鼠标" action:@selector(flip:)];
 mode=[self entry:@"触摸板模式" action:@selector(changeMode:)];
 slow=[self entry:@"允许稍慢的轻点" action:@selector(sensitivity:)];
 [self entry:@"设置与测试…" action:@selector(show:)];
 [item.menu addItem:NSMenuItem.separatorItem];
 [item.menu addItemWithTitle:@"退出轻点鼠标" action:@selector(terminate:) keyEquivalent:@"q"];
 win=[[NSWindow alloc]initWithContentRect:NSMakeRect(0,0,460,434) styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskClosable backing:NSBackingStoreBuffered defer:NO];win.releasedWhenClosed=NO;win.title=@"轻点鼠标";
 [self label:@"轻点鼠标" y:380 size:23];
 info=[self label:@"" y:345 size:15];info.textColor=NSColor.controlAccentColor;
 check=[NSButton checkboxWithTitle:@"触摸板模式" target:self action:@selector(changeMode:)];
 check.frame=NSMakeRect(175,305,124,28);[win.contentView addSubview:check];
 [self label:@"单指滑动移动指针，抬手停住。按住 ⌥ Option 滑动可滚动。" y:275 size:13];
 [self label:@"轻点鼠标前部即可单击。关闭触摸板模式可恢复单指滚动。" y:252 size:13];
 caption=[self label:@"" y:211 size:13];caption.frame=NSMakeRect(38,207,130,24);
 slider=[NSSlider sliderWithValue:speed minValue:.4 maxValue:2 target:self action:@selector(changeSpeed:)];
 slider.frame=NSMakeRect(171,208,235,24);slider.accessibilityLabel=@"指针速度";[win.contentView addSubview:slider];
 meter=[self label:@"" y:169 size:12];meter.textColor=NSColor.secondaryLabelColor;
 grant=[NSButton buttonWithTitle:@"开启辅助功能权限…" target:self action:@selector(permission:)];grant.frame=NSMakeRect(110,123,240,36);grant.bezelColor=NSColor.controlAccentColor;[win.contentView addSubview:grant];
 test=[NSButton buttonWithTitle:@"在这里测试单击" target:self action:@selector(trial:)];test.frame=NSMakeRect(110,83,240,36);[win.contentView addSubview:test];
 countLabel=[self label:@"已识别轻点  ·  0 次" y:54 size:13];
 [self label:@"关窗后继续运行，可从菜单栏鼠标图标暂停或退出。" y:15 size:12].textColor=NSColor.secondaryLabelColor;
 [self refresh];[self show:nil];
 [NSTimer scheduledTimerWithTimeInterval:3 repeats:YES block:^(NSTimer *t){[self refresh];}];
}
-(void)applicationWillTerminate:(NSNotification*)n{[self disconnect];}
@end
int main(int argc,char **argv){@autoreleasepool{
 if(argc>1&&!strcmp(argv[1],"--test")){
 for(int i=0;i<7;i++){
 Detector d={0};Frame f={.t=1};if(i==1)f.p[f.n++]=(PointT){2,.8,.7};
 detect(&d,f,.185);f.t+=.5;f.p[f.n++]=(PointT){1,.3,.7};detect(&d,f,.185);
 f.t+=i==2?.3:.075;if(i==3)f.p[0].y+=.1;if(i==4)f.cursor.x+=15;if(i==5)f.blocked=YES;if(i==6)f.p[f.n++]=(PointT){3,.6,.6};
 detect(&d,f,.185);f.n=i==1;f.t+=.015;
 if(detect(&d,f,.185)!=(i<2))return 1;
 }puts("7 tests passed");return testPad();}
 NSApplication *app=NSApplication.sharedApplication;App *delegate=[App new];app.delegate=delegate;[app run];}}
