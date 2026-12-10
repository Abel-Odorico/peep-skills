# ritmo-de-gest-o-enxuto

Cadência de gestão enxuta para um time pequeno: pulse diário, planejamento de segunda, revisão de sexta e uma regra de pronto (entregue + como foi validado).

- Plugin: plugins/gestao-enxuta
- Visibilidade: pública. Conteúdo genérico, sem nomes de clientes, pessoas, e-mails, links internos ou credenciais.
- Versão: 1.0.0 (a do plugin; o SKILL.md não tem campo de versão).
- Origem: skill criada por Abel Odorico (https://github.com/Abel-Odorico) e migrada em 09/12/2026 para o peep-skills, com o texto do SKILL.md preservado sem edição.

## Como usar em qualquer ambiente

- Claude Code: `claude plugin marketplace add Abel-Odorico/peep-skills` e depois `claude plugin install gestao-enxuta@peep-skills`. No Claude.ai, compacte a pasta da skill e envie em Configurações, Skills.
- Codex: o catálogo `.agents/plugins/marketplace.json` lista o plugin, ou rode `python3 scripts/install-local-skills.py --plugin gestao-enxuta`.
- ChatGPT: num Projeto, cole o SKILL.md nas instruções.
- Antigravity e outros agentes: aponte o agente para o SKILL.md (por exemplo no AGENTS.md ou nas regras do workspace).

## Dependências

- Outras skills: nenhuma. Scripts e assets: nenhum.
- Usa o gerenciador de tarefas do próprio workspace (por exemplo Notion ou outro board). Nenhuma credencial é necessária ou guardada aqui.
