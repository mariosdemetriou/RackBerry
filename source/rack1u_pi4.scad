// RackBerry: modular 1U rack shelf for Raspberry Pi. This file: Pi 4B and Pi 3B+ mounts, and the shared shelf parts. See ../README.md. CC BY-NC-SA 4.0.
// Printable parts: ear_l ear_r mount_pi4 mount_pi3 filler bar_l bar_r lockpin pin washer. "all" shows the finished shelf.
use <helper_not-a-part.scad>
fitted=true; // false: universal single opening (Pi 3B / 3B+ / 4B). true: Pi 4B only, one cut-out per port
vents=false;  // vent row above the ports; off because the 12 mm label area now covers it
crisp=true;   // true: decorative hexes get straight walls, 1 mm deep
ang=0; back=0; deco=true;   // deco=false: faster fit checks
kx=0; ky=0; kz=0; wy=0; part="all"; // all|ear_l|ear_r|single_l|single_r|double|bar|pin|retest|testplate|check1|check2|picheck|barcheck
H=43.7; W=482.6; D=106; tm=6; fl=4; cl=0.2; TB=14; lipT=12; lipH=14; barT=6; barH=22; trim=17;
RY=D-barT/2; ringH=2; piT=1.6; G=9; hatT=1.6;
p=W/120; hr=p*sqrt(3)/2; hd=1.8; f=3.1;       // cell pitch, row pitch, face depth, hex size
B=[8*p,34*p,60*p,86*p,112*p];                 // raspberries
P=[21*p,47*p,73*p,99*p];                      // Pis, midway between them
S1=12*p; S2=38*p; S3=64*p;                             // seams (mirrored on the right)
Y0=tm+1-5.7;                                  // Pi board front edge: port faces flush with the front face (y=-hd)
ms=0; ml=1.0; rz=3.6;                         // mounts: offset from the flush-port position, holes lengthened front to back; rz: floor of the solder-joint relief behind the front
cj=0.1; rib=0.25;                             // joint clearance; crush ribs reach 0.15 (nominal) into the tail and pull the seam shut
                                              // measured on the 0.2 print: 0.6 mm seam gap, i.e. about 0.05 looser than nominal
bS=7.8; bT=4.3;                               // seam block widths: socket side, tail side
function near(o,r)= len([for(q=[max(-5,r-1):min(5,r+1)]) for(b=berry(q)) if(norm([b-o,(q-r)*0.866])<1.1) 1])>0;
function isb(o,r)= len([for(b=berry(r)) if(abs(b-o)<0.01) 1])>0;

module cellsB(bers,xmin,xmax){
  for(c=bers) for(r=[-5:5]) for(i=[-6:5]){
    o=i+(abs(r)%2)/2; x=c+o*p; z=H/2+r*hr;
    if(isb(o,r)) hexcut(x,z,f,f,-hd-0.01,tm+1);
    else if(abs(o)<5.1 && !near(o,r) && x>xmin && x<xmax) hexcut(x,z,f,crisp?f:1.9,-hd-0.01,-hd+(crisp?1:0.7));
  }
}
DZ=H-5;
wT=25;      // port opening top: 1.4 mm above the USB shells (bottom edge is 1.1 mm below the ports)
vZ=29.5;    // vent row centre
module window3(w){ slab(w,27,6.5,wT-6.5,1,-hd-1,tm+hd+2);
  hull(){ slab(w,27,6.5,wT-6.5,1,-0.3); slab(w,28.5,5,wT-3.5,2.5,-hd-0.01); } }
// Pi 4B port cut-outs, x from the left board edge: [x0, x1, top]; 0.6-0.7 mm side, 0.8 below, 1.0 above
FP=[[1.1,17.1,24.6],[19.1,35.2,24.6],[37.3,54.4,22.1]];
// Pi 3B+ (official drawing): Ethernet left, then two USB stacks. Ports stick out 2.0 mm (Pi 4: 3.0), so the board sits 1 mm further forward
FP3=[[1.8,18.7,22.1],[21,37,24.6],[39,55,24.6]]; yo3=-1;
module slot(x0,x1,z0,z1,y,t){ translate([x0,y+t,z0]) rotate([90,0,0]) linear_extrude(t) rrect(x1-x0,z1-z0,0.8); }
module fittedports(c,flip,fp=FP){ for(q=fp){ a=flip?56-q[1]:q[0]; b=flip?56-q[0]:q[1];
  translate([c-28,0,0]){ slot(a,b,6.8,q[2],-hd-1,Y0+hd+1.2);
    hull(){ slot(a,b,6.8,q[2],-hd+0.45,0.01); slot(a-0.5,b+0.5,6.3,q[2]+0.5,-hd-0.01,0.01); } } } }
