// All foreground shapes use the same analytic intersections for the camera
// and the independent geometric ray in reference.frag.
void cloth(vec3 o,vec3 d,vec3 a,vec3 b,vec3 c,int id,inout Hit h){
    vec3 ab=b-a,ac=c-a,perp=cross(d,ac);
    float det=dot(ab,perp); if(abs(det)<1e-8)return;
    vec3 q=o-a,r=cross(q,ab);
    float u=dot(q,perp)/det,v=dot(d,r)/det,t=dot(ac,r)/det;
    if(min(u,v)>=0. && u+v<=1. && t>rayEps && t<h.t)
        h=Hit(t,normalize(cross(ab,ac))*sign(det),id);
}
void oval(vec3 o,vec3 d,vec3 pos,vec3 radius,int id,inout Hit h){
    vec3 a=(o-pos)/radius,b=d/radius;
    float k=dot(b,b),m=dot(a,b),disc=m*m-k*(dot(a,a)-1.);
    if(disc<0.)return;
    float t=(-m-sqrt(disc))/k;
    if(t<rayEps)t=(-m+sqrt(disc))/k;
    if(t>rayEps&&t<h.t)h=Hit(t,normalize((a+t*b)/radius),id);
}
// Truncated circular cone, including caps.
void spire(vec3 o,vec3 d,vec3 pos,float y,float r,float top,int id,inout Hit h){
    vec3 p=o-pos;
    float s=(top-r)/y,b=r+p.y*s,v=d.y*s;
    float A=dot(d.xz,d.xz)-v*v,B=dot(p.xz,d.xz)-b*v,C=dot(p.xz,p.xz)-b*b;
    float disc=B*B-A*C;
    if(disc>0. && abs(A)>1e-8){
        for(int i=0;i<2;++i){
            float t=(-B+(i==0?-1.:1.)*sqrt(disc))/A;
            vec3 q=p+t*d;
            if(t>rayEps && t<h.t && q.y>=0. && q.y<=y)
                h=Hit(t,normalize(vec3(q.x,-s*(r+q.y*s),q.z)),id);
        }
    }
    if(abs(d.y)>1e-8)for(int i=0;i<2;++i){
        float t=(float(i)*y-p.y)/d.y;
        if(t>rayEps && t<h.t && length(p.xz+t*d.xz)<(i==0?r:top))
            h=Hit(t,vec3(0,i==0?-1:1,0),id);
    }
}
void yacht(vec3 origin,vec3 ray,vec3 center,float angle,float scale,int id,inout Hit hit){
    float c=cos(angle),s=sin(angle);
    mat2 R=mat2(c,s,-s,c);
    vec3 o=(origin-center)/scale,d=ray;
    o.xz=R*o.xz;d.xz=R*d.xz;
    Hit h=miss(hit.t/scale);
    // Cut the upper section of an ellipsoid at deck level.
    oval(o,d,vec3(0,.52,0),vec3(1.95,.79,.60),id,h);
    if(h.id!=0 && o.y+d.y*h.t>.40)h=miss(hit.t/scale);
    if(abs(d.y)>1e-7){
        float t=(.4-o.y)/d.y;
        if(t>rayEps&&t<h.t&&length((o.xz+t*d.xz)/vec2(1.927,.593))<1.)
            h=Hit(t,vec3(0,1,0),id+7);
    }
    boxHit(o,d,vec3(.19,1.83,0),vec3(.022,1.45,.022),id+3,h);
    boxHit(o,d,vec3(-.66,.815,0),vec3(.85,.024,.027),id+4,h);
    // Stitched two-panel mainsail, foresail and a pennant.
    vec3 a=vec3(.14,3.10,0),b=vec3(-1.51,.86,.04),l=vec3(-.69,.86,.19),e=vec3(.14,.86,.02);
    cloth(o,d,a,b,l,id+1,h);cloth(o,d,a,l,e,id+1,h);
    cloth(o,d,vec3(.239,2.99,0),vec3(1.82,.54,0),vec3(.27,.75,.19),id+2,h);
    cloth(o,d,vec3(.18,3.26,0),vec3(-.36,3.17,.04),vec3(.18,3.08,0),id+5,h);
    boxHit(o,d,vec3(-.32,.525,0),vec3(.61,.13,.34),id+6,h);
    boxHit(o,d,vec3(-.32,.66,0),vec3(.64,.032,.37),id+8,h);
    for(int i=0;i<4;i++)boxHit(o,d,vec3(-.76+.288*i,.536,0),vec3(.093,.069,.349),id+9+i,h);
    if(h.id!=0){h.n.xz=transpose(R)*h.n.xz;h.t*=scale;hit=h;}
}
Hit harbour(vec3 o,vec3 d,float limit){
    Hit h=miss(limit);
    bool dusk=uScene==6;
    yacht(o,d,dusk?vec3(-1.48,0,-1.47):vec3(-.82,0,-.8),dusk?.04:.36,dusk?.8:1.,100,h);
    if(!dusk)yacht(o,d,vec3(3.28,0,-4.95),-.36,.68,140,h);
    if(dusk){
        for(int i=0;i<13;i++){
            float a=float(i)*2.39996;
            oval(o,d,vec3(3.55+1.93*sin(a),-.25+.20*cos(3.*a),-4.7+1.26*cos(a)),
                 vec3(1.05,.73+.22*sin(4.*a),.88),200+i,h);
        }
        oval(o,d,vec3(3.6,-.25,-4.5),vec3(2.27,1.31,1.66),214,h);
        vec3 p=vec3(3.1,0,-4.45);
        spire(o,d,p,3.56,.70,.384,300,h);
        spire(o,d,p+vec3(0,3.55,0),.15,.52,.52,301,h);
        spire(o,d,p+vec3(0,3.7,0),.50,.31,.31,302,h);
        spire(o,d,p+vec3(0,4.2,0),.33,.49,.034,303,h);
        for(int i=0;i<7;i++){
            float a=.8976*i;
            boxHit(o,d,p+vec3(.32*sin(a),3.955,.32*cos(a)),vec3(.025,.26,.025),304+i,h);
        }
        for(int i=0;i<6;i++)spire(o,d,vec3(4.0+.38*i,-.12,-4.55-.25*sin(i*2.1)),2.10+.6*sin(i*2.3),.55,.006,320+i,h);
    }
    // A row of timber piles breaks both sky and object reflections.
    float side=dusk?-1.:1.;
    boxHit(o,d,vec3(side*5.26,.39,-.91),vec3(2.51,.065,.66),350,h);
    for(int i=0;i<5;i++){
        float x=side*(2.92+.84*i);
        boxHit(o,d,vec3(x,.23,-.33),vec3(.093,.61,.104),351+4*i,h);
        boxHit(o,d,vec3(x,.23,-1.49),vec3(.093,.61,.104),353+4*i,h);
        boxHit(o,d,vec3(x,.716,-.33),vec3(.105,.068,.116),352+4*i,h);
    }
    if(!dusk)for(int i=0;i<5;i++){
        float x=-4.8-1.93*i,z=-7.6+sin(i*1.1),y=1.19+.45*cos(i*2.6);
        boxHit(o,d,vec3(x,y*.5-.09,z),vec3(.88,.5*y+.1,.82),400+10*i,h);
        boxHit(o,d,vec3(x,y+.10,z),vec3(.96,.15,.90),401+10*i,h);
        for(int j=0;j<2;j++)boxHit(o,d,vec3(x-.40+.84*j,.55*y,z+.824),vec3(.19,.21,.03),402+10*i+j,h);
        spire(o,d,vec3(x-.73,y,-8.7),2.45+.89*sin(float(i)),.54,.02,330+i,h);
    }
    return h;
}
