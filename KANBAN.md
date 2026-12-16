# FORGE 4.0 - Kanban Bloco 1 (3 dias)

## BLOQUEADO / impedimentos atuais
- [ ] **BL-01 | P0** Instalar dependências: `tsc` não encontrado porque `npm install` não foi concluído no clone. Rodar `npm.cmd ci --cache "$env:TEMP\forge-npm-cache" --prefer-online` e depois `npm.cmd run build`.
- [ ] **BL-02 | P1** O comando atual `npm.cmd test` mostra 0 testes: a suíte precisa ser copiada para `tests/` e executada.
- [ ] **BL-03 | P1** Remover o arquivo temporário `main_parte_1.txt` do clone, após conferir que não é necessário.
- [ ] **BL-04 | P0** Exportar e guardar backup real antes de alterar o site; backup enviado contém sessão A ativa vazia, sem histórico nem pesos.

## A FAZER - DIA 1 | base e UX (estimativa 6-8 h)
- [ ] D1-01 (P0, 30min) `git status`; backup JSON e cópia segura; registrar baseline.
- [ ] D1-02 (P0, 45min) `npm.cmd ci`; build e testes atuais.
- [ ] D1-03 (P0, 1h) Adicionar `workoutRules.mjs` + `.d.mts` e 12 testes; `npm.cmd test`.
- [ ] D1-04 (P1, 1h) Integrar funções puras de histórico, carga e registro em `main.tsx` com tipagem, sem alterar `State`.
- [ ] D1-05 (P1, 2h) Extrair `ExerciseCard`, `WorkoutProgress` e controles de navegação; preservar treinos A/B.
- [ ] D1-06 (P1, 1h) Ajustes CSS responsivos (320, 375, 768, 1440 px).
- [ ] D1-07 (P0, 30min) Build + teste de sessão ativa; commit `refactor: prepare forge v4 workout UI`.

## A FAZER - DIA 2 | experiência (estimativa 6-8 h)
- [ ] D2-01 (P1, 1h30) `SetLogger`: carga, reps, confirmação, bloqueio de clique duplo.
- [ ] D2-02 (P1, 1h) Mostrar último log cronológico por exercício.
- [ ] D2-03 (P1, 1h) `WeightTracker`: botão Aumentei, peso decimal, preservar logs anteriores.
- [ ] D2-04 (P1, 1h30) `RestTimer`: pausa, retomada, 90s, recuperação após reload.
- [ ] D2-05 (P0, 1h) Testes de integração manuais A/B, cardio, abdominal, séries incompletas.
- [ ] D2-06 (P1, 30min) Commit `feat: improve set logging and rest timer`.

## A FAZER - DIA 3 | compatibilidade e lançamento (estimativa 6-8 h)
- [ ] D3-01 (P0, 1h) Testar IndexedDB com fixture antiga e backup restaurado em ambiente de teste.
- [ ] D3-02 (P0, 1h) Verificar Supabase OTP, backup e restauração apenas em conta de teste; RLS isolada.
- [ ] D3-03 (P0, 1h) Testar PWA instalado, offline e atualização durante sessão ativa.
- [ ] D3-04 (P1, 1h) Validar mobile, acessibilidade e estados de erro.
- [ ] D3-05 (P0, 30min) `npm.cmd test` + `npm.cmd run build` e revisar `git diff`.
- [ ] D3-06 (P0, 1h) Push de `feature/forge-v4` e Preview Deployment; smoke test.
- [ ] D3-07 (P0, 30min) Go/no-go; merge em `main` apenas com todos os gates aprovados.

## EM ANDAMENTO
- [ ] Mover aqui os cards iniciados.

## EM REVISÃO
- [ ] Mover aqui os cards concluídos aguardando teste ou revisão.

## CONCLUÍDO
- [x] Inspeção de `model.ts`, `storage.ts`, `supabase.ts`, `main.tsx`, `pwa.ts`, CSS e Vite.
- [x] Branch `feature/forge-v4` criada.
- [x] Plano de testes e checklist definidos.

## Gate de lançamento (GO / NO-GO)
- [ ] Nenhum P0/P1 aberto; 12 testes unitários passando e regressão manual aprovada.
- [ ] `npm.cmd run build` sem erros; testar bundle em `npm.cmd run preview`.
- [ ] Dados antigos, sessão ativa e histórico preservados no mesmo origin.
- [ ] A/B, cardio, abdominal, dupla interação e timer validados.
- [ ] Backup/restore Supabase com usuário de teste, sem exposição cruzada.
- [ ] PWA offline e atualização sem interrupção de sessão.
- [ ] Preview Vercel aprovado em desktop e celular.
- [ ] Rollback de código identificado; backup de dados armazenado separadamente.

## Notas
- Não copiar a implementação localStorage da versão independente FORGE 4.0 para este clone.
- Os testes fornecidos são **unitários para funções puras**; não substituem testes E2E de IndexedDB, Supabase, PWA ou Vercel.
- Os novos serviços são base de integração; `main.tsx` ainda deve ser adaptado para usá-los.