module label3(w){ hull(){ slab(w,28,27.2,14.7,1.5,-hd+0.2); slab(w,27.1,28.1,12.9,1,-hd-0.7); } }   // flat area 54 x 12.9: takes 12 mm label tape
module sockcut(x){ translate([x,0,0]){
  translate([0,0,-1]) linear_extrude(DZ+1) offset(delta=cj,$fn=8) dt2d();
  translate([0,D-lipT,-1]) linear_extrude(lipH+1) offset(delta=cj,$fn=8) lip2d(); } }
// small vertical ribs on the undercut flanks, only touching over the last part of the drop
module crush(x,y,sgn,z0,z1){ k=cj+0.6-rib; translate([x-0.41*k,y-sgn*0.912*k,z0]){ cylinder(r1=0.3,r2=0.6,h=2,$fn=24); translate([0,0,1.99]) cylinder(r=0.6,h=z1-z0-1.99,$fn=24); } }
module sockribs(){ difference(){ union(){ for(q=[[4.125,1],[9.875,-1]]) crush(2.5,q[0],q[1],24,DZ+0.1);
  for(q=[[3.125,1],[8.875,-1]]) crush(2.5,D-lipT+q[0],q[1],5,lipH); } lockhole(); } }   // ribs are cut where the lock pins pass
