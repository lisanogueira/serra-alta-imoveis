# Publicação do site

Pesquisei a estrutura de busca usada no ZAP Imóveis: a página inicial começa pela modalidade, localização e tipo, enquanto a lista permite refinar por mais características. Reorganizei a busca da Mundo e Mercado nessa ordem: modalidade (incluindo qualquer uma), localização Brasil/exterior, segmento e tipo de imóvel. A localização é um filtro separado; assim, comprar, alugar, temporada e arrendamento podem ser pesquisados em qualquer país.

## Publicar como site estático

Este projeto usa Vite/React no frontend e Supabase como serviço separado para dados, autenticação e fotos. A forma mais simples é conectar um repositório Git ao Cloudflare Pages ou Vercel:

1. Coloque o projeto em um repositório Git.
2. No serviço de hospedagem, importe o repositório e configure a raiz como `/`.
3. Use o comando de build `npm run build` e a pasta de saída `dist`.
4. Cadastre as variáveis `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`, `VITE_PUBLIC_WHATSAPP`, `VITE_PUBLIC_EMAIL`, `VITE_PUBLIC_CITY` e `VITE_PUBLIC_ABOUT` nas configurações do serviço e faça um novo build.
5. Faça primeiro um preview de uma branch. Só aponte um domínio público para o site depois de conectar o Supabase, substituir os dados ilustrativos e validar o catálogo.

O arquivo `public/_redirects` mantém rotas do React Router como `/catalogo` e `/imovel/slug` funcionando em hospedagens estáticas que precisam de fallback. O Cloudflare Pages também tem fallback automático de SPA quando não há um `404.html` no nível raiz.

## O que não vai no frontend

`VITE_SUPABASE_ANON_KEY` é a chave publicável do projeto e depende das políticas RLS para proteger linhas. Não use uma chave `service_role` ou secret em nenhuma variável `VITE_*`: essas variáveis são incorporadas no bundle público durante o build. A migration concede leitura pública apenas às tabelas do catálogo e reserva operações de escrita a usuários autenticados listados em `admin_users`.

Não publiquei o projeto em produção. A pasta ainda precisa ser conectada a um repositório/conta de hospedagem e a um projeto Supabase real.
