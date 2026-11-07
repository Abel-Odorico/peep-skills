# Autenticação de TV e pareamento

## Modelo

| Quem | Como entra | Dados |
|---|---|---|
| Usuário logado | sessão | os dele |
| TV / sinalização | token de dispositivo no cabeçalho | os do dono do token |
| Outro serviço | `GET /api/v1/painel/tv` com Bearer (token de TV ou token de leitura) | os do dono |

Prefira **reaproveitar a tabela de tokens de API** que já existe com um escopo novo
(`painel_tv`) a criar tabela paralela: herda hash, revogação, "último uso", limite por IP.
Se o escopo for `ENUM`, a migração só acrescenta o valor no fim — idempotente, aborta se o
enum estiver diferente do esperado, roda só por CLI, e **só com autorização**.

```php
// gate de escopo, antes de qualquer rota da API
case 'painel_tv': return $metodo === 'GET' && $path === 'painel/tv';
```

Separe os tokens de TV da lista/limite dos tokens de API comuns (`escopo <> 'painel_tv'`) e dê
um limite próprio (ex.: 10 TVs por conta).

## Pareamento por código (estilo Netflix)

```text
TV (sem login)                        servidor                          celular (logado)
POST ?ajax=parear_iniciar ──────────► limite 30/h por IP
                                      código 6 letras (sem 0 O 1 I) + segredo 128 bits
                                      cache "tvpair_<COD>" = {hash(segredo), pendente} 10 min
◄──────────── {codigo, segredo, expira}
mostra código + QR (url?parear=COD)                                   abre Conectar TV
a cada 3 s: POST parear_status {codigo, segredo}                      digita código + nome
                                      ◄──────────────────────────── POST parear_confirmar (CSRF)
                                      erro de código: limite 10/15 min por usuário
                                      cria token na conta de QUEM CONFIRMOU; cache = {ok, token}
◄──────────── {status: ok, token}   (entrega 1 vez: apaga o cache)
guarda em localStorage e começa
```

- Segredo errado ou código vencido → `expirado` (e conta no limite por IP).
- QR lido por celular sem sessão → redirecionar para o login com `next=painel_tv?parear=COD`
  e abrir a janela "Conectar TV" já preenchida.
- POST para status e iniciar: código e segredo no corpo, não na URL.
- Cache em arquivo serve (fora da raiz pública ou com o diretório bloqueado no servidor web).

## Link direto (para app que só aceita endereço fixo)

`https://dominio/painel_tv#k=<token>` — o fragmento não vai ao servidor nem ao Referer. A página
lê o fragmento, guarda o token, apaga o fragmento com `history.replaceState`. Mostre o link
**uma vez** na criação, com aviso "quem tiver o link vê o painel".

## Na página

```js
var LS = 'app_painel_tv_token';
var m = /k=(tv_[a-f0-9]{48})/.exec(location.hash || '');
token = m ? m[1] : (localStorage.getItem(LS) || '');
if (m) { localStorage.setItem(LS, token); history.replaceState(null, '', location.pathname + location.search); }
// todo fetch de dados:
headers['X-TV-Token'] = token;
// 401 → localStorage.removeItem(LS); mostrar tela de código. Erro de rede → manter números antigos.
```

Logado + token guardado: use a sessão; se a sessão cair e houver token, troque para o token.

## Checklist de segurança

- [ ] HTML público sem nenhum número; `?ajax=dados` sem credencial → 401.
- [ ] Token falso → 401 e conta no limite por IP (20 em 15 min).
- [ ] Token de TV em outra rota da API → 403.
- [ ] Token não aparece no access.log (`grep` pelo meio do token).
- [ ] Revogar → 401 na próxima atualização; a TV volta ao código.
- [ ] Gestão de TVs (listar, confirmar, gerar link, revogar) só logado, POST com CSRF.
- [ ] Revenda pareando só vê os próprios números.
