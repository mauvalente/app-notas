-- =====================================================================
-- APP Notas — 006: foto do Google de cada membro do assunto
-- Como aplicar: Supabase → SQL Editor → New query → cole tudo → Run.
-- =====================================================================

-- A função passa a devolver também a foto (vem do login Google, em user_metadata).
-- Mudar as colunas de retorno exige apagar e recriar a função.
drop function if exists public.membros_da_categoria(uuid);

create function public.membros_da_categoria(p_categoria uuid)
returns table (usuario_id uuid, nome text, email text, papel text, foto text)
language sql stable security definer set search_path = '' as $$
  select m.usuario_id, coalesce(up.nome, u.email), u.email::text, m.papel,
         coalesce(u.raw_user_meta_data->>'avatar_url', u.raw_user_meta_data->>'picture')
    from public.categoria_membros m
    join auth.users u on u.id = m.usuario_id
    left join public.usuarios_permitidos up on up.email = lower(u.email)
   where m.categoria_id = p_categoria
     and public.eh_permitido() and public.eh_membro(p_categoria)
   order by m.papel desc, m.adicionado_em;
$$;

revoke execute on function public.membros_da_categoria(uuid) from public, anon;
grant execute on function public.membros_da_categoria(uuid) to authenticated;
