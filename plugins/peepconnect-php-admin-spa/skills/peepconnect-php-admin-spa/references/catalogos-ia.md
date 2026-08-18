# Catálogos de IA

Cadeia: OpenRouter → OpenAI → Gemini (os que tiverem chave). Primeiro que responder JSON válido ganha.

## OpenRouter

1. `GET https://openrouter.ai/api/v1/models?output_modalities=text&sort=pricing-low-to-high`
2. Grátis de texto: id `openrouter/free` ou sufixo `:free`; pular safety/embed/lyria/tts/image/video
3. Primeira opção: **Automático (gratuitos)** = `openrouter/free` (roteador oficial)
4. Grupo pago atual: `openai/gpt-5.6-sol|terra|luna` e `google/gemini-3.7-flash` / `3.6-flash` (sem `:batch` nem `-pro`)
5. Na completion: `model` escolhido + array `models` com outros `:free` (failover). Resposta traz o `model` real
6. Cache ~1h em `storage/cache/`. Se o filtro mudar, **trocar o nome do arquivo** (ex. `openrouter-models-v2.json`) — senão a lista velha fica 1h

`:free` some sem aviso. Por isso o roteador + fallbacks.

## OpenAI direto

Fallback curado (e merge com `GET /v1/models` se houver chave):

- `gpt-5.6-sol` — fronteira
- `gpt-5.6-terra` — equilíbrio (bom default de CRM)
- `gpt-5.6-luna` — rápido (Lua na UI)
- `gpt-5.6` — alias → Sol
- 5.5 / 5.4 / 5.2 / 5.1 / 5, depois 4.1 / 4o

Chat Completions da família GPT-5.x:

```json
{
  "model": "gpt-5.6-terra",
  "max_completion_tokens": 4000,
  "reasoning_effort": "none",
  "temperature": 0.2,
  "response_format": { "type": "json_object" }
}
```

`max_tokens` quebra GPT-5. `temperature` no 5.6 só com reasoning `none`. CRM de score não precisa de `medium`/`max`.

## Gemini direto

Fallback: `gemini-3.7-flash`, `3.6-flash`, `3.5-flash` / `flash-lite`, `3.1-pro-preview`. 2.5 em “Anteriores”.

`GET .../v1beta/models?key=` se houver chave. Só `generateContent`. Strip `models/` no id. `generationConfig` (nunca na raiz): `maxOutputTokens` + `responseMimeType: application/json`.

## Extração JSON

Não confiar só em `response_format`. Parse direto; se falhar, regex `\{.*\}`. Prompt pede JSON puro.
