# FORGE MVP v0.2

React 19 + TypeScript + Vite. Persistencia offline com **IndexedDB nativo**; Supabase opcional para backup manual autenticado.

## Rodar

```bash
npm install
npm run dev
npm run build
```

## Melhorias e correcoes

- Estado e sessoes armazenados em IndexedDB, sem sobrescrever a sessao ativa ao iniciar outra.
- Migracao automatica dos dados da chave `forge-mvp-v1` de localStorage, quando presente no mesmo navegador e origem.
- Escritas em fila para evitar que atualizacoes antigas sobrescrevam as mais recentes.
- Timer de 90 segundos usa relogio absoluto e sessionStorage, tolerando troca de aba e recarregamento na mesma sessao de navegador.
- O descanso comeca **entre** series, nao apos a ultima serie do exercicio.
- Cardio registra duracao em segundos; abdominal mantem aviso de series/repeticoes nao informadas (2 series provisoriamente para permitir registro).
- Registro de carga obrigatorio antes de concluir series de forca; peso 0 e permitido para exercicios sem carga externa.
- Historico guarda cada serie com peso, repeticoes e horario, sem sobrescrever cargas antigas.
- Finalizacao de sessao exige confirmacao; permite sessoes incompletas.
- Exportacao de backup JSON; Supabase preparado para backup manual.

## Configurar Supabase

1. Crie um projeto Supabase e execute `supabase/schema.sql` no SQL Editor.
2. Copie `.env.example` para `.env` e preencha `VITE_SUPABASE_URL` e `VITE_SUPABASE_ANON_KEY` (chave publicavel/anon). **Nunca** inclua `service_role` no front-end.
3. No Supabase Authentication, habilite login por e-mail OTP/magic link e configure a URL de redirecionamento local/implantada.
4. Execute o app, abra Configuracoes, informe seu e-mail e solicite o link de login. Apos autenticar, use Enviar backup ou Restaurar backup.

**Aviso:** esta versao nao sincroniza automaticamente. Backup remoto e um snapshot JSON com sobrescrita manual. O esquema tambem inclui tabelas relacionais preparatorias, ainda nao usadas pelo app. Nao use dois dispositivos editando ao mesmo tempo sem estrategia de conflitos. A politica RLS isola backups por usuario. Em producao, implemente migracoes versionadas, log de conflitos e testes de autenticacao.

## Limitacoes

- IndexedDB e local ao navegador/origem; dados podem ser removidos pelo usuario.
- Nao ha PWA, notificacoes com tela bloqueada ou backend proprio.
- Nao ha tela para editar o numero de series do protocolo; abdominais foram deixados com 2 series provisorias, explicitamente identificadas.
- Testes de compilacao devem ser executados em ambiente com acesso ao registro npm.

## PWA (v0.3)

- `vite-plugin-pwa` gera manifest e service worker ao executar `npm run build`.
- Icones 192x192, 512x512 e Apple Touch Icon em `public/icons/`.
- `registerType: prompt` evita recarregar automaticamente durante uma serie. Quando houver nova versao, use **Instalar atualizacao** apos finalizar a sessao.
- Cache somente dos recursos estaticos do aplicativo. Dados pessoais continuam no IndexedDB, sem cache de respostas do Supabase.
- Para testar instalacao, rode `npm run build && npm run preview` em `localhost`; em producao use HTTPS e hospede na raiz do dominio (scope `/`).
- Android Chrome/Edge: menu do navegador > Instalar aplicativo. iOS Safari: Compartilhar > Adicionar a Tela de Inicio. A oferta de instalacao depende do navegador e dos criterios da plataforma.
- Teste offline: abra o app uma vez conectado, desligue a rede, recarregue, registre uma serie e verifique o IndexedDB. A sincronizacao Supabase requer internet.

## Revisao de RLS (v0.3)

`supabase/schema.sql` substitui as politicas v0.2, aplica grants minimos e indices para filtragem. `anon` nao tem privilegios nas tabelas. `authenticated` pode ler/escrever apenas o proprio backup, ler o catalogo, ler/criar/atualizar sessoes proprias e ler/criar series das suas sessoes. Historico de series e append-only pela API. `supabase/tests/rls_test.sql` inclui casos de isolamento e tentativas de escrita indevida; execute com `supabase test db` no ambiente local configurado. **Nao executado neste ambiente.**

Atencao: `workout_sessions` permite alteracao dos campos de sessoes proprias, inclusive `user_id` apenas se permanecer igual ao usuario logado. Para producao, considerar RPC transacional de conclusao e trilha de auditoria adicional. O backup JSON usa sobrescrita manual, sem resolucao de conflitos.