// lock pin: runs front to back through socket wall and tail, stops the spacers sliding down (they have no support of their own)
lkZ=18; lkX=2.5; lkD=3.1;
rearOn=false; // no pins at the back: 3 front lock pins per joint, rear is held by the bar
lkF=[18,26,34]; lkR=7;     // 3 front pins + 1 rear pin per joint. z=18 matches the first single-pin mounts; lower would hit the side ribs
module lockhole(){ for(z=lkF) lockbore(14.5,z,12); if(rearOn) lockbore(D+0.5,lkR,14); }
hangOn=false;   // bar-to-part pins dropped after the first full assembly: solid enough without
hgZ=lipH+3; hgX=[P[0],B[1],P[1],B[2],P[2],B[3],P[3]];     // pins through rear bar + ridge: the parts hang from the bar
module hangbore(x){ lockbore2(x,D+1,hgZ,barT+2); }
module lockbore2(x,y,z,l){ translate([x-lkX,0,0]) lockbore(y,z,l); }
module lockbore(y,z,l){ translate([lkX,y,z]) rotate([90,0,0]) linear_extrude(l) { circle(d=lkD,$fn=24); polygon([[-lkD*0.354,lkD*0.354],[lkD*0.354,lkD*0.354],[0,lkD*0.707]]); } }
module lockpin(){ translate([0,0,1.35]) rotate([0,90,0]) intersection(){ union(){ cylinder(d=7,h=1.6,$fn=32); cylinder(d=2.8,h=12.4,$fn=24); translate([0,0,12.39]) cylinder(d1=2.8,d2=1.8,h=0.6,$fn=24); } translate([-1.35,-10,-1]) cube([2.7,20,20]); } }   // lies flat for strength
module lockpins4(b=0){ for(z=lkF) translate([0,b,z-lkZ]) lockpin_asm(); if(rearOn) translate([0,D-14+b,lkR-lkZ]) lockpin_asm(); }
module lockpin_asm(){ translate([lkX,15.6,lkZ]) rotate([0,0,-90]) translate([0,0,-1.35]) lockpin(); }
// rear ridge, 11 mm tall with two catches (first mounts: 7 mm, one catch; they still fit the deeper groove)
rgH=11;
module ridgeB(o=0){ offset(delta=o) polygon([[-1,lipH-0.5],[1,lipH-0.5],[1,lipH+2.5],[1.5,lipH+3.5],[1,lipH+4.5],[1,lipH+7],[1.5,lipH+8],[1,lipH+9],[1,lipH+rgH],[-1,lipH+rgH],[-1,lipH+9],[-1.5,lipH+8],[-1,lipH+7],[-1,lipH+4.5],[-1.5,lipH+3.5],[-1,lipH+2.5]]); }
module piece(x0,x1,pis,bers,cb,tailR=false,sockL=false,sockR=false,isear=false,flip=false,stop=false,tailL=false,locks=[],hang=[],fp=FP,yo=0){
  a=isear?trim:0; w=x1-x0;
  if(sockL) translate([x0,0,0]) sockribs();
  if(sockR) translate([x1,0,0]) mirror([1,0,0]) sockribs();
  difference(){
    union(){
      translate([x0,0,0]){
        cube([w,tm,H]);
        face2(w,isear?4*p:0);
        translate([a,0,0]) cube([w-a,D,fl]);
        lip(w,a,0); translate([a,RY,0]) rotate([90,0,90]) linear_extrude(w-a) ridgeB();
        if(sockL) cube([bS,TB,H]);
        if(sockR) translate([w-bS,0,0]) cube([bS,TB,H]);
        if(tailL){ cube([bT,TB,H]); mirror([1,0,0]){ dt_tail(); lip_tail();
          translate([-0.5,5.25,0]) cube([0.51,3.5,DZ]); translate([-0.5,D-lipT+4.25,0]) cube([0.51,3.5,lipH]); } }
        if(tailR){ translate([w-bT,0,0]) cube([bT,TB,H]); translate([w,0,0]){ dt_tail(); lip_tail();
          translate([-0.5,5.25,0]) cube([0.51,3.5,DZ]); translate([-0.5,D-lipT+4.25,0]) cube([0.51,3.5,lipH]); } }   // roots: fuse the tails to the body (inside the solid, outer shape unchanged)
      }
      if(isear){
        translate([trim,D-barT,lipH]) cube([2.5,barT,10]);                       // bar end stop
        translate([trim,tm-0.01,fl-0.01]) rotate([90,0,90]) linear_extrude(3) polygon([[0,0],[55,0],[0,36]]);
      }
      if(stop) translate([W/2-1.25,D-barT,lipH]) cube([2.5,barT,10]);     // centre bar stop
      for(c=pis){
        label3(2*c);
        for(sx=[-24.5,24.5]) for(sy=[23.5,81.5]) translate([c+sx,Y0+ms+yo+sy,fl]) pad();
        for(s=[-1,1]) translate([c+s*33.5-1.1,tm,fl-0.01]) cube([2.2,D-lipT-tm,9]);
        fillet(c+28.8,7); fillet(c-35.8,7);
      }
    }
    if(sockL) sockcut(x0);
    if(sockR) translate([x1,0,0]) mirror([1,0,0]) sockcut(0);
    if(hangOn) for(x=hang) hangbore(x);
    for(l=locks) translate([l[0],0,0]) mirror([l[1]<0?1:0,0,0]) lockhole();
    if(deco) cellsB(cb,isear?4*p+hd+f/2:-1,isear?999:W+1);
    for(c=pis){
      if(fitted) fittedports(c,flip,fp); else window3(2*c);
      translate([c-28.35,Y0+yo-0.4,rz]) cube([56.7,tm-Y0-yo+1.4,(fitted?26:wT)-rz]);        // pocket for the board edge behind the frame
      if(vents) for(k=[-5.5:5.5]) hexcut(c+k*p,vZ,f,f,-hd-0.01,tm+1);
      for(sx=[-24.5,24.5]) for(sy=[23.5,81.5]) translate([c+sx,Y0+ms+yo+sy,0]){
        hull() for(e=[-ml/2,ml/2]) translate([0,e,-1]) cylinder(d=2.8,h=fl+ringH+2,$fn=32);
        hull() for(e=[-ml/2,ml/2]) translate([0,e,-1]) cylinder(d=4.8,h=3,$fn=32);                    // barb pocket: pin ends inside the floor
        hull() for(e=[-ml/2,ml/2]) translate([0,e,1.99]) cylinder(d1=4.8,d2=2.8,h=1.01,$fn=32); }
      translate([c-9,D-lipT-1,fl]) cube([18,lipT+2,5.5]);                  // microSD access through the rear lip
      for(i=[-1,0,1]) translate([c+i*14-4,40,-1]) linear_extrude(fl+2) rrect(8,35,3.9);
    }
    translate([x0-1,TB,H]) rotate([45,0,0]) translate([0,-1.4,-1.4]) cube([w+2,2.8,2.8]);
    if(isear){ earcorner(w,1);
      for(z=[6.35,38.1]) translate([8.74,-1,z]) rotate([-90,0,0]) hull() for(d=[-1.5,1.5]) translate([d,0,0]) cylinder(d=7,h=16,$fn=30); }
  }
}
module ear_lB(){ piece(0,S1,[],[B[0]],[B[0]],tailR=true,isear=true,locks=[[S1,1]]); }
module single_lB(flip=false){ piece(S1,S2,[P[0]],[B[1]],[B[0],B[1]],tailR=true,sockL=true,flip=flip); }
module mid_lB(){ piece(S2,S3,[P[1]],[B[2]],[B[1],B[2]],tailR=true,sockL=true,stop=true); }   // carries the centre raspberry
module mid_rB(){ piece(S3,W-S2,[P[2]],[],[B[2],B[3]],sockL=true,sockR=true); }                // goes in last
// generic layout: ear | mount | spacer | mount | spacer | mount | spacer | mount | ear. Mounts are identical (18p wide, Pi centred), spacers are identical (8p)
module mount3B(i=0){ a=P[i]-9*p; b=P[i]+9*p; piece(a,b,[P[i]],[],[P[i]-13*p,P[i]+13*p],sockL=true,sockR=true,locks=[[a,1],[b,-1]],hang=[P[i]],fp=FP3,yo=yo3); }
module mountB(i=0){ a=P[i]-9*p; b=P[i]+9*p; piece(a,b,[P[i]],[],[P[i]-13*p,P[i]+13*p],sockL=true,sockR=true,locks=[[a,1],[b,-1]],hang=[P[i]]); }
module spacerS(i=0){ a=P[i]+9*p; b=a+8*p; piece(a,b,[],[B[i+1]],[B[i+1]],tailL=true,tailR=true,locks=[[a,-1],[b,1]],hang=[B[i+1]]); }
module doubleB(){ mid_lB(); mid_rB(); }
module spacerB(){ difference(){ cylinder(d=6,h=G,$fn=32); translate([0,0,-1]) cylinder(d=3.5,h=G+2,$fn=32); } }   // NOT USED: test print showed the HAT headers set the 9 mm gap and the pins hold it
// snap pin, printed head down. Barb is flattened so it really closes to < 2.7 mm (Pi hole).
module pinB(){ L=fl+ringH+piT+G+hatT-3; T=1.2+L+2.8;
  difference(){
    union(){ cylinder(d=6,h=1.2,$fn=32); cylinder(d=2.4,h=1.2+L,$fn=32);
      intersection(){ translate([0,0,1.2+L]) union(){ cylinder(d1=2.4,d2=3.3,h=0.45,$fn=32);
          translate([0,0,0.45]) cylinder(d1=3.3,d2=1.8,h=2.2,$fn=32); translate([0,0,2.65]) cylinder(d=1.8,h=0.15,$fn=32); }
        translate([-3,-1,0]) cube([6,2,40]); } }
    translate([-0.4,-3,T-10.6]) cube([0.8,6,12]); } }
