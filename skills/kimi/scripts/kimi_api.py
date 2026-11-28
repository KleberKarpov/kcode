#!/usr/bin/env python3
"""
Chamada headless à API Kimi (Moonshot AI).

Uso:
  kimi_api.py "prompt"                     # modelo padrão (kimi-k3)
  kimi_api.py "prompt" -m kimi-k2.7-code
  kimi_api.py -f arquivo.txt -m kimi-k3    # lê prompt de arquivo
  kimi_api.py -                            # lê prompt do stdin
  kimi_api.py "prompt" --json              # saída bruta JSON (choices completos)

Configuração da chave (ordem de precedência):
  1. --api-key <key>
  2. $KIMI_API_KEY
  3. $MOONSHOT_API_KEY
  4. ~/.config/kimi/api_key
  5. api_key = "..." dentro de ~/.kimi-code/config.toml

Variáveis de ambiente:
  KIMI_BASE_URL   (padrão: https://api.moonshot.ai/v1)
  KIMI_MODEL      (padrão: kimi-k3)
  KIMI_TIMEOUT    (padrão: 300 segundos)
"""

import argparse
import json
import os
import pathlib
import re
import sys
import urllib.error
import urllib.request

DEFAULT_BASE_URL = "https://api.moonshot.ai/v1"
DEFAULT_MODEL = "kimi-k3"
DEFAULT_SYSTEM = "Você é um engenheiro de software sênior. Responda em português do Brasil, de forma direta e técnica."

KEY_FILES = (
    "~/.config/kimi/api_key",
    "~/.kimi-code/api_key",
)
CONFIG_TOML = "~/.kimi-code/config.toml"


def expand(p: str) -> pathlib.Path:
    return pathlib.Path(os.path.expanduser(p))


def resolve_api_key(explicit: str | None) -> str | None:
    if explicit:
        return explicit.strip()
    for var in ("KIMI_API_KEY", "MOONSHOT_API_KEY"):
        val = os.environ.get(var)
        if val and val.strip():
            return val.strip()
    for f in KEY_FILES:
        path = expand(f)
        try:
            if path.is_file():
                txt = path.read_text(encoding="utf-8").strip()
                if txt:
                    return txt
        except OSError:
            pass
    cfg = expand(CONFIG_TOML)
    try:
        if cfg.is_file():
            m = re.search(r'api_key\s*=\s*"([^"]+)"', cfg.read_text(encoding="utf-8"))
            if m:
                return m.group(1).strip()
    except OSError:
        pass
    return None


def read_prompt(args) -> str:
    if args.file:
        src = "-" if args.file == "-" else os.path.expanduser(args.file)
        if src == "-":
            return sys.stdin.read()
        with open(src, encoding="utf-8") as fh:
            return fh.read()
    if args.prompt is None or args.prompt == "-":
        if sys.stdin.isatty():
            sys.stderr.write("Erro: nenhum prompt fornecido. Use: kimi_api.py \"<prompt>\"\n")
            sys.exit(2)
        return sys.stdin.read()
    return args.prompt


def build_payload(args, prompt: str, model: str) -> dict:
    messages = [{"role": "system", "content": args.system}]
    messages.append({"role": "user", "content": prompt})
    payload = {
        "model": model,
        "messages": messages,
        "stream": False,
    }
    # kimi-k3 (e modelos de raciocínio) só aceita temperature=1;
    # por isso só enviamos o campo quando o usuário o define explicitamente.
    if args.temperature is not None:
        payload["temperature"] = args.temperature
    if args.max_tokens:
        payload["max_tokens"] = args.max_tokens
    return payload


def call_api(base_url: str, api_key: str, payload: dict, timeout: int) -> dict:
    url = base_url.rstrip("/") + "/chat/completions"
    data = json.dumps(payload, ensure_ascii=False).encode("utf-8")
    req = urllib.request.Request(
        url,
        data=data,
        headers={
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/json",
            "Accept": "application/json",
            "User-Agent": "kimi-skill/1.0",
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return json.loads(resp.read().decode("utf-8"))


def main() -> int:
    ap = argparse.ArgumentParser(add_help=True, description="Kimi API headless runner")
    ap.add_argument("prompt", nargs="?", help="Prompt a enviar ('-' ou ausente lê do stdin)")
    ap.add_argument("-f", "--file", help="Arquivo com o prompt ('-' = stdin)")
    ap.add_argument("-m", "--model", default=os.environ.get("KIMI_MODEL", DEFAULT_MODEL))
    ap.add_argument("--base-url", default=os.environ.get("KIMI_BASE_URL", DEFAULT_BASE_URL))
    ap.add_argument("--api-key", default=None)
    ap.add_argument("--system", default=DEFAULT_SYSTEM)
    ap.add_argument(
        "--temperature",
        type=float,
        default=float(os.environ["KIMI_TEMPERATURE"]) if os.environ.get("KIMI_TEMPERATURE") else None,
        help="Temperatura. Omitida por padrão (kimi-k3 exige 1 quando enviada).",
    )
    ap.add_argument("--max-tokens", type=int, default=None)
    ap.add_argument("--timeout", type=int, default=int(os.environ.get("KIMI_TIMEOUT", "300")))
    ap.add_argument("--json", action="store_true", help="Imprime o JSON completo da resposta")
    args = ap.parse_args()

    api_key = resolve_api_key(args.api_key)
    if not api_key:
        sys.stderr.write(
            "Erro: chave da API Kimi não encontrada.\n"
            "Defina KIMI_API_KEY no ambiente ou grave a chave em ~/.config/kimi/api_key\n"
        )
        return 3

    prompt = read_prompt(args)
    if not prompt.strip():
        sys.stderr.write("Erro: prompt vazio.\n")
        return 2

    payload = build_payload(args, prompt, args.model)

    try:
        result = call_api(args.base_url, api_key, payload, args.timeout)
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode("utf-8", "replace")
        sys.stderr.write(f"Erro HTTP {exc.code} na API Kimi ({args.base_url}):\n{detail}\n")
        return 4
    except urllib.error.URLError as exc:
        sys.stderr.write(f"Erro de rede ao chamar a API Kimi: {exc.reason}\n")
        return 5
    except TimeoutError:
        sys.stderr.write(f"Timeout de {args.timeout}s ao chamar a API Kimi.\n")
        return 6

    if args.json:
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return 0

    try:
        content = result["choices"][0]["message"]["content"]
    except (KeyError, IndexError):
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return 0

    print(content)
    return 0


if __name__ == "__main__":
    sys.exit(main())
