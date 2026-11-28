---
name: karpovmarket-crise
description: Subskill de Gestao de Crise e Protecao Reputacional da familia KarpovMarket. Pode ser acionada isoladamente para estruturar matriz de risco e severidade (Niveis 1 a 4), protocolo de resposta rapida (1h/6h/24h), sala de guerra, holding statements, Q&A de crise, moderacao de redes sociais, comunicacao com imprensa/clientes/reguladores (LGPD/ANPD) e plano de recuperacao pos-crise. Use quando o usuario acionar karpovmarket-crise ou precisar prevenir ou gerenciar incidentes reputacionais, tecnicos, juridicos ou de comunicacao.
metadata:
  author: Kleber Karpov / Agencia VW
  version: "1.0.0"
  framework: karpovmarket
  role: crisis-management-lead
---

# KarpovMarket-CRISE - Gestao de Crise e Protecao Reputacional

Subskill especializada da familia **KarpovMarket**, acionavel de forma isolada em situacoes preventivas (playbook) ou reativas (incidente em curso), focada em conter danos reputacionais, operacionais e juridicos com velocidade, transparencia factual e governanca.

---

## Quando Usar

- Ao acionar explicitamente `karpovmarket-crise`.
- **Modo Preventivo:** Antes do lancamento de um produto/campanha para mapear riscos e deixar *holding statements* e fluxos de escalonamento prontos.
- **Modo Reativo (Incidente Ativo):** Diante de queda de sistema, falha critica, vazamento/suspeita de incidente de dados (LGPD), reclamacao viralizada, ataque coordenado, crise com parceiro/fornecedor ou questionamento de imprensa/regulador.

---

## Fluxo de Trabalho (Passo a Passo)

### Etapa 1: Triagem e Matriz de Severidade (Niveis 1 a 4)
Classifique o incidente antes de emitir qualquer nota publica:
- **Nivel 1 (Baixo / Pontual):** Reclamacao isolada ou bug menor sem impacto amplo -> Resposta direta no canal de atendimento/DM com SLA definido.
- **Nivel 2 (Moderado / Setorial):** Falha temporaria de servico, atraso ou critica recorrente em nicho -> Nota de status tecnica, alinhamento de suporte e monitoramento ativo.
- **Nivel 3 (Alto / Reputacional Amplo):** Viralizacao negativa, falha critica afetando multiplos clientes ou cobertura negativa em midia -> Ativacao de Sala de Guerra, *Holding Statement* e porta-voz unico.
- **Nivel 4 (Critico / Regulatorio ou Seguranca):** Incidente de seguranca/LGPD com dados pessoais, risco juridico grave ou paralisacao total -> Protocolo juridico + tecnico + comunicacao simultaneo (avaliacao de notificacao formal a titulares/ANPD nos prazos legais).

### Etapa 2: Protocolo de Sala de Guerra e SLA (`1h / 6h / 24h`)
Defina papeis sem sobreposicao:
- **Comandante de Crise:** Centraliza decisoes e aprova comunicados.
- **Lider Tecnico / Produto:** Apura fatos raiz (sem achismos), estima ETA e aplica mitigacao.
- **Porta-Voz Unico:** Unica voz autorizada para imprensa/videos oficiais.
- **Juridico / Compliance (LGPD):** Valida limites legais (evitar admissao prematura de culpa ou omissao de obrigacoes).
- **Atendimento / Social Media:** Executa scripts aprovados e registra sentimento/volume.

**Linha do Tempo:**
- **Ate 1h:** Apuracao factual inicial, bloqueio de campanhas pagas/agendamentos automaticos inoportunos e emissao interna de alerta.
- **Ate 6h:** Publicacao do *Holding Statement* (se Nivel 3/4), abertura de canal oficial de atualizacao e alinhamento de atendimento.
- **Ate 24h:** Atualizacao com fatos confirmados, medidas corretivas em andamento e Q&A atualizado.

### Etapa 3: Entregaveis Prontos de Comunicacao de Crise
1. **Holding Statement (Nota Inicial):**
   - Reconhecimento factual do ocorrido + empatia com impactados + acao imediata em curso + compromisso de nova atualizacao com horario definido.
   - **Proibido:** Especular culpados, minimizar a dor do usuario ou usar humor/ironia.
2. **Q&A de Crise (Perguntas Dificeis + Respostas Factuais):**
   - Perguntas duras de clientes, imprensa e parceiros com respostas curtas, verdadeiras e alinhadas ao juridico.
3. **Scripts de Moderacao (Redes Sociais / Direct / Suporte):**
   - Como responder comentarios criticos (transparencia + direcionamento para resolucao), quando ocultar/moderar (apenas spam, discurso de odio, doxxing ou links maliciosos — nunca censurar critica legitima).
4. **Comunicados Segmentados:**
   - Clientes diretamente afetados vs. base geral vs. parceiros/imprensa.

### Etapa 4: Plano de Recuperacao Pos-Crise
- **Post-Mortem Transparente:** O que aconteceu, causa raiz tecnica/operacional, o que ja foi corrigido e quais travas foram criadas para nao repetir.
- **Reconstrucao de Confianca:** Cronograma de retomada gradual de campanhas, monitoramento de sentimento e metricas de recuperacao (reducao de mencoes negativas, SLA de resolucao, retencao).

---

## Armadilhas a Evitar
- **Manter anuncios pagos ou posts festivos rodando durante uma crise ativa:** Pause campanhas imediatamente na primeira hora se houver incidente Nivel 3/4.
- **Silencio prolongado ou resposta defensiva/arrogante:** O vacuo de informacao e preenchido por boatos; comunique o que se sabe com certeza e quando havera nova atualizacao.
- **Apagar criticas legitimas de clientes:** Gera efeito Streisand e multiplica a crise; responda com solucao concreta.
- **Prometer prazos ou fatos nao confirmados pela engenharia/juridico:** Nunca chute uma causa raiz antes da verificacao tecnica.