module pinB_asm(){ translate([0,0,fl+ringH+piT+G+hatT+1.2]) rotate([180,0,0]) pinB(); }
// Pi 4B from the official mechanical drawing; local origin = front-left PCB corner, USB towards -y, PCB bottom z=0
module pi4(sd=true){
  difference(){ cube([56,85,piT]); for(x=[3.5,52.5]) for(y=[23.5,81.5]) translate([x,y,-1]) cylinder(d=2.7,h=4,$fn=32); }
  translate([0,0,piT]){
    translate([1.7,-3.1,0]) cube([14.7,17.7,16]); translate([19.8,-3.1,0]) cube([14.7,17.7,16]);   // USB incl. flanges
    translate([38.0,-3.1,0]) cube([15.7,21.4,13.5]);                                             // Ethernet
    translate([-2.6,27.4,0]) cube([15,7.2,6]);                                                   // audio
    for(y=[45.5,59]) translate([-1.5,y-3.5,0]) cube([8,7,3]);                                    // micro HDMI
    translate([-1.3,73.8-4.4,0]) cube([7.5,8.8,3.2]);                                            // USB-C
    translate([50,27,0]) cube([5.1,51,8.5]); }                                                   // GPIO header
  translate([2,3,-1.8]) cube([52,15,1.81]);                                                     // solder joints under the ports (assumed 1.8 long)
  if(sd) translate([22,70,-1.6]) cube([12,18,1.5]);                                              // microSD, 3 mm proud (assumed)
}
// Pi 3B+ / 3B (same port layout); ports stick out 2.0 mm
module pi3(sd=true){ cube([56,85,piT]);
  translate([0,0,piT]){
    translate([2.4,-2,0]) cube([15.7,21.4,13.5]);
    for(x=[29,47]) translate([x-7.4,-2,0]) cube([14.8,17.7,16]);
    translate([-2.6,28,0]) cube([15,7,6]); translate([-1.5,45.5,0]) cube([12,15,6.5]); translate([-1.3,70.4,0]) cube([6,8,3]);
    translate([50,27,0]) cube([5.1,51,8.5]); }
  if(sd) translate([22,70,-1.6]) cube([12,18,1.5]); }
