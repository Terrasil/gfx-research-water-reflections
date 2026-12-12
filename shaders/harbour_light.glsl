// A distant angular sky is shared by direct, reference and SSR rays.
// Only the coastal silhouette at infinity belongs to the environment.
float seaHash(vec2 q){
    vec3 p=fract(vec3(q.xyx)*vec3(.1031,.1030,.0973));
    p+=dot(p,p.yzx+33.33);
    return fract((p.x+p.y)*p.z);
}
float seaNoise(vec2 p){
    vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
    return mix(mix(seaHash(i),seaHash(i+vec2(1,0)),f.x),
               mix(seaHash(i+vec2(0,1)),seaHash(i+1.),f.x),f.y);
}
float seaCloud(vec2 p){
    return .57*seaNoise(p)+.28*seaNoise(p*2.15+5.)+.15*seaNoise(p*4.4-3.);
}
vec3 baySky(vec3 d){
    bool evening=uScene==6;
    float h=max(d.y,0.);
    vec3 s=normalize(evening?vec3(-.44,.15,-1):vec3(.39,.21,-1));
    float glow=length(d-s);
    vec3 horizon=evening?vec3(1.,.51,.27):vec3(.98,.86,.64);
    vec3 zenith=evening?vec3(.094,.14,.33):vec3(.045,.34,.64);
    vec3 col=mix(horizon,zenith,pow(smoothstep(-.05,.56,h),.50));
    vec2 uv=vec2(atan(d.x,-d.z),h);
    float strata=seaCloud(uv*vec2(4,17)+vec2(7,9));
    float cloud=smoothstep(.55,.78,strata)*smoothstep(.028,.14,h);
    col=mix(col,evening?vec3(.97,.51,.34):vec3(1.,.94,.83),cloud*.62);
    col+=vec3(1.,.62,.29)*(.51*exp(-6.*glow)+.55*exp(-21.*glow));
    col+=vec3(4.,2.8,1.8)*(1.-smoothstep(.030,.032,glow));
    for(int k=0;k<3;++k){
        float j=float(k);
        float x=uv.x*4.+23.*j;
        float ridge=.012+(.21-.055*j)*(.25+.75*seaCloud(vec2(x,7.)))-.012*j;
        ridge+=.008*seaNoise(vec2(29*x,2.))+.004*seaNoise(vec2(124*x,3.));
        ridge*=.45+.65*smoothstep(.01,.53,abs(uv.x-s.x*.92));
        vec3 rock=mix(evening?vec3(.45,.24,.31):vec3(.29,.50,.57),
                      evening?vec3(.052,.067,.135):vec3(.029,.17,.22),j*.47);
        rock=mix(rock,horizon,.27*exp(-5.*glow)+.13*smoothstep(0.,.16,ridge-h));
        col=mix(col,rock,1.-smoothstep(ridge-.001,ridge+.001,d.y));
    }
    return col;
}
vec3 bayPaint(int id,vec3 p,vec3 n){
    bool evening=uScene==6;
    vec3 ivory=vec3(.96,.85,.66), teal=vec3(.018,.15,.165), red=vec3(.88,.082,.026);
    vec3 base=vec3(.095,.045,.02);
    // IDs have separate ranges for each vessel, even at a shared waterline.
    if(id>=100 && id<200){
        int part=(id-100)%40;
        bool second=id>=140;
        if(part==0){
            base=second?red:teal;
            if(p.y<.064||p.y>.34) base=vec3(.029,.042,.065);
            if(abs(p.y-.29)<.021)base=ivory;
            float plank=fract(p.y*14.);
            base*=.8+.2*smoothstep(.0,.11,plank);
        }else if(part==1||part==2){
            base=(part==1)!=second ? ivory : red;
            float stripe=sin(9.5*p.y);
            if(part==2 && stripe>.67)base=mix(base,ivory,.82);
            float seam=fract(5.*p.y);
            base*=.89+.11*smoothstep(0.,.055,seam);
            base*=.89+.10*cos(3.2*p.x+.8*p.y);
        }else if(part==3)base=vec3(.26,.102,.034);
        else if(part==5)base=red;
        else if(part==6)base=ivory;
        else if(part>=9&&part<=12)base=vec3(.018,.051,.07);
        else base=vec3(.16,.073,.03);
    }else if(id>=200&&id<300){
        base=mix(vec3(.066,.077,.102),vec3(.28,.225,.19),clamp(n.y,0.,1.));
        base*=.75+.46*seaNoise(p.xz*4.+p.y);
        if(n.y>.67)base*=vec3(.68,1.23,.65);
    }else if(id==300){
        base=mod(floor((p.y-.35)*1.48),2.)<.5?ivory:red;
        if(p.y<1.12)base=vec3(.24,.18,.15);
        for(int i=0;i<3;i++){
            vec2 q=vec2(p.x-3.1,p.y-1.42-.77*float(i));
            if(abs(q.x)<.095&&abs(q.y)<.155&&p.z>-4.4)base=teal*.29;
        }
    }else if(id==302)return vec3(3.,1.56,.36);
    else if(id>=301&&id<320)base=vec3(.035,.058,.081);
    else if(id>=320&&id<350)base=vec3(.035,.166,.126);
    else if(id>=350&&id<400){
        base=vec3(.32,.147,.053)*(.82+.24*seaNoise(p.xz*vec2(1,17)+p.y));
        if(id%2==1)base=vec3(.12,.067,.042);
        if(p.y<.09)base*=.32;
    }else if(id>=400&&id<500){
        int part=(id-400)%10;
        base=part==0?vec3(.82,.58,.35):part==1?vec3(.32,.078,.045):teal;
        if(part==2)return evening?vec3(2.,.86,.19):vec3(.018,.075,.097);
    }
    float lambert=max(0.,dot(n,normalize(evening?vec3(-.86,.56,.45):vec3(.7,.82,.39))));
    vec3 fill=evening?vec3(.28,.26,.38):vec3(.44,.55,.72);
    vec3 key=evening?vec3(.96,.48,.21):vec3(.97,.79,.51);
    return base*(fill*(.86+.25*n.y)+key*lambert)*(.72+.28*smoothstep(.0,.3,p.y));
}
