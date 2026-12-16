# FORGE | Janela de 20 minutos (escopo seguro)

**Baseline informado:** `npm ci` concluiu; `npm run build` passou, gerando SW/PWA; `npm test` executou zero testes. O pacote de testes não altera a interface nem entrega o Bloco 1 completo.

## 0-3 min | Confirmar ambiente
```powershell
cd "$env:USERPROFILE\Downloads\forge-workout-local"
git branch --show-current
git status --short
```
Exigir `feature/forge-v4`. Não adicionar `main_parte_1.txt`. Manter backup JSON fora do Git. Não executar `npm audit fix` agora: pode mudar dependências antes da validação.

## 3-7 min | Copiar testes
Extraia o ZIP em Downloads e rode o `INSTALAR-TESTES.ps1` com `-File` (comando abaixo). O script valida a branch, copia apenas arquivos novos e não sobrescreve arquivos existentes.

## 7-10 min | Testar
```powershell
npm.cmd test
npm.cmd run build
```
Gate: **12 testes passando**, build passando. Se falhar, não publicar.

## 10-14 min | Revisão Git
```powershell
git status --short
git diff --check
git add tests/workoutRules.test.mjs src/services/workoutRules.mjs src/services/workoutRules.d.mts KANBAN.md PLANO-3-DIAS.md CHECKLIST-INTEGRACAO.md LANCAMENTO-20-MIN.md
git diff --cached --stat
git diff --cached --check
```
Conferir que não há segredos, `dist/`, `.env` ou `main_parte_1.txt` no staging.

## 14-17 min | Publicar apenas preview
```powershell
git commit -m "test: add workout rules regression suite"
git push -u origin feature/forge-v4
```
A Vercel normalmente cria Preview Deployment quando a integração Git está ativa. Verificar o URL no painel da Vercel. **Não mesclar em `main`.**

## 17-20 min | Smoke test e decisão
- [ ] Preview abre em desktop e celular.
- [ ] Inicia treino A e B.
- [ ] Registra uma série de teste em ambiente sem dados reais.
- [ ] Recarrega e mantém a série.
- [ ] Timer e PWA não interrompem sessão.
- [ ] Não há erro crítico no console.

**GO:** publicar **somente o pacote de testes na branch de preview**. **NO-GO para produção 4.0:** UI e Bloco 1 ainda não integrados; Supabase, IndexedDB real e PWA não foram testados ponta a ponta. O build aprovado é do FORGE atual, não de uma UI 4.0 integrada.

## Avisos de dependências
`npm audit` relatou 3 vulnerabilidades moderadas; investigar com `npm.cmd audit --omit=dev` e `npm.cmd audit` após a janela. O aviso `esbuild` postinstall também merece validação se o ambiente apresentar falhas. Não atualizar dependências automaticamente antes de um lançamento curto.