module hatB(){ translate([-0.25,20,piT+G]) difference(){ cube([56.5,65,hatT]); for(x=[3.75,52.75]) for(y=[3.5,61.5]) translate([x,y,-1]) cylinder(d=2.7,h=4,$fn=32); } }
module at3(c){ translate([0,yo3,0]) at(c) children(); }
module at(c){ translate([c-28,Y0+ms,fl+ringH+0.01]) children(); }
module shelf(){ ear_lB(); single_lB(); doubleB(); }
module tilt(a,back=0){ at(P[0]) rotate([a,0,0]) translate([0,back,0]) pi4(true); }
module mir(){ translate([W,0,0]) mirror([1,0,0]) children(); }
bl=W/2-0.3-(trim+4);   // the two halves meet in the middle (spacers have no centre stop)
module barB(){ translate([trim+4,0,0]) difference(){
  translate([0,D-barT,lipH]) rotate([90,0,90]) linear_extrude(bl) polygon([[0,0],[barT,0],[barT,barH-1.2],[barT-1.2,barH],[1.2,barH],[0,barH-1.2]]);
  translate([-1,RY,0]) rotate([90,0,90]) linear_extrude(bl+2) ridge2d(cl);
  for(i=[0:13]) translate([bl/2+(i-6.5)*15-5,D+1,lipH+10]) rotate([90,0,0]) linear_extrude(barT+2) rrect(10,9,2.5); } }
// joined rear bar: halves overlap 40 mm at the middle, split front/back, held by 4 short pins -> one beam from ear to ear
lap=20; bpP=[[-15,lipH+14],[15,lipH+14]];   // old bar joint holes, unused
module barJ(rear=false){ L=W/2+lap-(trim+4); difference(){
  translate([trim+4,D-barT,lipH]) rotate([90,0,90]) linear_extrude(L) polygon([[0,0],[barT,0],[barT,barH-1.2],[barT-1.2,barH],[1.2,barH],[0,barH-1.2]]);
  translate([trim+3,RY,0]) rotate([90,0,90]) linear_extrude(L+2) ridgeB(cl);
  for(i=[0:11]) translate([trim+14+i*15,D+1,lipH+13.5]) rotate([90,0,0]) linear_extrude(barT+2) rrect(10,6,2.5);
  translate([W/2-lap-0.2,rear?D-barT-1:RY-0.05,0]) cube([2*lap+2,barT/2+1.05,60]);
  if(hangOn) for(x=hgX) hangbore(x);
  for(q=bpP) translate([W/2+q[0],D+1,q[1]]) rotate([90,0,0]) linear_extrude(barT+2){ circle(d=lkD,$fn=24); polygon([[-lkD*0.354,lkD*0.354],[lkD*0.354,lkD*0.354],[0,lkD*0.707]]); } } }
