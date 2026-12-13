# ADL: referência oficial (conferida em 09/12/2026)

A versão canônica da Abel Design Language (ADL) é sempre a publicada no manual oficial:

https://abel-adl-manual.abel-odorico.chatgpt.site

Versão conferida em 09/12/2026, às 22h35 (BRT): **v8.9** (Edição 01, revisão 17.11.2026, base 04.10.2026). Tokens oficiais: https://abel-adl-manual.abel-odorico.chatgpt.site/assets/adl-tokens.json

Decisão do Abel (09/12/2026, 22:22 BRT): a ADL v8.1 não é oficial. Os projetos referenciam o manual e registram a versão usada. Evitar cópias independentes da ADL.

## O plugin abel-design-language deste repositório

O plugin abel-design-language 1.0.0 é uma cópia independente e antiga da ADL. Conferência contra o oficial v8.9:

| Elemento | Manual oficial v8.9 | Plugin abel-design-language 1.0.0 |
|---|---|---|
| Fonte citada | manual oficial (site acima) | second_brain_abel/notas_abel/GPT/Manual ADL/ |
| Paleta | 9 cores fechadas: #0B1F3B, #0A4D5C, #B85C4E, #C9A961, #FAF8F5, #D4C4B0, #2D3436, #7A8B7F, #6B2E3E | navy #0B2545, teal #0F6A6A, ivory #F4EFE8, paper #FBF8F3, stone #D8D0C7, wine #6D1F2A, #FFFFFF como superfície e mais de 30 hex fora das 9 cores |
| Acento | terracota para ação; dourado para assinatura | teal como acento de link; terracota escurecida #9E4738 para ação |
| Tipografia | Manrope nos títulos, Inter no texto; nenhuma outra fonte | Manrope e Inter, mas aceita Montserrat, Playfair Display e Source Sans 3 na rota editorial |
| Raios | 4, 8 e 12 px | 8, 12 e 14 px; 2 px na rota Arquivo |
| Proporções | dois modos fechados (claro 46/24/10/10/6/4; escuro 42/15/15/14/9/5) | regra 60-30-10 |
| Profundidade | sem sombra em cards; hover sobe 4 px | sombras (--shadow-1, --shadow-2) |

Conclusão: o plugin não representa a ADL oficial. Quem usar este repositório deve seguir o manual oficial.

## Destino do plugin 1.0.0 (decisão de 09/12/2026)

Conforme a regra do Abel (fonte única no manual oficial; versões antigas como histórico identificado):

- O plugin 1.0.0 foi movido, sem alteração de conteúdo, para `historico/abel-design-language-plugin-1.0.0/plugin/` e, em 10/12/2026, deste repositório público para o privado peep-skills-private (mesmo caminho), com `LEIA-ME.md` que o identifica como cópia independente e não oficial. O histórico do git deste repositório não foi reescrito.
- No lugar, `plugins/abel-design-language` agora é só uma referência ao manual oficial v8.9 (manifestos Claude e Codex, versão 2.0.0, e a skill `skills/abel-design-language/SKILL.md`). O nome da pasta foi mantido para não quebrar as entradas dos marketplaces.
- Marketplaces `.claude-plugin/marketplace.json` e `.agents/plugins/marketplace.json`: a descrição da entrada abel-design-language passou a apontar para o manual oficial v8.9. Caminho e formato das entradas ficaram iguais.
- Catálogo (`CATALOGO-SKILLS.md` e `catalogo-skills.json`): atualizado neste PR. A linha do abel-design-language passa à versão 2.0.0, com a skill `abel-design-language`, e o texto da seção ADL aponta o plugin 1.0.0 no repositório privado peep-skills-private (`historico/abel-design-language-plugin-1.0.0/`).
- As skills antigas `abel-ai-execution`, `abel-brand-core` e `abel-design-system` saíram do plugin por decisão do Abel (10/12/2026) e ficam só no histórico do repositório privado peep-skills-private, identificadas como não oficiais.
- `check_catalog.py`: continua com os mesmos 7 erros que já existiam na main.
