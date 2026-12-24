typedef struct { PointT last; double time; BOOL valid,moving; double rx,ry; } Pad;
static Pad pad;
static BOOL padMode,tracking;
static double speed=1,until;
static CFMachPortRef tap;
static CGEventSourceRef source;
static int strokes,filtered;
static NSTextField *meter;
static CGPoint step(Pad *s,Frame f,double gain){
 CGPoint zero=CGPointZero;
 if(f.n!=1){*s=(Pad){0};return zero;}
 PointT p=f.p[0];
 double dt=f.t-s->time;
 double x=(p.x-s->last.x)*42,y=(s->last.y-p.y)*75;
 double mm=hypot(x,y);
 if(!s->valid||s->last.i!=p.i||dt<=0||dt>.12||mm>13||!isfinite(mm)){
 *s=(Pad){.last=p,.time=f.t,.valid=YES};return zero;
 }
 if(!s->moving&&mm<.85)return zero;
 s->last=p;s->time=f.t;
 if(mm<.065)return zero;
 if(!s->moving){x*=1-.75/mm;y*=1-.75/mm;s->moving=YES;}
 double scale=gain*(9+fmin(45,mm/fmax(dt,.008)*.31));
 double dx=x*scale+s->rx,dy=y*scale+s->ry;
 s->rx=dx-round(dx);s->ry=dy-round(dy);
 return CGPointMake(round(dx),round(dy));
}
static BOOL optionDown(void){return (CGEventSourceFlagsState(kCGEventSourceStateHIDSystemState)&kCGEventFlagMaskAlternate)!=0;}
static double uptime(void){return NSProcessInfo.processInfo.systemUptime;}
static CGEventRef filter(CGEventTapProxy proxy,CGEventType type,CGEventRef ev,void *ctx){
 if(type==kCGEventTapDisabledByTimeout||type==kCGEventTapDisabledByUserInput){if(tracking)CGEventTapEnable(tap,true);return ev;}
 if(type==kCGEventScrollWheel&&tracking&&!optionDown()&&CGEventGetIntegerValueField(ev,kCGScrollWheelEventIsContinuous)){
 double now=uptime();
 if(now<until){filtered++;if(CGEventGetIntegerValueField(ev,kCGScrollWheelEventMomentumPhase))until=now+.15;return NULL;}
 }
 return ev;
}
static void configure(BOOL want){
 if(want&&!tap){
 tap=CGEventTapCreate(kCGSessionEventTap,kCGHeadInsertEventTap,kCGEventTapOptionDefault,CGEventMaskBit(kCGEventScrollWheel),filter,NULL);
 if(tap){CFRunLoopSourceRef r=CFMachPortCreateRunLoopSource(NULL,tap,0);CFRunLoopAddSource(CFRunLoopGetMain(),r,kCFRunLoopCommonModes);CFRelease(r);}
 }
 if(!source){source=CGEventSourceCreate(kCGEventSourceStatePrivate);if(source)CGEventSourceSetLocalEventsSuppressionInterval(source,0);}
 tracking=want&&tap&&source;
 if(tap&&CGEventTapIsEnabled(tap)!=tracking)CGEventTapEnable(tap,tracking);
 if(!tracking){pad=(Pad){0};until=0;}
}
static void slide(Frame f){
 if(!tracking)return;
 if(optionDown()||f.n>1){pad=(Pad){0};until=0;det.active=NO;return;}
 if(f.n==1)until=uptime()+.23;
 BOOL was=pad.moving;
 CGPoint delta=step(&pad,f,speed);
 if(!pad.moving)return;
 det.active=NO;
 if(!was)strokes++;
 if(delta.x==0&&delta.y==0)return;
 CGEventType type=kCGEventMouseMoved;
 CGMouseButton b=kCGMouseButtonLeft;
 if(CGEventSourceButtonState(kCGEventSourceStateHIDSystemState,0))type=kCGEventLeftMouseDragged;
 else if(CGEventSourceButtonState(kCGEventSourceStateHIDSystemState,1)){type=kCGEventRightMouseDragged;b=kCGMouseButtonRight;}
 CGPoint pos=CGPointMake(f.cursor.x+delta.x,f.cursor.y+delta.y);
 CGEventRef e=CGEventCreateMouseEvent(source,type,pos,b);
 if(!e)return;
 CGEventSetIntegerValueField(e,kCGMouseEventDeltaX,delta.x);
 CGEventSetIntegerValueField(e,kCGMouseEventDeltaY,delta.y);
 CGEventSetFlags(e,CGEventSourceFlagsState(kCGEventSourceStateHIDSystemState));
 CGEventPost(kCGHIDEventTap,e);CFRelease(e);
}
static int testPad(void){
 Pad s={0};Frame f={.n=1,.t=1,.p={{1,.4,.5}}};
 #define CHECK(expr) if(!(expr)){printf("failed %d\n",__LINE__);return 2;}
 #define ZERO() CHECK(CGPointEqualToPoint(step(&s,f,1),CGPointZero))
 ZERO(); f.t+=.015;f.p[0].x+=.01;ZERO();
 f.t+=.015;f.p[0].x+=.03;CHECK(step(&s,f,1).x>0);
 f.t+=.015;f.p[0].y+=.03;CHECK(step(&s,f,1).y<0);
 f.t+=.015;f.p[0].x-=.03;CHECK(step(&s,f,1).x<0);
 f.t+=.015;f.p[0].y-=.03;CHECK(step(&s,f,1).y>0);
 f.n=0;ZERO();f.n=1;f.t+=.015;f.p[0].x=.65;ZERO();
 f.n=2;ZERO();f.n=1;f.t+=.015;f.p[0].x=.45;ZERO();
 f.t+=.015;f.p[0].i++;f.p[0].x=.5;ZERO();
 f.t+=.25;f.p[0].x=.6;ZERO();
 f.t+=.015;f.p[0].y=.9;ZERO();
 puts("13 pointer tests passed");return 0;
}
