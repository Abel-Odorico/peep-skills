# Extração do grafo

Script usado no gestorpeep.com (278 arquivos PHP). Roda read-only, escreve só no scratchpad. Adaptar o glob/regex se a stack não for PHP clássico (ver notas no fim).

```bash
cd <raiz-do-projeto> && S=<scratchpad>/graf && mkdir -p $S

# 1. inventário por camada — adaptar aos diretórios reais do projeto
ls -1 *.php | sort > $S/paginas_raiz.txt
ls -1 includes/*.php | sort > $S/includes.txt
ls -1 api/*.php scripts/*.php 2>/dev/null | sort > $S/api_scripts.txt

# 2. links de saída: href="algo.php"
grep -rhoE 'href=["'"'"'][^"'"'"']*\.php[^"'"'"']*' --include='*.php' . 2>/dev/null \
  | sed -E 's/href=["'"'"']//' | sed -E 's/\?.*//' | sed 's|^\./||' \
  | sort | uniq -c | sort -rn > $S/href_targets.txt

# 3. redirects Location:
grep -rhoE "Location: *[^\"']*\.php" --include='*.php' . 2>/dev/null \
  | sed -E 's/Location: *//' | sort | uniq -c | sort -rn > $S/location_targets.txt

# 4. fetch/ajax targets
grep -rhoE "(fetch|open)\(['\"\`][^'\"\`]*\.php[^'\"\`]*" --include='*.php' . 2>/dev/null \
  | sed -E "s/.*['\"\`]//" | sed -E 's/\?.*//' \
  | sort | uniq -c | sort -rn > $S/fetch_targets.txt

# 5. includes/requires
grep -rhoE "(include|require)(_once)? *\(?['\"][^'\"]+\.php" --include='*.php' . 2>/dev/null \
  | sed -E "s/.*['\"]//" | sort | uniq -c | sort -rn > $S/include_targets.txt

wc -l $S/*.txt
```

Contagem de referências de ENTRADA por página raiz (o dado mais caro, calcular uma vez e reusar nas 3 zonas):

```bash
cd <raiz-do-projeto> && S=<scratchpad>/graf && python3 - <<'EOF' > $S/inbound.txt
import os,re,collections
root='<raiz-do-projeto>'
pages=[f for f in os.listdir(root) if f.endswith('.php')]
files=[]
for d,subs,fs in os.walk(root):
    if '/.git' in d or '/vendor' in d or '/storage' in d or '/logs' in d or '/node_modules' in d:
        continue
    for f in fs:
        if f.endswith(('.php','.js','.html','.webmanifest')):
            files.append(os.path.join(d,f))
src={}
for f in files:
    try: src[f]=open(f,encoding='utf-8',errors='ignore').read()
    except: pass
inb=collections.defaultdict(set)
for p in pages:
    pat=re.compile(r'(?<![\w/\-])'+re.escape(p))
    for f,t in src.items():
        if os.path.basename(f)==p and os.path.dirname(f)==root:
            continue
        if pat.search(t):
            inb[p].add(os.path.relpath(f,root))
for p in sorted(pages,key=lambda x:len(inb[x])):
    refs=sorted(inb[p])
    print(f"{len(refs):3d}  {p:42s} {','.join(refs[:6])}{' ...' if len(refs)>6 else ''}")
EOF
head -60 $S/inbound.txt
```

Também vale rodar `crontab -l` (só leitura) se o projeto tiver cron — cron chama endpoint sem deixar rastro de `href`/`fetch` no código-fonte.

## Adaptando para outra stack

- **Node/Express**: trocar `.php` por `.js`/`.ts` nos globs; extrair rotas de `app.get/post/...('/rota', ...)` em vez de arquivo-por-URL; `require`/`import` no lugar de `include`.
- **Next.js/SvelteKit (file-based router)**: a árvore de arquivo já É o grafo de rota — inventário vem de `find app -name page.tsx` (ou `routes/`); ENTRADA vira "algum `<Link href=...>` ou `router.push` aponta pra essa rota", não presença de arquivo.
- **API pura sem UI**: zona A (páginas) não existe; tudo cai em zona B (endpoints) — cliente externo (Postman collection, doc de API, outro serviço) conta como entrada válida.
