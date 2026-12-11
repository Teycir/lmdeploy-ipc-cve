#!/usr/bin/env python3
"""Build a tiny local Qwen2.5-0.5B model with random weights.

No model download is needed. Only config.json and the tokenizer are required
(see README). lmdeploy loads this exactly like a real checkpoint.
"""
import os
import sys

import torch
from transformers import AutoConfig, AutoModelForCausalLM


def main():
    model_dir = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else '.model')
    cfg = AutoConfig.from_pretrained(model_dir)
    print(f'config: {cfg.model_type}, layers={cfg.num_hidden_layers}, '
          f'hidden={cfg.hidden_size}, vocab={cfg.vocab_size}')
    model = AutoModelForCausalLM.from_config(cfg).to(torch.bfloat16)
    model.save_pretrained(model_dir, safe_serialization=True)
    print(f'saved random weights to {model_dir}')


if __name__ == '__main__':
    main()
