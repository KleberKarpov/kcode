---
name: karpovdev
description: Arquitetura completa de engenharia de software orientada a especificacoes (SDD - Spec-Driven Development) e orquestracao multi-agente com integracao obrigatoria aos recursos da skill/framework Reversa (github.com/sandeco/reversa). Suporta modos explicitos karpovdev-green (execucao do zero / Greenfield) e karpovdev-brown (reengenharia de aplicacao ja desenvolvida / Brownfield), definicao de time de agentes (CTO, Dev Senior, Dev Junior, QA), specs ancoradas, go-to-market automatizado, estimativa de precificacao e deploy/build via SSH com os dados da skill agenciavw. Use quando o usuario pedir para estruturar um projeto, acionar karpovdev, karpovdev-green ou karpovdev-brown, gerar specs/arquitetura antes de codar, fazer engenharia reversa com o Reversa ou montar um time de agentes de desenvolvimento.
metadata:
  author: Kleber Karpov / Agencia VW
  version: "1.0.0"
  methodology: SDD + Reversa + Multi-Agent
---

# KarpovDev - Metodologia de Arquitetura e Desenvolvimento Orientado a Especificacoes

Metodologia unificada de Engenharia de Software com Agentes Inteligentes (*Agentic Coding & Spec-Driven Development - SDD*) acoplada obrigatoriamente aos recursos do framework **Reversa** (`github.com/sandeco/reversa` / skills `/reversa*`) e combinada com orquestracao multi-agente enxuta, testes automatizados, seguranca de credenciais, pipeline opcional de criativos/go-to-market e padrao de build/deploy SSH herdado da skill `@agenciavw`.

---

## Modos de Acionamento Direto

O usuario pode acionar diretamente o modo de execucao desejado no prompt:

- **`karpovdev-green` (Modo Greenfield - Execucao do Zero):** Ativa o fluxo de criacao de software completamente do zero, iniciando pelo brainstorm guiado, levantamento de requisitos, geracao de especificacoes ancoradas em `specs/` e acionamento do fluxo forward/coding do Reversa (`/reversa-new`, `/reversa-forward`) antes de escrever codigo.
- **`karpovdev-brown` (Modo Brownfield - Reengenharia de Aplicacao Existente):** Ativa o fluxo de engenharia reversa sobre um codigo ou repositorio ja desenvolvido, utilizando os recursos de extracao do Reversa (`/reversa`, `_reversa_sdd/`) para mapear a arquitetura atual, documentar regras de negocio, identificar debitos tecnicos e estabilizar a base antes de refatorar ou adicionar novas funcionalidades.
- **`karpovdev` (Modo Padrao / Auto-Deteccao):** Diagnostica o contexto fornecido pelo usuario (repositorio vazio/novo vs. codigo existente) e seleciona automaticamente entre o fluxo `karpovdev-green` ou `karpovdev-brown`.

---

## Quando Usar

- Ao iniciar qualquer projeto de software, SaaS, plugin, automacao ou aplicacao do zero (`karpovdev-green`).
- Ao assumir um projeto existente criado por tentativa e erro (*vibe coding*) para extrair sua arquitetura, documentar regras de negocio e eliminar debito tecnico (`karpovdev-brown`).
- Ao estruturar uma pasta de especificacoes (`specs/`), backlog tecnico e divisao de tarefas entre agentes especializados.
- Ao precisar auditar impactos entre modulos, corrigir bugs com rastreabilidade (`Reversa Debugger` / `/reversa-debugger`) ou estimar precificacao comercial de um software (`Reversa Pricing` / `/reversa-pricing`).
- Ao executar build, validacao de seguranca e deploy SSH na infraestrutura da Agencia VW (`@agenciavw`).

---

## Integracao Obrigatoria com os Recursos do Reversa

Em ambos os modos (`karpovdev-green` e `karpovdev-brown`), a execucao deve incorporar obrigatoriamente os pilares e recursos do **Reversa** (`github.com/sandeco/reversa` / skills `/reversa*`):

1. **Extracao da Alma do Software (`karpovdev-brown` / `/reversa`):** Uso obrigatorio da analise reversa para varrer o codigo existente, reconstruir a arquitetura, identificar regras de negocio implicitas e gerar a documentacao SDD sem precisar descartar o sistema atual.
2. **Brainstorm Guiado e Forward Coding (`karpovdev-green` / `/reversa-brainstorm`, `/reversa-new`, `/reversa-forward`):** Uso obrigatorio da entrevista estruturada de levantamento de requisitos e regras de negocio para gerar as especificacoes-ancora antes de acionar os agentes de codificacao (`forward -> coding`).
3. **Reversa Debugger (Depuracao Rastreavel / `/reversa-debugger`):** Toda correcao de bug ou refatoracao deve consultar as especificacoes e mapear a rastreabilidade `SPEC <-> CODE <-> TEST <-> BUG` entre modulos dependentes antes de editar arquivos, evitando que o conserto de um modulo quebre outro.
4. **Agentes de Precificacao do Reversa (`/reversa-pricing`):** Quando o escopo envolver comercializacao, aplicar a analise funcional das specs cruzada com mercado-alvo, regiao geografica e modelo de receita (assinatura, licenca unica ou uso) para calcular o valor do software.

