// 19" 1U Raspberry Pi 4 (+PoE HAT) rack shelf v4 - all-printed, PETG
// v4 fixes from review: real dovetail (undercut, built into a thickened seam block),
// socket capped at top + tail 0..H-5 so parts drop on and hang; Pi turned (ports to front);
// body trimmed 17 mm behind the plate for the rack rails; plain screw standoffs;
// stronger bar snap with end stops; H=43.7.
part = "all"; // all|ear_l|ear_r|module|module_rib|bar_a|bar_b|bar_c|spacer|stack|postview|pair|drop|seam|plan|check|plateA|plateB
H=43.7; ear=48.26; seg=96.52; D=106; W=482.6;
tm=6; fl=4; cl=0.2;
style=1;   // 0 = plain v7; 1 = option A, reeded; 2 = option B, honeycomb
lipT=12; lipH=14; barH=22; barT=6;   // rear lip 12 thick (dovetail), bar 6 thick
pilT=8; pilW=12; TB=tm+pilT;      // seam block thickness 14
NN=3.5; HH=8; PX=5; DZ=H-5;       // dovetail neck, head, protrusion; tail height
trim=17;                          // body set back from each end for the rack rails
n0=(TB-NN)/2; n1=(TB+NN)/2; h0=(TB-HH)/2; h1=(TB+HH)/2;
ln0=(lipT-NN)/2; ln1=(lipT+NN)/2; lh0=(lipT-HH)/2; lh1=(lipT+HH)/2;
RY=D-barT/2;   // ridge centre (bar covers D-barT..D)

module dt2d(){ polygon([[0,n0],[PX,h0],[PX,h1],[0,n1]]); }
module dt_tail(){ linear_extrude(DZ) dt2d(); }
module dt_sock(){ translate([0,0,-1]) linear_extrude(DZ+1) offset(delta=cl,$fn=8) dt2d(); }
module lip2d(){ polygon([[0,ln0],[PX,lh0],[PX,lh1],[0,ln1]]); }
module lip_tail(){ translate([0,D-lipT,0]) linear_extrude(lipH) lip2d(); }
module lip_sock(){ translate([0,D-lipT,-1]) linear_extrude(lipH+1) offset(delta=cl,$fn=8) lip2d(); }

module ridge2d(o=0){ offset(delta=o) polygon([[-1,lipH],[1,lipH],[1,lipH+2.5],[1.5,lipH+3.5],[1,lipH+4.5],[1,lipH+7],[-1,lipH+7],[-1,lipH+4.5],[-1.5,lipH+3.5],[-1,lipH+2.5]]); }
module lip(w,a=0,b=0){
  translate([a,D-lipT,0]) cube([w-a-b,lipT,lipH]);
  translate([a,RY,0]) rotate([90,0,90]) linear_extrude(w-a-b) ridge2d(0);
}
// screwless Pi + PoE HAT mount:
// 4 plain pads (d6, 2 mm tall) as the Pi supports
// plus one snap post per hole: pin through Pi and HAT holes, barb snaps over the HAT PCB.
// A printed spacer tube (G mm) sits between Pi PCB top and HAT PCB bottom.
G=11;            // Pi PCB top to HAT PCB bottom (HAT spacer height)
piT=1.6; hatT=1.6;
ringH=2;
module pad(){ cylinder(d=6,h=ringH,$fn=48); }
// separate snap pin: pushed in from above (head on HAT top), through HAT hole,
// spacer tube, Pi hole, pad and floor hole (d2.8), barb snaps under the floor.
// pin() is drawn in print orientation: head on the bed, barb at the top.
module pin(){
  L=20.2;                          // head bottom to catch face
  difference(){
    union(){
      cylinder(d=6,h=1.2,$fn=32);                 // head 8..20.2
      cylinder(d=2.4,h=1.2+L,$fn=24);             // shaft
      translate([0,0,1.2+L]) cylinder(d1=2.4,d2=3.3,h=0.45,$fn=24);   // 45 deg catch
      translate([0,0,1.65+L]) cylinder(d1=3.3,d2=1.8,h=3.0,$fn=24);   // barb cone
      translate([0,0,4.65+L]) cylinder(d=1.8,h=0.2,$fn=24);
    }
    translate([-0.3,-2,15.6]) cube([0.6,4,4.65+L+0.4-15.6]);
  }
}
module pin_asm(){ translate([0,0,17.4]) rotate([180,0,0]) pin(); }   // z=0 at floor top
module spacer(){ difference(){ cylinder(d=6,h=G,$fn=24); translate([0,0,-1]) cylinder(d=3.5,h=G+2,$fn=24); } }
module fillet(x0,len){ translate([x0,tm-0.01,fl-0.01]) rotate([90,0,90]) linear_extrude(len) polygon([[0,0],[6,0],[0,6]]); }

