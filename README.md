# Serra Alta Imperial Imóveis

Site da Serra Alta Imperial Imóveis (Corrêas, Petrópolis/RJ): catálogo de imóveis com busca por tipo, bairro e valor, página de cada imóvel com galeria, destaque de lançamento, demonstração do atendimento por WhatsApp e área do corretor (Supabase).

Feito a partir do site do Mundo e Mercado Imóveis, com a mesma base técnica: Vite, React, TypeScript e Supabase JS.

## Executar localmente

1. Node.js 20 ou superior.
2. `npm install`
3. `node scripts/baixar-fotos.mjs` baixa as fotos dos imóveis do site atual para `public/imoveis/` (o workflow "Baixar fotos dos imóveis" faz o mesmo no GitHub e commita as fotos).
4. `npm run dev` para desenvolvimento ou `npm run build` para gerar `dist/`.

Sem `.env.local`, o site usa os 12 imóveis de `src/data.ts`, copiados do site atual (serraaltaimoveis.com.br) em dezembro de 2026. O imóvel 79 aparece como "Sob consulta" porque o valor publicado no site atual está errado (R$ 850 milhões).

## Variáveis (opcionais)

Copie `.env.example` para `.env.local`.

- `VITE_PUBLIC_WHATSAPP`: número do WhatsApp com DDI e DDD, só dígitos. Padrão: 5524993300861.
- `VITE_PUBLIC_EMAIL`, `VITE_PUBLIC_CITY`, `VITE_PUBLIC_ABOUT`: e-mail, cidade e texto da página Sobre.
- `VITE_SUPABASE_URL` e `VITE_SUPABASE_ANON_KEY`: liga o catálogo e a área do corretor ao Supabase. Nunca use a chave `service_role` no navegador.

## Supabase (área do corretor)

1. Crie um projeto Supabase e rode `supabase/migrations/202611090001_initial_schema.sql` no SQL Editor.
2. Crie o usuário do corretor em Authentication > Users (cadastro público desligado) e rode `insert into public.admin_users(user_id) values ('UUID');`.
3. Configure as variáveis acima e faça um novo build.

## Publicar

Importe o repositório na Vercel (ou Cloudflare Pages) com build `npm run build` e saída `dist`. O `vercel.json` já faz as rotas do React Router funcionarem.

## O que ainda falta antes de ir ao ar

- Confirmar valores, disponibilidade e textos com o corretor.
- Fotos em resolução maior (as do site atual chegam a 1200 px).
- Cadastrar os demais imóveis (o site atual tem 64) pelo Supabase.
- Ligar o assistente de IA ao WhatsApp (a seção da página inicial é uma demonstração).
- Política de privacidade.
