---
name: auto-version-on-stop
description: >
  Instala o hook Cursor de versionamento automático ao fim da sessão: quando o
  agente termina com mudanças grandes (≥5 arquivos ou ≥80 linhas), emite um
  followup pedindo git commit (sem push, sem secrets). Use quando o usuário
  pedir para instalar, criar ou ativar o hook de versionamento; auto-version;
  versionar ao final das mudanças; ou configurar stop hook de commit.
---

# Auto Version on Stop

Instala um **Cursor `stop` hook** que, ao fim de uma sessão completa com
working tree grande, pede ao agente para criar um git commit.

Não cria o commit sozinho. Emite `followup_message` para o agente executar o
protocolo de commit do repositório.

## Quando usar

- Usuário pede para instalar/ativar hook de versionamento
- Setup de projeto novo que deve versionar após mudanças grandes
- Pedido explícito de “versionar ao final” / “auto-version on stop”

## Defaults

| Parâmetro | Valor |
|-----------|-------|
| Evento | `stop` |
| Limiar | ≥5 arquivos **ou** ≥80 linhas |
| Escopo preferido | **projeto** (`.cursor/hooks.json` + `.cursor/hooks/`) |
| `loop_limit` | 2 (evita loop infinito de followups) |
| Push | nunca |
| Secrets | ignora `.env*` (exceto `.env.example`) |

Pergunte o escopo só se não estiver claro: projeto (compartilhado no repo) vs
usuário (`~/.cursor/hooks.json`). Preferir projeto.

## Instalação (faça, não descreva)

### 1. Localizar o script fonte desta skill

Copie o script bundlado:

```text
<script-dir>/scripts/auto-version-on-stop.py
```

`<script-dir>` = diretório desta skill (ao lado de `SKILL.md`).

### 2. Instalar no projeto (padrão)

1. Crie `.cursor/hooks/` se não existir.
2. Copie o script para `.cursor/hooks/auto-version-on-stop.py`.
3. Torne executável: `chmod +x .cursor/hooks/auto-version-on-stop.py`.
4. Faça merge em `.cursor/hooks.json` (não apague hooks existentes):

```json
{
  "version": 1,
  "hooks": {
    "stop": [
      {
        "command": ".cursor/hooks/auto-version-on-stop.py",
        "timeout": 30,
        "loop_limit": 2
      }
    ]
  }
}
```

Regras de merge:
- Se `hooks.json` não existir, crie com o snippet acima.
- Se existir `hooks.stop` como array, **apende** a entrada se ainda não houver
  comando contendo `auto-version-on-stop`.
- Preserve `afterFileEdit`, `sessionStart` e demais eventos.
- Mantenha `"version": 1`.

Snippet de referência: `references/hooks.snippet.json`.

### 3. Instalação global do usuário (só se pedido)

1. Copie o script para `~/.cursor/hooks/auto-version-on-stop.py` e `chmod +x`.
2. Merge em `~/.cursor/hooks.json` com comando relativo ao home do Cursor:

```json
{
  "command": "./hooks/auto-version-on-stop.py",
  "timeout": 30,
  "loop_limit": 2
}
```

Paths de user hooks rodam a partir de `~/.cursor/`.

### 4. Validar

- Confirme que o arquivo `.py` existe e é executável.
- Confirme que `hooks.json` é JSON válido e contém a entrada `stop`.
- Opcional: simule stdin JSON

```bash
printf '%s' '{"status":"completed","loop_count":0}' | .cursor/hooks/auto-version-on-stop.py
```

Com working tree pequena → `{}`. Com mudanças grandes → objeto com
`followup_message` começando por `Versionar agora:`.

## Comportamento do hook (contrato)

O script lê JSON do stdin (evento `stop`):

- Só age se `status == "completed"`.
- Só age se `loop_count < 2`.
- Só age dentro de um git repo.
- Conta arquivos via `git status --porcelain` (pula `.env*` exceto `.env.example`).
- Conta linhas via `git diff --numstat HEAD` + aproximação de untracked.
- Se `files >= 5` **ou** `lines >= 80`, emite:

```json
{
  "followup_message": "Versionar agora: há mudanças grandes não commitadas (...). Crie um git commit seguindo o protocolo do repositório (git status + diff + log; mensagem via HEREDOC; não commitar .env/secrets; não dar push). Depois confirme com git status."
}
```

Caso contrário emite `{}`.

## Quando o followup chegar

Trate a mensagem `Versionar agora:` como pedido explícito de commit:

1. `git status` / `git diff` / `git log` (estilo do repo)
2. Stage só o que for relevante (nunca `.env`/secrets)
3. Commit com HEREDOC
4. **Não** push
5. Confirme com `git status`

## Não fazer

- Não substituir `hooks.json` inteiro sem merge
- Não pedir push
- Não baixar limiares sem pedido do usuário
- Não instalar em `~/.cursor/skills-cursor/` (reservado ao Cursor)
- Não misturar com hooks de arquitetura/outros sem preservar os existentes

## Entrega

Ao terminar, diga em 2–3 linhas:
- caminho do script instalado
- se o escopo foi projeto ou usuário
- que o próximo stop com mudanças grandes pedirá commit
