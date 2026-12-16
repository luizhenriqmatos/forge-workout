# FORGE 4.0 | Bloco 1 - plano de execução em 3 dias

**Base:** branch `feature/forge-v4`; React 19, Vite 6, TypeScript, IndexedDB (`forge-workouts`/`appState`/`current`), Supabase com backup manual, PWA com atualização por confirmação. **Não substituir** `model.ts`, `storage.ts`, `supabase.ts`, `pwa.ts` ou `vite.config.ts` pela versão independente.

## Pré-condições (antes do Dia 1)
- Confirmar `git rev-parse --show-toplevel` aponta para `forge-workout-local` e `git branch --show-current` é `feature/forge-v4`.
- Remover apenas `main_parte_1.txt` após confirmar que é temporário. Não executar `git add .` sem revisar.
- Exportar backup JSON no app publicado e guardar fora do repositório. Verificar se há sessões e cargas reais no arquivo. Não testar restauração em produção.
- `npm.cmd ci --cache "$env:TEMP\forge-npm-cache" --prefer-online` e `npm.cmd run build` devem funcionar antes da refatoração. Se falharem, parar e registrar o erro.

## Dia 1 - baseline, testes e apresentação (6-8h)
| ID | Estimativa | Implementação | Verificação / saída |
|---|---:|---|---|
| D1-01 | 30m | Confirmar branch, estado Git, backups e arquivos ignorados | `git status --short`; backup salvo fora do repo |
| D1-02 | 45m | `npm ci`, build e teste original; registrar logs | build baseline sem erro; registrar que testes originais executavam 0 casos |
| D1-03 | 60m | Copiar `workoutRules.mjs`, `.d.mts` e `tests/workoutRules.test.mjs` | 12 testes passando com `npm.cmd test` |
| D1-04 | 75m | Extrair `WorkoutProgress` e `ExerciseCard` de `main.tsx`, sem mudar lógica de estado | Treinos A/B e sessão ativa iguais ao baseline |
| D1-05 | 90m | Modernizar dashboard, contraste, foco e navegação mobile | viewport 320/375/768/1440 sem overflow horizontal |
| D1-06 | 60m | Ligar exibição de última série à função pura e validar fallback | sem histórico exibe mensagem neutra; último registro correto |
| D1-07 | 30m | Build/testes, revisão de diff e commit isolado | `npm.cmd test`; `npm.cmd run build`; `git diff --check` |

**Aceite do Dia 1:** 12 testes verdes, build verde, nenhuma alteração no formato `State`/`SetLog`, treino A/B e dados legados visíveis.

## Dia 2 - registro, progressão e timer (6-8h)
| ID | Estimativa | Implementação | Verificação / saída |
|---|---:|---|---|
| D2-01 | 90m | Integrar `appendSet` ao fluxo de `record()` com proteção síncrona de clique duplo | série não ultrapassa limite nem duplica após duplo toque |
| D2-02 | 60m | `SetLogger`: carga, repetições, botão principal, feedback | grava peso/reps/horário por série; cardio registra duração |
| D2-03 | 60m | `WeightTracker`: botão **Aumentei**, validação decimal e valor 0 | série anterior não é reescrita; carga futura atualiza |
| D2-04 | 75m | `RestTimer`: preservar timer absoluto, pausa/retomada/reload | 90s entre séries; nenhum descanso após última série/cardio |
| D2-05 | 60m | Exercitar A, B, abdominal, cardio, sessão incompleta e reload | resultados conforme matriz de compatibilidade |
| D2-06 | 45m | Corrigir problemas e fazer commit de escopo restrito | build/testes verdes; sem alteração acidental de RLS/PWA |

**Aceite do Dia 2:** registros corretos no IndexedDB, última carga exibida, timer consistente e nenhuma regressão do protocolo A/B.

## Dia 3 - compatibilidade e preview (6-8h)
| ID | Estimativa | Implementação | Verificação / saída |
|---|---:|---|---|
| D3-01 | 75m | Testar dados legados e sessão ativa com backup/fixture em ambiente isolado | IDs, cargas, datas, séries e sessão preservados |
| D3-02 | 60m | Testar OTP, upload/download em conta Supabase de teste e políticas RLS | usuário A não lê backup do usuário B; falha de rede não apaga dados |
| D3-03 | 75m | Testar PWA em `npm run preview`: online/offline, reload, atualização pendente | SW não força reload com sessão ativa |
| D3-04 | 45m | Testes mobile 320/375/768px, teclado, foco, mensagens e contraste | fluxo completo utilizável por toque e teclado |
| D3-05 | 45m | Executar `npm.cmd test`, `npm.cmd run build`, `git diff --check` | nenhum erro P0/P1; 12 testes passando |
| D3-06 | 60m | Push da **branch de feature**, validar URL preview da Vercel | smoke test no preview; sem merge automático |
| D3-07 | 30m | Go/no-go e registro de rollback | merge em `main` só se todos os gates aprovados |

**Aceite do Dia 3:** preview aprovado, PWA e backups validados, nenhuma perda de dados, rollback definido.

## Riscos e controles
- **P0 - dados:** não alterar IDs dos exercícios, `State`, `SetLog`, nome/versão/store/key IndexedDB. Backup anterior ao deploy; restaurar somente em ambiente de teste.
- **P0 - registro duplicado:** função pura protege limite/ID; interface precisa ainda de guarda síncrona contra duplo clique (teste E2E/manual).
- **P1 - Supabase:** `uploadBackup` sobrescreve snapshot remoto; testar somente com conta de teste. Não colocar `service_role` no front-end.
- **P1 - PWA:** preservar `registerType:'prompt'` e `setupPWA`; testar atualização com treino ativo.
- **P1 - ambiente:** `tsc` ausente indica dependências não instaladas; não é evidência de erro no TypeScript do projeto.
- **P1 - suíte:** `tests 0` significa ausência de testes executados, não aprovação.
