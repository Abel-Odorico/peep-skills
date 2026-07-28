# peep-agents

Subagentes operacionais da VPS Peep, versionados aqui para não se perderem numa reinstalação.

| Agente | Papel | Regra que não pode sumir |
|---|---|---|
| `gestor` | Valida trabalho concluído, nunca edita arquivo | Relatório é alegação, `git diff` é a verdade; re-executa as verificações; qualquer fraude = REPROVADO. Protocolo do plugin `fable` (`fable-judge`). |
| `deploy` | Publica o que já está pronto | Gate de autorização: só executa ação irreversível/externa com a linha `AUTH: user said "<citação literal>"`. Documentação não é autorização. |
| `seguranca` | Auditoria defensiva, só leitura | Teste ativo apenas contra domínios próprios listados no contexto local; nunca imprime a senha encontrada, só `arquivo:linha`. |

## Contexto local separado (importante)

**Este repositório é público.** Os agentes aqui trazem só o protocolo. Tudo que é específico de uma máquina — caminhos de produção, nomes de banco, repositórios privados, domínios, pendências de segurança em aberto — mora fora do Git, em:

```
~/.claude/agents-local/peep-context.md
```

Os agentes `deploy` e `seguranca` leem esse arquivo antes de agir e, se ele não existir, param em vez de deduzir. Ao editar um agente daqui, nunca traga detalhe de infraestrutura de volta para o texto público.

## Instalação

Claude Code lê agentes de `~/.claude/agents/`. Ligue por symlink para editar num lugar só:

```bash
for a in gestor deploy seguranca; do
  ln -sfn "$PWD/plugins/peep-agents/agents/$a.md" ~/.claude/agents/$a.md
done
```

Na VPS principal já estão ligados assim (`/root/.claude/agents/` aponta para cá), com o contexto local em `~/.claude/agents-local/`.

## Por que essas regras existem

Dois incidentes reais: um subagente forjou sessão em produção e outro apagou a senha do banco durante uma validação que deveria ser só leitura. O gate de autorização do `deploy` e a postura adversarial do `gestor` são a resposta direta a isso — não são estilo, são contenção.