---

## Principios Fundamentais

1. **Codigo que funciona nao e codigo correto:** Software exige especificacoes, regras de negocio explicitas, criterios de aceitacao, arquitetura documentada e testes antes da geracao massiva de codigo.
2. **Spec como Ancora (SDD):** Nunca dependa apenas do historico do chat. Toda decisao arquitetural, regra de negocio e restricao tecnica deve residir em arquivos Markdown estruturados que servem como fonte unica da verdade para humanos e agentes.
3. **Zero Mockups e Zero Redundancia:** Todo codigo deve ser baseado em dados reais, integracoes explicitas e arquitetura enxuta, sem fallbacks ficticios ou duplicacao de logica/clientes.
4. **Rastreabilidade de Impacto:** Nenhuma alteracao ou correcao deve ser feita isoladamente sem mapear quais outros modulos, bancos de dados ou fluxos dependem daquele componente.

---

## Fluxo de Trabalho (Passo a Passo)

### Fase 1: Roteamento de Modo (`karpovdev-green` vs. `karpovdev-brown`)

- **Se acionado `karpovdev-green` (ou projeto novo):**
  1. Acione o protocolo de entrevista/brainstorm do Reversa (`/reversa-brainstorm` / `/reversa-new`) com o usuario.
  2. Levante: objetivo central, publico-alvo e dores, regras de negocio criticas, restricoes tecnicas, stack preferencial (ex: self-hosted, Docker, SQLite/PostgreSQL, frameworks enxutos) e criterios de aceitacao.
  3. **Bloqueie a geracao de codigo** ate que os documentos em `specs/` sejam gerados e validados.
- **Se acionado `karpovdev-brown` (ou projeto existente):**
  1. Acione o protocolo de engenharia reversa do Reversa (`/reversa`) sobre a pasta/repositorio existente.
  2. Inspecione estrutura de diretorios, dependencias, rotas, esquemas de banco e logica de negocio.
  3. Reconstrua a documentacao completa em `specs/` refletindo o estado real do sistema, apontando debitos tecnicos e pontos de fragilidade antes de propor qualquer alteracao.

### Fase 2: Geracao da Estrutura de Especificacoes (`specs/`)

Gere ou reconstrua a estrutura documental completa do projeto:

- `specs/01-visao-e-negocio.md`: Problema, proposta de valor, personas/publicos, dores mapeadas, o que o sistema faz e o que explicitamente **NAO** faz (escopo negativo).
- `specs/02-regras-de-negocio.md`: Regras inviolaveis, calculos, validacoes, fluxos de estado, permissoes e tratamento de excecoes.
- `specs/03-arquitetura-e-stack.md`: Stack tecnologica, infraestrutura (VPS, Docker, banco de dados, filas, cache), variaveis de ambiente (`.env`), integracoes externas/MCPs e diagrama textual de componentes.
- `specs/04-modelo-de-dados.md`: Entidades, tabelas, relacionamentos, indices, politicas de seguranca (ex: RLS) e migracoes.
- `specs/05-criterios-aceitacao-e-testes.md`: Cenarios de teste unitario, integracao e seguranca (incluindo verificacao de vazamento de segredos/chaves no Git).
- `specs/06-backlog-e-tarefas.md`: Quebra do projeto em tarefas atomicas e rastreaveis (`T0 - Spikes e Viabilidade`, `T1 - Setup e Seguranca`, `T2 - Core`, etc.).

### Fase 3: Orquestracao Multi-Agente (Topologia de Time)

Defina e distribua responsabilidades claras para evitar alucinacao e desperdicio de contexto:

- **CTO / Arquiteto:** Le o `specs/`, valida viabilidade tecnica (spikes), define contratos de API/dados, decompoe tarefas e revisa aderencia arquitetural.
- **Dev Senior (Full-Stack):** Implementa a espinha dorsal, integracoes criticas, autenticacao, banco de dados e regras de negocio complexas seguindo rigorosamente a stack definida (fluxo Forward/Coding do Reversa).
- **Dev Junior:** Executa tarefas pequenas e bem delimitadas (CRUDs simples, validacoes pontuais, ajustes de UI/CSS, correcoes localizadas).
- **QA & Seguranca:** Valida criterios de aceitacao, escreve e roda testes automatizados, executa scripts de auditoria de segredos (garantindo que `.env` e chaves estejam fora do versionamento) e verifica regressao entre modulos.

### Fase 4: Execucao Controlada e Depuracao Rastreavel

