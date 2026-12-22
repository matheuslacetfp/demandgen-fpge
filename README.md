# DemandGen FPGE — página do projeto

Página única (HTML+CSS+JS vanilla, sem framework) pra acompanhar a campanha
de marca FPGE no Google Demand Gen: painel de progresso, checklist de cenas
(41 planos × principal+reserva = 82 takes), 15 arquivos finais, regras do
briefing, ordem de trabalho e pendências de confirmação. Os dados são
compartilhados pela equipe via Supabase; sem Supabase configurado, a página
funciona em modo local (localStorage, com aviso visível na tela).

## Arquivos

- `index.html` — a página inteira (é só isso que vai pro ar).
- `supabase-setup.sql` — SQL pra criar as tabelas no Supabase.
- `README.md` — este arquivo.

## 1. Criar o projeto no Supabase

1. Entre em [supabase.com](https://supabase.com) e crie um projeto novo
   (ex.: `demandgen-fpge`). Guarde a senha do banco que ele pedir.
2. No projeto, abra **SQL Editor → New query**, cole o conteúdo inteiro de
   `supabase-setup.sql` e clique em **Run**. Ele cria 4 tabelas
   (`dg_takes`, `dg_entregas`, `dg_etapas`, `dg_pendencias`), liga o RLS,
   cria as policies e já semeia entregas/etapas/pendências. Pode rodar de
   novo sem apagar nada (idempotente).
3. Vá em **Settings → API** e copie:
   - **Project URL** (ex.: `https://abcdefgh.supabase.co`)
   - **anon public key** (a chave longa marcada como `anon` / `public`)

## 2. Colar URL + anon key na página

Abra o `index.html`, ache o bloco de configuração no topo do `<script>`
(logo depois de `<script>`, comentário "CONFIGURAÇÃO DO SUPABASE") e preencha:

```js
const SUPABASE_URL = "https://abcdefgh.supabase.co";
const SUPABASE_ANON_KEY = "eyJ...sua-anon-key...";
```

Salve. Ao abrir a página, o aviso no topo deve mostrar
"✓ Conectado ao Supabase". Se mostrar o aviso amarelo de modo local, a URL
ou a chave estão erradas/vazias, ou o SQL ainda não rodou.

## 3. Publicar no GitHub Pages

1. Crie um repositório novo no GitHub (ex.: `demandgen-fpge`).
2. Suba o `index.html` na raiz do repositório (branch `main`).
   O `supabase-setup.sql` e este README podem ir junto — não atrapalham.
3. No repositório: **Settings → Pages → Build and deployment**:
   Source = **Deploy from a branch**, Branch = `main`, pasta = `/ (root)`.
   Salve.
4. Em 1–2 minutos a página fica em
   `https://SEU-USUARIO.github.io/demandgen-fpge/`.
   É esse link que vai pra equipe.

Pra atualizar a página depois, é só subir um `index.html` novo no repo —
o Pages republica sozinho. Os dados da equipe ficam no Supabase, não no
repositório, então atualizar a página não apaga o preenchimento.

## Como os dados funcionam

- Ao abrir, a página carrega o estado das 4 tabelas via REST do Supabase.
- Cada alteração salva sozinha (com debounce de ~0,7s) via upsert, e o topo
  da página mostra o estado: salvando / salvo / erro. Se der erro, a edição
  fica guardada no navegador e a página tenta de novo — nada se perde em
  silêncio.
- Sem Supabase configurado (ou inacessível), tudo funciona igual, mas só
  naquele navegador, com aviso amarelo visível.
- O botão **Exportar CSV** baixa a checklist no mesmo formato de colunas do
  `checklist-cenas-demandgen.csv` original (separador `;`, 82 linhas:
  principal e reserva de cada plano, reserva com sufixo `-R` no ID).

## Limitações (leia antes de compartilhar o link)

- **Página pública:** no plano gratuito, o GitHub Pages publica a partir de
  repositório público — quem tiver o link vê a página. Não há dado sensível
  nela (só checklist e regras do briefing, sem nome de aluno nem vídeo),
  mas trate o link como interno.
- **Anon key é pública por design:** ela fica visível no código da página e
  isso é o funcionamento normal do Supabase. Quem protege os dados é o RLS.
- **RLS aberta para anon nesta v1:** sem login, qualquer pessoa com o link
  pode ler **e editar** o checklist. É o combinado pra uma ferramenta
  interna de equipe; se um dia entrar dado sensível, ligue autenticação
  (Supabase Auth) e restrinja as policies antes.
- **Sem edição simultânea em tempo real:** se duas pessoas editarem o mesmo
  take ao mesmo tempo, vale a última gravação. Recarregar a página mostra o
  estado mais recente do banco.
- Prazo e responsável geral da campanha seguem "a definir" no briefing —
  a página não inventa esses dados.
