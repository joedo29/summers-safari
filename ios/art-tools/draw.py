import sys, os, gc
os.chdir(os.path.expanduser('~/.cache/cartoon'))
sys.path.insert(0, '.')
import mlx.core as mx
from prompts import P, prompt
from mflux.models.common.config import ModelConfig
from mflux.models.flux.model.flux_text_encoder.prompt_encoder import PromptEncoder
from mflux.models.flux.variants.txt2img.flux import Flux1
names = sys.argv[1].split(',') if len(sys.argv) > 1 and sys.argv[1] != 'all' else list(P)
seeds = [int(s) for s in (sys.argv[2] if len(sys.argv) > 2 else '7,8').split(',')]
path = lambda n, s: f'full/{n}_{s}.png'
todo = [n for n in names if any(not os.path.exists(path(n, s)) for s in seeds)]
if not todo: sys.exit('nothing to draw')
# MLX keeps freed memory for reuse with no useful limit, which took this script to 24 GB
mx.set_cache_limit(10**9)
flux = Flux1(model_config=ModelConfig.from_name(model_name='dhairyashil/FLUX.1-schnell-mflux-4bit', base_model='schnell'))
# read every prompt first, then drop the text encoders: drawing does not need them
for n in todo:
    mx.eval(PromptEncoder.encode_prompt(prompt=prompt(n), prompt_cache=flux.prompt_cache,
        t5_tokenizer=flux.tokenizers['t5'], clip_tokenizer=flux.tokenizers['clip'],
        t5_text_encoder=flux.t5_text_encoder, clip_text_encoder=flux.clip_text_encoder))
flux.t5_text_encoder = flux.clip_text_encoder = None
gc.collect(); mx.clear_cache()
for n in todo:
    for s in seeds:
        if os.path.exists(path(n, s)): continue
        img = flux.generate_image(seed=s, prompt=prompt(n), width=768, height=768, num_inference_steps=4)
        img.save(path=path(n, s))
    print(n, flush=True)