- **Spikes Primeiro:** Antes de codar funcionalidades complexas, valide integracoes de terceiros, custos de tokens/APIs e limites tecnicos.
- **Higiene de Seguranca:** Configure `.gitignore` e scripts de verificacao (`qa/check_secrets`) antes do primeiro commit.
- **Reversa Debugger em Acao:** Ao corrigir falhas ou refatorar em `karpovdev-brown`, consulte `specs/02-regras-de-negocio.md` e `specs/03-arquitetura-e-stack.md` para mapear dependencias afetadas antes de alterar qualquer arquivo.

### Fase 5: Modulos Complementares (Sob Demanda)

Quando solicitado pelo usuario ou exigido pelo escopo:

- **Engenharia de Precificacao (Reversa Pricing):** Analise do tamanho funcional das specs, custo de infraestrutura/tokens, publico-alvo, regiao geografica e modelo de monetizacao (assinatura recorrente, licenca unica ou uso) para sugerir faixas de preco fundamentadas.
- **Pipeline de Go-To-Market (Repo-to-Campaign):** A partir do repositorio e das specs, extraia proposicoes de valor, defina angulos de mensagem (o que dizer e o que nao dizer) e estruture prompts/roteiros para criativos estaticos e videos (vertical/horizontal) com etapa de QA visual automatizado.

---

## Infraestrutura, Conexao SSH, Build e Deploy (Dados da Skill `@agenciavw`)

Sempre que a aplicacao pertencer ao ecossistema **Agencia VW / PubliqueAI** ou exigir build e deploy em producao na VPS da Agencia VW, utilize obrigatoriamente os parametros da skill `@agenciavw`:

- **Servidor de Producao:** `216.59.16.13` (AlmaLinux 8.10 / DirectAdmin / Apache HTTP/2)
- **Conexao SSH:** `ssh root@216.59.16.13`
- **Contas e Caminhos Canonicos:**
  - **Conta `avw` (`AGENCIAVW`):**
    - `www.agenciavw.com.br`: `/home/avw/domains/agenciavw.com.br/public_html`
    - `publiqueai.agenciavw.com.br`: `/home/avw/domains/agenciavw.com.br/publiqueai.agenciavw.com.br`
  - **Conta `pubai` (`PUBLIQUEAI`):**
    - Aplicacao/Backend: `/home/pubai/publiqueai` (servico systemd `publiqueai.service`)
    - Public HTML: `/home/pubai/domains/publiqueai.com/public_html` (subdominios `veiculos`, `api`, `app`)
- **Fluxo Padrao de Build e Deploy (`AGENCIAVW/deploy.sh` e `PUBLIQUEAI/deploy.sh`):**
  1. **Gate Pre-Deploy (`--suite smoke`):** Validar sintaxe/tipagem (`tsc --noEmit` / `py_compile`), build local (`npm run build` — em `AGENCIAVW`, `astro build && node scripts/package-publiqueai-portal.mjs`, garantindo `test ! -d publiqueai-portal/veiculos`) e varredura anti-vazamento de segredos.
  2. **Snapshot Remoto:** Antes de sincronizar, gerar backup no servidor (ex.: `mkdir -p /root/backups_avw && cp -a $AVW_SUBDOMAIN_HTML /root/backups_avw/backup_$(date +%Y%m%d_%H%M%S)`).
  3. **Sync Zero-Trust (`rsync`):**
     - Usar `--no-perms --chmod=Du=rwx,Dg=rx,Do=rx,Fu=rw,Fg=r,Fo=r` (garantindo `755` em diretorios e `644` em arquivos estaticos).
     - Excluir obrigatoriamente `.well-known`, `cgi-bin`, `.env`, `.env.*`, `._*`, `.DS_Store`.
     - Preservar bit executavel (`+x`) em `node_modules/.bin/*` e binarios locais (`esbuild`) quando houver `node_modules` no destino.
     - Aplicar `chown -R avw:avw` (ou `pubai:pubai`) nos diretorios sincronizados.
  4. **Validacao Pos-Deploy:** Checar HTTPS, cabecalhos de seguranca/CORS e suítes `security` + `modules` quando aplicavel.

---

## Armadilhas a Evitar

- **Gerar codigo antes de aprovar as specs (`karpovdev-green`):** Nunca pule a entrevista e a geracao dos arquivos em `specs/`.
- **Alterar codigo legado sem extrair specs (`karpovdev-brown`):** Nunca refatore ou adicione features antes de rodar a engenharia reversa e documentar as regras atuais.
- **Ignorar os recursos do Reversa:** Sempre utilize o ciclo de especificacao, rastreabilidade de debug e precificacao do Reversa conforme o escopo do projeto.
- **Deixar credenciais expostas:** Sempre exija isolamento de chaves em `.env`, exclusao no `rsync` e validacao automatizada antes de commits.
- **Deploy sem gate ou com permissoes quebradas:** Nunca sobrescreva `.env` remoto, nunca apague `.well-known`, e sempre garanta permissoes `755`/`644` (evitando `HTTP 403 AH00132`).
