---
name: karpovsecurity
description: Auditoria completa de segurança baseada em evidências reais no código-fonte, banco de dados (RLS), APIs, frontend e infraestrutura, gerando matriz de recursos auditados (Domínios A a E) e Plano de Mitigação Priorizado (P0 a P3) contra invasão, bypass de autenticação/2FA, IDOR, SSRF, XSS, CSV Formula Injection e vazamento de segredos. Use quando o usuário pedir para auditar segurança, checar riscos de invasão/burlas, gerar plano de mitigação P0-P3 ou acionar karpovsecurity.
license: MIT
compatibility: Antigravity, Kcode, Claude Code, Cursor, Codex e demais agentes compatíveis com Agent Skills.
metadata:
  author: Kleber Karpov / Agencia VW
  version: "1.0.0"
  methodology: Evidence-Based Security Audit + P0-P3 Mitigation
---

# KarpovSecurity — Auditoria de Segurança & Plano de Mitigação (P0–P3)

Skill de engenharia de segurança defensiva orientada a **evidência real no código, banco e infraestrutura** (zero ruído, zero achados hipotéticos sem caminho de ataque demonstrável). Audita sistematicamente os **5 Domínios Críticos (A a E)** e entrega um **Plano de Mitigação Priorizado (P0 a P3)** pronto para execução faseada com testes automatizados e verificação em produção.

---

## Regra de Ouro (Evidência Real, Zero Falso Positivo)

1. **Inspecione antes de classificar:** nunca afirme que um controle existe ou está vulnerável sem abrir os arquivos reais, políticas `schema.sql`/RLS, middlewares, endpoints e configurações do servidor.
2. **Cada achado deve conter:** arquivo/linha exata, vetor de ataque/burla concreto, impacto real e status objetivo:
   - `✅ Protegido` — controle implementado e verificado no código/teste;
   - `⚠️ Parcial / Revisar` — proteção existe, mas com brecha de contorno ou dependência de configuração;
   - `❌ Crítico / Alto` — falha explorável confirmada no código ou infraestrutura.
3. **Hardening destrutivo ou bloqueio de acesso exige cautela:** nunca alterar `sshd_config`, senha `root` ou regras globais de firewall remotas sem confirmação explícita, para evitar lockout do servidor; nesses casos, fornecer os comandos exatos ao operador.

---

## Modos de Acionamento

- **`karpovsecurity` (Padrão):** executa a auditoria completa nos 5 domínios (`A` a `E`) e gera a tabela de estado + Plano de Mitigação Priorizado (`P0` a `P3`).
- **`karpovsecurity p0`:** aplica as correções críticas imediatas (`P0`), escreve `tests/test_security_p0.py`, executa a suíte e valida.
- **`karpovsecurity p1`:** aplica correções de alto impacto (`P1`), escreve `tests/test_security_p1.py`, executa a suíte e valida.
- **`karpovsecurity p2`:** aplica correções estruturais (`P2`), escreve `tests/test_security_p2.py`, executa a suíte e valida.
- **`karpovsecurity p3`:** integra testes de segurança, `pip-audit`/`npm audit` e checagens de governança contínua no pipeline pré-deploy (`deploy_*.sh` / CI).

---

## Checklist de Auditoria nos 5 Domínios (A a E)

### Domínio A — Autenticação, 2FA e Gestão de Sessão
- [ ] **Exigência real de 2FA (TOTP/OTP) no backend:** verificar se o endpoint de login recusa com `HTTP 401` quando `totp_ativo=True` e o cliente omite `codigo_2fa` (jamais emitir `access_token`/`session_token` ativo com apenas flag informativa no JSON).
- [ ] **Consumo único de códigos de backup 2FA:** confirmar que códigos de recuperação utilizados são removidos/invalidados no banco na mesma transação.
- [ ] **Rotação, expiração e revogação de sessão (`/logout`):** verificar se o logout invalida o `session_token` no banco e limpa caches em memória, e se tokens possuem expiração (`TTL`).
- [ ] **Rate Limiting / Lockout em Login e 2FA:** verificar bloqueio (`HTTP 429`) após excesso de falhas consecutivas por par `(ip, identificador)` e por `ip` em endpoints de login e verificação 2FA.
- [ ] **Armazenamento de tokens no navegador:** avaliar exposição em `localStorage` frente a XSS e planejar migração para cookies `HttpOnly; Secure; SameSite=Lax`.

