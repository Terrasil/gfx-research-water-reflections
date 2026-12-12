"""Optional GL check for the illustrated harbours and the original water cases."""
import sys
from pathlib import Path
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from protocol import make_plan, STUDY
from renderer import Renderer


def capture(figures):
    r = Renderer("auto", None, gallery=figures)
    old = []
    try:
        for index, name in enumerate(STUDY["scenes"]):
            extra = name in STUDY["gallery_scenes"]
            if extra and not figures:
                continue
            for view in range(len(STUDY["views"])):
                r.configure(dict(scene=index, view=view, size=[192, 108], parameter=.14), 17)
                ref, diagnostic, _ = r.reference(1, 17)
                if extra and not (diagnostic[..., 2] == 4).any():
                    raise AssertionError(f"No observable geometry in {name}, view {view}")
                r.draw("quality", "quality", uMethod=STUDY["candidate"], uBudget=48)
                candidate = r.read("quality")
                if not extra:
                    old.extend((ref, diagnostic, candidate))
    finally:
        r.release()
    return old


if __name__ == "__main__":
    paper = make_plan("paper")
    assert (len(paper["quality"]), len(paper["timing"])) == (22, 40)
    for profile in ("smoke", "quick", "paper"):
        plan = make_plan(profile)
        for case in plan["quality"] + plan["timing"]:
            assert STUDY["scenes"][case["scene"]] not in STUDY["gallery_scenes"]
    standard, viewer = capture(False), capture(True)
    assert len(standard) == len(viewer) == 5 * 3 * 3
    for a, b in zip(standard, viewer):
        np.testing.assert_allclose(a, b, atol=2e-5, rtol=2e-5)
    print("PASS: original water scenes, gallery visibility and plan isolation")