// ---- front styling: everything sits at y<0, so plate and joints are unchanged ----
rp=ear/12; rd=1.5; bz=2.4;      // reed pitch (12 per ear, 24 per module), reed depth, frame depth
module rrect(w,h,r){ translate([r,r]) offset(r=r,$fn=48) square([w-2*r,h-2*r]); }
module reeds(x0,n){
  intersection(){
    translate([x0,0,0]) linear_extrude(H) polygon(concat([[0,0.5]],
      [for(i=[0:n*16]) [i*rp/16, -rd*pow(abs(sin(180*i/16)),0.6)]], [[n*rp,0.5]]));
    translate([x0-1,0,0]) rotate([90,0,90]) linear_extrude(n*rp+2)
      polygon([[1,0],[0,0],[-rd,rd],[-rd,H-rd],[0,H],[1,H]]);
  }
}
module slab(w,x,z,h,r,y,t=0.01){ translate([w/2-x,y+t,z]) rotate([90,0,0]) linear_extrude(t) rrect(2*x,h,r); }
module frame(w){ hull(){ slab(w,8*rp,1,40,5,0); slab(w,8*rp-bz,1+bz,40-2*bz,3.5,-bz); } }
module window(w){
  slab(w,27,6.5,21.5,1,-bz-1,tm+bz+2);
  hull(){ slab(w,27,6.5,21.5,1,-0.6); slab(w,28.8,4.7,25.1,2.5,-bz-0.01); }
}
// ---- option B: smooth face, bevelled honeycomb pockets, through hex vents over the ports ----
hp=ear/12; hr=hp*sqrt(3)/2; hd=1.8;   // cell pitch (12 per ear, 24 per module), row pitch, face depth
module hexcut(x,z,f,b,y0,y1){ // flat-to-flat f at front y0, b at back y1, points up
  translate([x,y1,z]) rotate([90,0,0]) rotate(30) cylinder(d1=b/cos(30),d2=f/cos(30),h=y1-y0,$fn=6); }
module face2(w,xl){ // smooth slab with bevelled top/bottom; left/right bevel only at a rack pad
  a=xl>0?xl:0; b=xl<0?w+xl:w;
  intersection(){
    translate([a,0,0]) rotate([90,0,90]) linear_extrude(b-a) polygon([[0.5,0],[0,0],[-hd,hd],[-hd,H-hd],[0,H],[0.5,H]]);
    linear_extrude(H) polygon([[a,0.5],[a,0],[a+(xl>0?hd:0),-hd],[b-(xl<0?hd:0),-hd],[b,0],[b,0.5]]);
  }
}
// raspberry drawn with open cells: per row, offsets from the centre in cell pitches
function berry(r)= r==5?[-2.5,-1.5,1.5,2.5] : r==4?[-2,-1,1,2] : r==3?[-0.5,0.5] : r==2?[] :
  r==1?[-1.5,-0.5,0.5,1.5] : r==0?[-2,-1,0,1,2] : r==-1?[-2.5,-1.5,-0.5,0.5,1.5,2.5] :
  r==-2?[-2,-1,0,1,2] : r==-3?[-1.5,-0.5,0.5,1.5] : r==-4?[-1,0,1] : [-0.5,0.5];
module cells(w,xl){
  // left ear stays plain; modules and right ear carry one raspberry each
  cx=xl==0?5*hp:4*hp;
  if(xl<=0) for(r=[-5:5]) for(o=berry(r)){
    x=cx+o*hp;
    thru = x-1.55>pilS-0.1 && (xl==0 || r>=-3);
    hexcut(x,H/2+r*hr,3.1,3.1,-hd-0.01, thru ? tm+1 : x<8 ? 1.6 : 5);
  }
  if(xl==0) for(k=[-5:5]) hexcut(pc(w)+k*hp,H/2+3*hr,3.1,3.1,-hd-0.01,tm+1);   // vents over the ports
}
module label2(w){ hull(){ slab(w,28,34.7,7.2,1.5,-hd+0.3); slab(w,26.7,36,4.6+0.0,1,-hd-1); } }
module window2(w){
  slab(w,27,6.5,21.5,1,-hd-1,tm+hd+2);
  hull(){ slab(w,27,6.5,21.5,1,-0.3); slab(w,28.5,5,24.5,2.5,-hd-0.01); }
}
module earcorner(w,e){ // 3 mm chamfer on outer ear corners
  x=e>0?0:w; for(z=[0,H]) translate([x,-1,z]) rotate([-90,0,0]) rotate(45) translate([-2.12,-2.12,0]) cube([4.24,4.24,tm+2]);
}