// sliding bar joint: full-height half lap, a tongue on each tip runs into a capped pocket in the other half.
// Tongue underside is 45 deg so it prints upright without supports; a small bump clicks at the end of the slide.
sL=18; tL=7; cy=0.18; cz=0.22; lg=0.08; bh=0.42;   // half overlap, tongue length, side and height clearance, lap face gap per half, bump height
// First print (cy 0.12, cz 0.15, lg 0.05, bh 0.45) had to be forced together; loosened slightly, on purpose not more.
module prism(y0,y1,pts){ translate([0,y1,0]) rotate([90,0,0]) linear_extrude(y1-y0) polygon(pts); }
module barS(){ e=W/2+sL; m=W/2-sL; zt=34.3; zb=25.7;
  difference(){ union(){
      difference(){
        translate([trim+4,D-barT,lipH]) rotate([90,0,90]) linear_extrude(e-(trim+4)) polygon([[0,0],[barT,0],[barT,barH-1.2],[barT-1.2,barH],[1.2,barH],[0,barH-1.2]]);
        translate([m-0.2,RY-lg,0]) cube([2*sL+2,barT,60]); }
      prism(RY-1.7,RY-lg,[[e-1,zb],[e,zb],[e+tL,zb+tL],[e+tL,zt],[e-1,zt]]); }
    translate([trim+3,RY,0]) rotate([90,0,90]) linear_extrude(e+tL) ridgeB(cl);
    for(i=[0:11]) translate([trim+14+i*15,D+1,lipH+13.5]) rotate([90,0,0]) linear_extrude(barT+2) rrect(10,6,2.5);
    prism(RY+lg-cy,RY+1.7+cy,[[m+1,zb-cz],[m,zb-cz],[m-tL-0.3,zb-cz+tL+0.3],[m-tL-0.3,zt+cz],[m+1,zt+cz]]); } }
module bump(r){ intersection(){ translate([W/2,RY-lg-1+bh,26]) cylinder(r=1+r,h=7.5,$fn=48); translate([W/2-3,RY-0.5,20]) cube([6,3,20]); } }
module barL(){ barS(); bump(0); }
module barR(){ difference(){ translate([W,2*RY,0]) rotate([0,0,180]) barS(); bump(0.15); } }

module barpin(){ translate([0,0,1.35]) rotate([0,90,0]) intersection(){ union(){ cylinder(d=6,h=1.4,$fn=32); cylinder(d=2.9,h=6.8,$fn=24); translate([0,0,6.79]) cylinder(d1=2.9,d2=2,h=0.5,$fn=24); } translate([-1.35,-10,-1]) cube([2.7,20,20]); } }
module barpins(b=0){ for(q=bpP) translate([W/2+q[0],D+1.4+b,q[1]]) rotate([0,0,-90]) translate([0,0,-1.35]) barpin(); }
module hangpins(b=0){ for(x=hgX) translate([x,D+1.4+b,hgZ]) rotate([0,0,-90]) translate([0,0,-1.35]) barpin(); }
// washer for the rack bolts, on the front of the ears. 6.4 mm hole for M6 (use 5.4 for M5).
// wsD must stay below 12.7: the slot centres are 6.35 mm from the top and bottom edges of the ear.
wsB=6.4; wsD=12; wsT=2; wsC=0.4;
module washer(){ difference(){
  union(){ cylinder(d=wsD,h=wsT-wsC,$fn=96); translate([0,0,wsT-wsC-0.001]) cylinder(d1=wsD,d2=wsD-2*wsC,h=wsC,$fn=96); }
  translate([0,0,-1]) cylinder(d=wsB,h=wsT+2,$fn=64); } }
