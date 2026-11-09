# Mundo e Mercado Imóveis

Site responsivo de catálogo imobiliário e área administrativa, preparado para Supabase. A pasta estava vazia antes desta implementação; o projeto usa Vite, React, TypeScript e Supabase JS.

## Executar localmente

1. Instale Node.js 20 ou superior.
2. Execute `npm install` e copie `.env.example` para `.env.local`.
3. Preencha `VITE_SUPABASE_URL` e `VITE_SUPABASE_ANON_KEY` com a URL e a chave pública (anon/publishable) do projeto Supabase. Não use `service_role` no navegador.
4. Preencha `VITE_PUBLIC_WHATSAPP` no formato internacional com dígitos (por exemplo, 5511999999999), e, se disponíveis, `VITE_PUBLIC_EMAIL`, `VITE_PUBLIC_CITY` e `VITE_PUBLIC_ABOUT`.
5. Execute `npm run dev` para desenvolvimento ou `npm run build` para gerar `dist/`.

Sem `.env.local`, o site abre em **modo de demonstração**, com anúncios e fotos ilustrativos. Esse modo não salva dados e o painel não finge persistência.

## Supabase

1. Crie um projeto Supabase.
2. No SQL Editor do projeto, execute `supabase/migrations/202611090001_initial_schema.sql`.
3. A migration cria o catálogo, modalidades, fotos, rascunhos, dados privados, tipos, etiquetas, configurações, políticas RLS e o bucket **privado** `property-photos` (até 12 MB; JPG, PNG ou WebP).
4. Para habilitar a primeira corretora, crie a usuária em **Authentication > Users** (com cadastro público desligado) e copie seu UUID. No SQL Editor, execute `insert into public.admin_users(user_id) values ('UUID_DA_USUARIA');`. Só UUIDs explicitamente inseridos nessa tabela têm acesso administrativo. Não crie fluxo de auto cadastro.
5. Configure as variáveis públicas do frontend e reinicie Vite. As fotos privadas só podem ser assinadas quando o imóvel está publicado; Storage também valida RLS.

O código `IMV-000123` é derivado do número sequencial gerado no banco e permanece estável durante a edição do título. A RPC `admin_save_property` grava campos e modalidades na mesma transação. A conta administrativa pode criar rascunhos; apenas imóveis publicados são visíveis anonimamente. A tabela `property_private` é reservada a informações internas e não é consultada pelo catálogo.

## Imagens de demonstração

Todas as imagens públicas e anúncios de exemplo estão identificados como demonstração, não representam imóveis reais disponíveis. As imagens são servidas pelo Unsplash Images; consulte a licença e os termos de uso em [Unsplash License](https://unsplash.com/license). IDs usados no protótipo:

- `photo-1600607687939-ce8a6c25118c` — fachada/interior residencial (Unsplash)
- `photo-1600607687920-4e2a09cf159d` — interior residencial (Unsplash)
- `photo-1500382017468-9049fed747ef` — paisagem rural (Unsplash)
- `photo-1497366754035-f200968a6e72` — espaço comercial (Unsplash)

## Dados da imobiliária ainda pendentes

- WhatsApp internacional e e-mail de atendimento.
- Nome comercial definitivo, cidade de atendimento e apresentação institucional.
- Fotos próprias, descrições, disponibilidade e anúncios reais.
- Projeto Supabase, URL e chave pública; criar o primeiro usuário autorizado.
- Textos legais e política de privacidade antes de publicação.

O tema usa o verde `#4F8C0D` e o grafite `#302E2C` do manual Mundo e Mercado. Os arquivos `public/images/logo-horizontal.png` e `logo-horizontal-white.png` são recortes transparentes da marca horizontal original presente no manual e são usados no cabeçalho e rodapé.