// option B layout: slimmer seam blocks, Pi shifted right, open bay with a raspberry vent on its left
pilS=style==2?8.4:pilW;  pilR=style==2?5:pilW;      // socket-side / tail-side block width
function pc(w)= style==2 ? 15.5*hp : w/2;           // Pi and port centre in a module
module shell(w, tails=false, sockets=false, ears=0, pi=true, trimL=0, trimR=0, rib=false){
  difference(){
    union(){
      cube([w,tm,H]);                                            // front plate
      if(style==1){
        if(ears==0) { reeds(0,24); frame(w); }
        else reeds(ears>0?4*rp:0,8);
      }
      if(style==2) { face2(w,ears*4*rp); if(ears==0) label2(2*pc(w)); }
      translate([trimL,0,0]) cube([w-trimL-trimR,D,fl]);         // floor (trimmed)
      lip(w,trimL,trimR);                                        // rear lip + snap ridge
      if(tails)   translate([w-pilR,tm,0]) cube([pilR,pilT,H]);  // right seam block
      if(sockets) cube([pilS,tm+pilT,H]);                        // left seam block
      if(tails)   translate([w,0,0]) dt_tail();
      if(tails)   translate([w,0,0]) lip_tail();
      if(rib)     translate([w/2-1.25,D-barT,lipH]) cube([2.5,barT,10]);   // bar end stop
      if(ears!=0){                                               // outer end stop on the ear lip
        if(ears>0) translate([trim,D-barT,lipH]) cube([2.5,barT,10]);
        else       translate([w-trim-2.5,D-barT,lipH]) cube([2.5,barT,10]);
      }
      if(pi){
        for(sx=[-24.5,24.5]) for(sy=[23.5,81.5]) translate([pc(w)+sx,tm+1+sy,fl]) pad();
        for(x=style==2?[32.4,w-3.9]:[pilW+6,w-pilW-6]) translate([x-1.25,tm,fl-0.01]) cube([style==2?2.2:2.5,D-lipT-tm,9]);  // ribs
        if(style==2) fillet(pc(w)+28.8,w-pc(w)-28.8); else { fillet(0,w/2-27); fillet(w/2+27,w/2-27); }
      } else {
        translate([style==2 ? (ears>0?trim:w-trim-3) : w/2-1.5,tm-0.01,fl-0.01]) rotate([90,0,90]) linear_extrude(3) polygon([[0,0],[55,0],[0,36]]); // gusset
        fillet(trimL,w-trimL-trimR);
      }
    }
    if(sockets) dt_sock();
    if(sockets) lip_sock();
    if(pi){ for(sx=[-24.5,24.5]) for(sy=[23.5,81.5]) translate([pc(w)+sx,tm+1+sy,-1]) cylinder(d=2.8,h=fl+ringH+2,$fn=24);  // pin holes
      if(style==1) window(w); else if(style==2) window2(2*pc(w)); else translate([w/2-27,-1,6.5]) cube([54,tm+2,21.5]);   // port window z 6.5..28 (clears connectors on PCB top 7.6)
      for(i=[-1,0,1]) translate([pc(w)+i*14-4,40,-1]) if(style>=1) linear_extrude(fl+2) rrect(8,35,3.9); else cube([8,35,fl+2]); }
    if(style==2) cells(w,ears*4*rp);
    if(style>=1){
      if(ears!=0) earcorner(w,ears);
      if(tails||sockets) translate([-1,TB,H]) rotate([45,0,0]) translate([0,-1.4,-1.4]) cube([w+2,2.8,2.8]);  // seam block top edge
    }
    if(ears!=0) for(z=[6.35,38.1]) translate([ears>0?8.74:w-8.74,-1,z]) rotate([-90,0,0]) hull(){
        translate([-1.5,0,0]) cylinder(d=7,h=16,$fn=30); translate([1.5,0,0]) cylinder(d=7,h=16,$fn=30); }
  }
}
module bar(len){
  difference(){
    if(style>=1) translate([0,D-barT,lipH]) rotate([90,0,90]) linear_extrude(len) polygon([[0,0],[barT,0],[barT,barH-1.2],[barT-1.2,barH],[1.2,barH],[0,barH-1.2]]);
    else translate([0,D-barT,lipH]) cube([len,barT,barH]);
    translate([-1,RY,0]) rotate([90,0,90]) linear_extrude(len+2) ridge2d(cl);
    if(style==2){ n=floor((len-10)/15); for(i=[0:n-1]) translate([len/2+(i-(n-1)/2)*15-5,D+1,lipH+10]) rotate([90,0,0]) linear_extrude(barT+2) rrect(10,9,2.5); }  // exhaust slots
  }
}
module mountdemo(){
  pad();
  pin_asm();
  translate([0,0,ringH+piT]) spacer();
  color([0.2,0.65,0.3,0.4]) difference(){ translate([-12,-12,ringH]) cube([24,24,piT]); translate([0,0,ringH-1]) cylinder(d=2.8,h=piT+2,$fn=24); }
  color([0.25,0.45,0.85,0.4]) difference(){ translate([-12,-12,ringH+piT+G]) cube([24,24,hatT]); translate([0,0,ringH+piT+G-1]) cylinder(d=2.8,h=hatT+2,$fn=24); }
}
module stackobj(){
  mod(false);
  for(sx=[-24.5,24.5]) for(sy=[23.5,81.5]) translate([pc(seg)+sx,tm+1+sy,fl]) pin_asm();
  translate([pc(seg)-28,tm+1,fl+ringH]) color([0.2,0.65,0.3,0.35]) cube([56,85,piT]);
  translate([pc(seg)-28.25,tm+1+20,fl+ringH+piT+G]) color([0.25,0.45,0.85,0.35]) cube([56.5,65,hatT]);
}
module ear_l(){ shell(ear,tails=true,ears=1,pi=false,trimL=trim); }
module ear_r(){ shell(ear,sockets=true,ears=-1,pi=false,trimR=trim); }
module mod(rib=false){ shell(seg,tails=true,sockets=true,pi=true,rib=rib); }
xA=ear+1.5*seg; xB=ear+3.5*seg;
module bars(){
  translate([trim+4,D-lipT*0,0]) { }
  translate([trim+4,0,0]) bar(xA-2-(trim+4));
  translate([xA+2,0,0]) bar(xB-2-(xA+2));
  translate([xB+2,0,0]) bar(W-trim-4-(xB+2));
}
if(part=="ear_l") ear_l();
else if(part=="ear_r") ear_r();
else if(part=="module") mod(false);
else if(part=="module_rib") mod(true);
else if(part=="spacer") spacer();
else if(part=="pin") pin();
else if(part=="x") { }
else if(part=="stack") stackobj();
else if(part=="postview") intersection(){ stackobj(); translate([10,16,-1]) cube([30,30,30]); }
else if(part=="mountdemo") mountdemo();
else if(part=="testplate"){ translate([3,8,0]) ear_l(); translate([62,8,0]) mod(false); for(i=[0:1]) for(j=[0:1]) translate([8+i*10,122+j*10,0]) spacer(); for(i=[0:1]) for(j=[0:1]) translate([32+i*10,122+j*10,0]) pin(); }
else if(part=="bar_a") bar(xA-2-(trim+4));
else if(part=="bar_b") bar(xB-2-(xA+2));
else if(part=="bar_c") bar(W-trim-4-(xB+2));
else if(part=="pair") { ear_l(); translate([ear,0,0]) mod(); }
else if(part=="drop") { ear_l(); translate([ear,0,30]) mod(); }
else if(part=="seam") intersection(){ difference(){ union(){ ear_l(); translate([ear,0,0]) mod(); } translate([0,-1,-1]) cube([600,7.5,H+2]); } translate([ear-25,7.5,-1]) cube([50,26,H+2]); }
else if(part=="plateA"){
  translate([3,3,0]) mod(false);
  translate([109.5,3,0]) mod(true);
  translate([3,115,0]) ear_l();
  translate([61.3,115,0]) ear_r();
  translate([3,226-100,0]) bar(xA-2-(trim+4));
  translate([178,226-100,0]) bar(W-trim-4-(xB+2));
  translate([3,238-100,0]) bar(xB-2-(xA+2));
}
else if(part=="plateB"){
  translate([3,3,0]) mod(false);
  translate([109.5,3,0]) mod(true);
  for(i=[0:3]) for(j=[0:3]) translate([6+i*10,118+j*10,0]) spacer();
  for(i=[0:3]) for(j=[0:3]) translate([52+i*10,118+j*10,0]) pin();
}
else if(part=="plan"){ color("orange") intersection(){ ear_l(); translate([0,0,12]) cube([400,200,3]); } translate([ear,0,0]) color("steelblue") intersection(){ mod(); translate([-ear,0,12]) cube([400,200,3]); } }
else if(part=="behind0") { difference(){ mod(false); translate([-50,-20,-5]) cube([300,20,100]); } }
else if(part=="picheck") intersection(){ union(){ mod(false); translate([seg,0,0]) mod(false); translate([-seg,0,0]) mod(false); }
  union(){ translate([pc(seg)-28,tm+1,fl+ringH+0.01]) cube([56,85,piT]); translate([pc(seg)-28.25,tm+21,fl+ringH+piT+G]) cube([56.5,65,hatT]); } }
else if(part=="check") intersection(){ ear_l(); translate([ear,0,0]) mod(); }
else { ear_l(); for(i=[0:3]) translate([ear+i*seg,0,0]) mod(i==1||i==3); translate([ear+4*seg,0,0]) ear_r(); bars(); }