module washers(b=0){ for(x=[8.74,W-8.74]) for(z=[6.35,38.1]) translate([x,-0.01-b,z]) rotate([90,0,0]) washer(); }
module boards(){ for(c=P){ translate([c-28,Y0+ms,fl+ringH+0.01]) cube([56,85,piT]); translate([c-28.25,Y0+ms+20,fl+ringH+piT+G]) cube([56.5,65,hatT]); } }
if(part=="k") intersection(){ barL(); translate([kx,ky,kz]) barR(); }
else if(part=="mount_pi4") translate([-(P[0]-9*p),0,0]) mountB(0);
else if(part=="mount_pi3") translate([-(P[0]-9*p),0,0]) mount3B(0);
else if(part=="p3_pi") intersection(){ mount3B(0); translate([kx,ky,kz]) at3(P[0]) pi3(); }
else if(part=="p3_hat") intersection(){ mount3B(0); at3(P[0]) hatB(); }
else if(part=="p3_joint") intersection(){ union(){ ear_lB(); spacerS(0); } mount3B(0); }
else if(part=="p3_bar") intersection(){ mount3B(0); translate([0,0,0.02]) barL(); }
else if(part=="p3_board_bar") intersection(){ union(){ barL(); } at3(P[0]){ pi3(); hatB(); } }
else if(part=="p3_pins") intersection(){ union(){ mount3B(0); at3(P[0]) hatB(); } for(sx=[-24.5,24.5]) for(sy=[23.5,81.5]) translate([P[0]+sx,Y0+ms+yo3+sy,0.05]) pinB_asm(); }
else if(part=="p3_in") intersection(){ mount3B(0); at3(P[0]) translate([0,back,0]) rotate([ang,0,0]) pi3(); }
else if(part=="p4_in") intersection(){ mountB(0); at(P[0]) translate([0,back,0]) rotate([ang,0,0]) pi4(); }
else if(part=="filler") translate([-(P[0]+9*p),0,0]) spacerS(0);
else if(part=="lockpin") lockpin();
else if(part=="washer") washer();
else if(part=="g_washer") intersection(){ union(){ ear_lB(); mir() ear_lB(); } translate([0,wy,0]) washers(); }
else if(part=="g_joint") intersection(){ union(){ ear_lB(); spacerS(0); } union(){ mountB(0); mountB(1); } }
else if(part=="g_bar") intersection(){ union(){ ear_lB(); mountB(0); spacerS(0); mountB(1); spacerS(1); } translate([0,0,0.02]) barB(); }
else if(part=="g_earlock") intersection(){ union(){ ear_lB(); mountB(0); at(P[0]){ pi4(); hatB(); } } translate([S1,0,0]) lockpin_asm(); }
else if(part=="g_earlock_r") intersection(){ union(){ mir() ear_lB(); mountB(3); at(P[3]){ pi4(); hatB(); } } translate([W-S1,0,0]) mirror([1,0,0]) lockpin_asm(); }
else if(part=="g_pins4") intersection(){ union(){ ear_lB(); mountB(0); spacerS(0); mountB(1); barB(); for(i=[0,1]) at(P[i]){ pi4(); hatB(); } } union(){ translate([S1,0,0]) lockpins4(back); translate([P[0]+9*p,0,0]) mirror([1,0,0]) lockpins4(back); translate([P[1]-9*p,0,0]) lockpins4(back); } }
else if(part=="g_pins4r") intersection(){ union(){ mir() ear_lB(); mountB(3); at(P[3]){ pi4(); hatB(); } } translate([W-S1,0,0]) mirror([1,0,0]) lockpins4(back); }
else if(part=="bar_l") translate([-(trim+4),-(D-barT),-lipH]) barL();
else if(part=="bar_r") translate([-(W/2-sL-tL),-(D-barT),-lipH]) barR();
else if(part=="barpin") barpin();
else if(part=="j_bars") intersection(){ barL(); barR(); }
else if(part=="j_shelf") intersection(){ union(){ ear_lB(); mir() ear_lB(); for(i=[0:3]) mountB(i); for(i=[0:2]) spacerS(i); } translate([0,0,0.02]) union(){ barL(); barR(); } }
else if(part=="j_pins") intersection(){ union(){ barL(); barR(); for(i=[0:3]) mountB(i); for(i=[0:2]) spacerS(i); } union(){ barpins(); hangpins(); } }
else if(part=="g_last") intersection(){ mountB(3); union(){ spacerS(2); mir() ear_lB(); } }
else if(part=="g_same") difference(){ translate([P[0]-P[2],0,0]) mountB(2); mountB(0); }
else if(part=="g_pi") intersection(){ mountB(0); at(P[0]) pi4(); }
else if(part=="g_hat") intersection(){ mountB(0); at(P[0]) hatB(); }
else if(part=="g_tilt") intersection(){ mountB(0); at(P[0]) rotate([ang,0,0]) translate([0,back,0]) pi4(true); }
else if(part=="g_lock") intersection(){ union(){ mountB(0); spacerS(0); at(P[0]){ pi4(); hatB(); } } translate([P[0]+9*p,0,0]) mirror([1,0,0]) lockpin_asm(); }
else if(part=="ear_l") ear_lB();
else if(part=="ear_r") translate([-(W-S1),0,0]) mir() ear_lB();
else if(part=="single_l") translate([-S1,0,0]) single_lB();
else if(part=="single_r") translate([-(W-S2),0,0]) mir() single_lB(true);   // mirrored body, ports NOT mirrored
else if(part=="mid_l") translate([-S2,0,0]) mid_lB();
else if(part=="mid_r") translate([-S3,0,0]) mid_rB();
else if(part=="bar") translate([-(trim+4),-(D-barT),-lipH]) barB();
else if(part=="pin") pinB();
else if(part=="fit_pi") intersection(){ shelf(); for(c=[P[0],P[1],P[2]]) at(c) pi4(); }
else if(part=="fit_pi3") intersection(){ shelf(); for(c=[P[0],P[1],P[2]]) at(c) pi3(); }
else if(part=="fit_right") intersection(){ mir() single_lB(true); at(P[3]) pi4(); }
else if(part=="tilt_pi3") intersection(){ single_lB(); at(P[0]) rotate([ang,0,0]) translate([0,back,0]) pi3(); }
else if(part=="tilt_right") intersection(){ mir() single_lB(true); at(P[3]) rotate([ang,0,0]) translate([0,back,0]) pi4(); }
else if(part=="fit_hat") intersection(){ shelf(); for(c=[P[0],P[1],P[2]]) at(c) hatB(); }
else if(part=="fit_pin") intersection(){ union(){ single_lB(); at(P[0]){ pi4(); translate([0,0,0.01]) hatB(); } } for(sx=[-24.5,24.5]) for(sy=[23.5,81.5]) translate([P[0]+sx,Y0+ms+sy,0.05]) pinB_asm(); }
else if(part=="pinlow") pinB_asm();
else if(part=="fit_tilt") intersection(){ union(){ single_lB(); if(back>0) barB(); } tilt(ang,back); }
else if(part=="show"){ color([0.5,0.53,0.58]) single_lB(); at(P[0]){ color([0.15,0.5,0.25]) pi4(); color([0.2,0.35,0.75]) hatB(); }
  color("orange") for(sx=[-24.5,24.5]) for(sy=[23.5,81.5]) translate([P[0]+sx,Y0+ms+sy,0]) pinB_asm(); }
