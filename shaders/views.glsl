void setView(int scene,int view,out vec3 e,out vec3 target) {
    const vec3 eyes[3]=vec3[3](vec3(2.4,2.1,7.8),vec3(-3.1,1.5,7.2),vec3(.6,.98,7.4));
    e=eyes[view]; target=vec3(0,.44,-1.0);
#ifdef FIGURE_SCENES
    if(scene>=5){
        const vec3 bayEyes[3]=vec3[3](vec3(1.48,1.42,6.93),vec3(-2.95,1.72,6.78),vec3(.18,.62,6.84));
        e=bayEyes[view]; target=vec3(.03,.44,-.90);
        if(scene==6)target.x+=.39;
    }
#endif
    if(scene==2) { e.x+=1.4; target.x+=.8; }
    if(scene==3) { e.y+=.9; target.y+=.25; }
}
