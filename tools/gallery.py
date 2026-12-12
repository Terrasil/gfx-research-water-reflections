"""Export registered PNG comparisons using the actual study shaders, without timing."""
import argparse
import datetime
import json
from pathlib import Path
from protocol import STUDY, source_hash
from renderer import Renderer


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=Path("captures"))
    parser.add_argument("--width", type=int, default=1920)
    parser.add_argument("--view", choices=STUDY["views"]+["all"], default="oblique")
    parser.add_argument("--budget", type=int, choices=STUDY["budgets"], default=48)
    parser.add_argument("--flat", action="store_true")
    parser.add_argument("--backend", default="auto")
    args = parser.parse_args()
    if args.width < 160 or args.width > 7680 or args.width % 16:
        parser.error("Use a multiple of 16 between 160 and 7680")
    out = args.out / datetime.datetime.now().strftime("harbour-%Y%m%d-%H%M%S-%f")
    out.mkdir(parents=True)
    size = [args.width, args.width*9//16]
    r = Renderer(args.backend, None, gallery=True)
    try:
        log = {"renderer":r.info, "size":size, "budget":args.budget, "seed":17,
               "source":source_hash(), "frames":[]}
        for name in STUDY["gallery_scenes"]:
            scene = STUDY["scenes"].index(name)
            for view, label in enumerate(STUDY["views"]):
                if args.view not in (label,"all"):
                    continue
                case = dict(scene=scene, view=view, size=size, parameter=0 if args.flat else .14)
                r.configure(case, 17)
                for method in (None, STUDY["baseline"], STUDY["candidate"]):
                    if method is None:
                        tag = "reference"
                        _, diag, _ = r.reference(1,17)
                        if not (diag[...,2] == 4).any():
                            raise RuntimeError("Missing observable reflected geometry")
                    else:
                        tag = STUDY["methods"][method]
                        r.draw("quality","quality",uMethod=method,uBudget=args.budget)
                        r.read("quality")  # finite-data check
                    for display, suffix in enumerate(("shaded","reflection")):
                        filename = f"{name}-{label}-{tag}-{suffix}.png"
                        r.image(out / filename,display,method or 0,args.budget)
                        log["frames"].append(dict(file=filename,case=case,method=tag,display=suffix))
        (out/"frames.json").write_text(json.dumps(log,indent=2), encoding="utf-8")
        print(out.resolve())
    finally:
        r.release()


if __name__ == "__main__":
    main()