### Domínio B — Controle de Acesso, Isolamento Multi-Ambiente e Banco (RLS / IDOR)
- [ ] **Downloads de artefatos e rotas multi-perfil (IDOR):** verificar se *todos* os perfis/origens (ex.: Advogado **e** Credor/Usuário) exigem autenticação e validação estrita de titularidade (`user_id`, `credor_id`, `owner_email` ou `is_root`).
- [ ] **Row Level Security (RLS) no PostgreSQL/Supabase:** varrer `schema.sql` e `pg_policies` garantindo `ENABLE ROW LEVEL SECURITY` em todas as tabelas e **proibindo** `USING (true)` / `WITH CHECK (true)` sem cláusula explícita `TO service_role`.
- [ ] **Headers de simulação e privilégios administrativos:** confirmar que `X-Simulate-*` e flags `is_root` são validados exclusivamente no banco e ignorados para usuários comuns.
- [ ] **Trilha formal de auditoria admin:** verificar exigência de justificativa formal e registro em log auditável (`lgpd_audit_logs`) para operações sensíveis.
- [ ] **Eliminação de SQL dinâmico:** buscar `f"SELECT`, `f"UPDATE`, `f"DELETE`, `f"INSERT` substituindo por queries parametrizadas ou dicionário explícito de queries estáticas.

### Domínio C — Pagamentos, Antifraude, Homologação e Webhooks
- [ ] **Bloqueio de bypass Sandbox / Tarifa simbólica (R$ 0,01):** confirmar que e-mails de homologação, bins de teste ou flags de sandbox **nunca** são ativados em produção por parâmetro/e-mail não autenticado — exigir sessão autenticada (`is_root` ou titular da conta de homologação) e modo *fail-closed* (`permitir_modo_teste=False` por padrão).
- [ ] **Assinatura de Webhooks e Anti-Replay:** verificar validação em tempo constante (`hmac.compare_digest`) contra segredo de ambiente e janela temporal anti-replay (`ts`).
- [ ] **Proibição de segredo fallback hardcoded:** garantir que funções HMAC/JWT falhem fechado (`RuntimeError`) em produção se variáveis de segredo estiverem ausentes (nunca usar strings literais fixas como fallback em produção).
- [ ] **IP real em antifraude:** priorizar `CF-Connecting-IP` (quando atrás de Cloudflare) antes de `X-Forwarded-For` e `X-Real-IP`, impedindo spoofing de IP para driblar limites de velocidade.

### Domínio D — Frontend, XSS, CSP, Uploads e SSRF
- [ ] **XSS e SVG inline (`innerHTML`):** auditar usos de `innerHTML`, `outerHTML`, `insertAdjacentHTML`; nunca injetar `<svg>` externo via `innerHTML` (renderizar com `<img>` + `Blob` `image/svg+xml` isolado) e aplicar `escapeHtml()` / `textContent` nas interpolações dinâmicas.
- [ ] **Content-Security-Policy (CSP):** checar `script-src`, `object-src`, `frame-ancestors`, buscando reduzir `'unsafe-inline'` via scripts externos ou *nonces*.
- [ ] **Blindagem SSRF em captura de URLs / scraping:** validar esquema (`http`/`https`), bloquear `localhost`, `127.0.0.1`, `169.254.169.254`, `::1`, IPs literais privados/reservados e IPs resolvidos via DNS; usar `follow_redirects=False` e revalidar cada `Location` de redirecionamento `3xx` antes de seguir.
- [ ] **Uploads seguros:** usar leitura limitada (`read(MAX_BYTES + 1)`), configurar `LimitRequestBody` no servidor web/proxy e validar **magic bytes** reais do conteúdo (`%PDF-` para `.pdf`, `PK\x03\x04` para `.docx`/`.xlsx`, ausência de bytes nulos `\x00` para `.csv`/`.txt`).
- [ ] **Proteção contra CSV Formula Injection:** prefixar células iniciadas por `=`, `+`, `-`, `@`, `\t`, `\r` com `'` (preservando números negativos puros) em qualquer exportação `.csv`.

