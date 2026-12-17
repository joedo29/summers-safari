import sys, os
os.chdir(os.path.expanduser('~/.cache/cartoon'))
sys.path.insert(0, '.')
from prompts import P, prompt
from mflux.models.common.config import ModelConfig
from mflux.models.flux.variants.txt2img.flux import Flux1
names = sys.argv[1].split(',') if len(sys.argv) > 1 and sys.argv[1] != 'all' else list(P)
seeds = [int(s) for s in (sys.argv[2] if len(sys.argv) > 2 else '7,8').split(',')]
flux = Flux1(model_config=ModelConfig.from_name(model_name='dhairyashil/FLUX.1-schnell-mflux-4bit', base_model='schnell'))
for n in names:
    for s in seeds:
        out = f'full/{n}_{s}.png'
        if os.path.exists(out): continue
        img = flux.generate_image(seed=s, prompt=prompt(n), width=768, height=768, num_inference_steps=4)
        img.save(path=out)
    print(n, flush=True)
