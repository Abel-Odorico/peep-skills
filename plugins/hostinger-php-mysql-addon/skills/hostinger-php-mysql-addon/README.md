# Skill: hostinger-php-mysql-addon

Hospeda PHP/MySQL no compartilhado Hostinger: subdomínio **addon isolado**,
pasta do app fora da raiz web, MySQL com migrate/seed, `.env` no lugar certo e
teste até HTTP 200.

Não é VPS (Nginx/rsync). Não instala WordPress. Não replica o admin SPA
(`peepconnect-php-admin-spa`).

## Instalação

```bash
bash scripts/install-harnesses.sh --target /caminho/do/projeto --scope project
bash scripts/install-harnesses.sh --target "$HOME" --scope global
```

No catálogo Peep:

```bash
claude plugin install hostinger-php-mysql-addon@peep-skills
```

## Uso

> Use a skill hostinger-php-mysql-addon e hospede este PHP no subdomínio da Hostinger, com pasta do app isolada, banco preenchido e teste até a home responder 200.

## Autoria

PeepConnect [Abel Odorico] — 2026-08-18