else if(part=="testplate"){
  translate([3,8,0]) ear_lB(); translate([62-S1,8,0]) single_lB();
  for(i=[0:1]) for(j=[0:1]) translate([32+i*10,122+j*10,0]) pinB(); }
else if(part=="retest"){ translate([-S1,8,0]) single_lB(); }
else if(part=="gauge") intersection(){ translate([-S1,8,0]) single_lB(); translate([27*0+S1*0+(P[0]-S1)-37,0,-1]) cube([74,43,13]); }   // low, quick test of ports + mounts
else if(part=="check1") intersection(){ ear_lB(); single_lB(); }
else if(part=="check2") intersection(){ single_lB(); doubleB(); }
else if(part=="check3") intersection(){ mid_lB(); mid_rB(); }
else if(part=="check4") intersection(){ mid_rB(); mir() single_lB(true); }
else if(part=="tilt_mid") intersection(){ mid_rB(); at(P[2]) rotate([ang,0,0]) translate([0,back,0]) pi4(true); }
else if(part=="picheck") intersection(){ union(){ ear_lB(); single_lB(); doubleB(); } boards(); }
else if(part=="barcheck") intersection(){ union(){ ear_lB(); single_lB(); doubleB(); } translate([0,0,0.02]) barB(); }
else { ear_lB(); mir() ear_lB(); for(i=[0:3]) mountB(i); for(i=[0:2]) spacerS(i); barL(); barR(); washers(); }