### Domínio E — Segredos, Logs (LGPD), Infraestrutura e Dependências
- [ ] **Zero segredos em querystring e logs:** verificar que chaves de API (ex.: `GEMINI_API_KEY`) são enviadas em headers (`x-goog-api-key`, `Authorization`) e nunca em `?key=...`, evitando vazamento em logs HTTP (`httpx`/`uvicorn`/`journalctl`).
- [ ] **Permissões de arquivos sensíveis:** confirmar `chmod 600` no `.env` em produção e proteção contra listagem/acesso web a `storage/` e `backups/`.
- [ ] **Hardening SSH e Borda Cloudflare:** recomendar/verificar rotação de senhas expostas, `PermitRootLogin no`, `PasswordAuthentication no`, `fail2ban` e restrição de portas `80/443` da origem aos IPs do Cloudflare / *Authenticated Origin Pulls*.
- [ ] **CORS estrito:** incluir exatamente os domínios e subdomínios/aliases oficiais em `allow_origins` / `allow_origin_regex` (sem `origin: "*"` com `allow_credentials=True`).
- [ ] **Cadeia de Suprimentos:** fixar versões exatas (`==`) em `requirements.txt` / lockfiles e rodar `pip-audit` / `npm audit` antes do deploy.

---

## Formato Obrigatório do Relatório de Auditoria

Ao executar `karpovsecurity`, apresentar:
1. **Relação dos Recursos Auditados por Domínio (A a E):** tabelas com colunas `Recurso | Estado Atual | Risco / Evidência`.
2. **Plano de Mitigação Priorizado (P0 a P3):**
   - **Fase P0 — Crítico / Imediato (24h–48h):** falhas de autenticação/2FA, IDOR, RLS aberta, bypass de pagamento, vazamento de chaves, `chmod 600 .env`, rotação de credenciais.
   - **Fase P1 — Alto Impacto (Esta Semana):** rate limiting/lockout em auth, `/logout` revogando sessão, `CF-Connecting-IP`, proteção SSRF em redirects `3xx`.
   - **Fase P2 — Médio Prazo:** CSV Formula Injection, SQL estático, validação de magic bytes + leitura limitada em uploads, isolamento XSS/SVG, `LimitRequestBody`, borda Cloudflare.
   - **Fase P3 — Governança Contínua:** inclusão das suítes `test_security_*.py` e auditoria de dependências no gate pré-deploy + rotina trimestral de revisão de RLS e rotação de chaves.

---

## Protocolo de Execução das Fases (P0 → P3)

Para cada fase solicitada pelo usuário (`karpovsecurity p0`, `p1`, `p2` ou `p3`):
1. Inspecionar os arquivos-alvo exatos antes de editar.
2. Aplicar correções cirúrgicas preservando 100% das funcionalidades e fluxos legítimos existentes.
3. Criar testes automatizados dedicados (`tests/test_security_p0.py`, `test_security_p1.py`, `test_security_p2.py`, etc.) demonstrando bloqueio do vetor de ataque e manutenção dos fluxos válidos.
4. Executar os testes unitários e a suíte de regressão/smoke do projeto.
5. Realizar o deploy controlado (quando solicitado ou parte do ciclo do projeto) e validar os endpoints e cabeçalhos ao vivo em produção.
