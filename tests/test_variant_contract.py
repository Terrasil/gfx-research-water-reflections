"""Static guardrails for the Newton/secant fallback with unchanged probe cap."""
import json
from pathlib import Path
root=Path(__file__).resolve().parents[1]
config=json.loads((root/'study.json').read_text())
assert config['methods'][3]=='guarded-newton' and config['methods'][5]=='newton-secant-fallback'
shader=(root/'shaders/effect.frag').read_text()
assert 'if(uMethod==3 || uMethod==5 || resume)' in shader
assert '(uMethod==5 || (resume && a.surface.w>0.0))' in shader
assert 'for(int k=0;k<4 && refinementLeft>0;++k)' in shader
print('SSR Newton/secant contract: PASS')
