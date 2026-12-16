# FORGE 4.0 | Checklist de integração e lançamento

## A. Ambiente e repositório
- [ ] `git rev-parse --show-toplevel` = clone isolado, não `C:/Users/865653485`.
- [ ] `git branch --show-current` = `feature/forge-v4`.
- [ ] `git status --short` revisado; `main_parte_1.txt` não será versionado.
- [ ] Backup JSON salvo fora do Git e verificado.
- [ ] `npm.cmd ci --cache "$env:TEMP\forge-npm-cache" --prefer-online` concluído.
- [ ] `npm.cmd run build` baseline aprovado.

## B. Instalação dos testes (sem editar package.json)
- [ ] Criar `tests/` e `src/services/` se ausentes.
- [ ] Copiar `tests/workoutRules.test.mjs` e `src/services/workoutRules.mjs` + `workoutRules.d.mts`.
- [ ] Confirmar script existente: `"test": "node --test tests/*.test.mjs"`.
- [ ] `npm.cmd test` informa **12 pass / 0 fail** (não 0 tests).
- [ ] `npm.cmd run build` aprovado depois da cópia.
- [ ] `git diff --check` sem problemas.

## C. Integração funcional (não realizada pelo pacote)
- [ ] `main.tsx` usa as regras puras testadas, não lógica paralela divergente.
- [ ] Interface impede duplo clique com guarda síncrona.
- [ ] `State` e `SetLog` mantêm formato anterior.
- [ ] Treinos A/B, IDs, séries e metas preservados.
- [ ] Carga planejada alterada sem editar logs históricos.
- [ ] Último registro recuperado por data.
- [ ] Cardio registra duração; abdominal mantém fallback atual.
- [ ] Cronômetro 90s com pausa/reload e sem descanso após última série.

## D. Compatibilidade com dados e integrações
- [ ] Teste de upgrade com fixture legada contendo histórico e sessão ativa.
- [ ] IndexedDB preserva histórico após reload e novo deploy na mesma origem.
- [ ] Backup remoto Supabase restaurado em conta de teste, não produção.
- [ ] RLS bloqueia acesso cruzado entre usuários.
- [ ] PWA instala, funciona offline e não atualiza durante sessão ativa.
- [ ] Sem credenciais em commits ou arquivos `.env` versionados.

## E. Qualidade e lançamento
- [ ] Testes unitários 12/12 e testes de regressão manuais concluídos.
- [ ] Build sem erros; `npm.cmd run preview` funciona.
- [ ] Mobile 320/375/768 px e desktop validados.
- [ ] `git status` e `git diff --cached` revisados.
- [ ] Push apenas de `feature/forge-v4` para Preview Deployment.
- [ ] Preview Vercel validado, sem falhas P0/P1.
- [ ] Backup e rollback documentados.
- [ ] Merge em `main` somente após aprovação.

## Comandos PowerShell
```powershell
cd "$env:USERPROFILE\Downloads\forge-workout-local"
git branch --show-current
git status --short
npm.cmd ci --cache "$env:TEMP\forge-npm-cache" --prefer-online
npm.cmd test
npm.cmd run build
git diff --check
```

## Critério de bloqueio
**NO-GO** se houver perda de dados, registros duplicados, build quebrado, RLS inadequada, PWA que interrompe treino ou teste de compatibilidade crítico não executado.
