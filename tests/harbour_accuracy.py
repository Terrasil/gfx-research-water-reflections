"""Measure the two gallery scenes with the study's original quality metric."""
from pathlib import Path
import argparse, csv, sys
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from protocol import STUDY
from renderer import Renderer
from metrics import masks, summarize, reference_check

def main(file,width=1600):
    if width<=0 or width%16: raise ValueError("width must be positive and divisible by 16")
    height=width*9//16
    r=Renderer('auto',None,gallery=True)
    records=[]
    try:
        for name in STUDY['gallery_scenes']:
            scene=STUDY['scenes'].index(name)
            for view,label in enumerate(STUDY['views']):
                case=dict(scene=scene,view=view,size=[width,height],parameter=.14)
                r.configure(case,17)
                ref,diag,shifts=r.reference(1,17)
                region=masks(r.read('scene'),r.read('scene',1),diag)
                reference_check(ref,region,shifts,diag,scene)
                for budget in (12,48):
                    for tag in ('projective-bisect','guarded-newton','newton-resume'):
                        method=STUDY['methods'].index(tag)
                        r.draw('quality','quality',uMethod=method,uBudget=budget)
                        v=summarize(r.read('quality')[...,:3],r.read('quality',1),ref,region,diag)
                        records.append(dict(scene=name,view=label,width=width,height=height,budget=budget,method=tag,**v))
                print(name,label,flush=True)
    finally:
        r.release()
    with Path(file).open('x',encoding='utf-8',newline='') as f:
        writer=csv.DictWriter(f,fieldnames=records[0].keys())
        writer.writeheader()
        writer.writerows(records)

if __name__=='__main__':
    args=argparse.ArgumentParser(description=__doc__)
    args.add_argument('file', type=Path)
    args.add_argument('--width',type=int,default=1600)
    opts=args.parse_args()
    opts.file.parent.mkdir(parents=True,exist_ok=True)
    main(opts.file,opts.width)
