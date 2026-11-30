-- nome pode ficar vazio: apple e google nem sempre mandam
-- o app pede o nome na tela /bem-vindo

alter table public.perfis alter column nome drop not null;
alter table public.perfis drop constraint if exists perfis_nome_check;
alter table public.perfis add constraint perfis_nome_tamanho
  check (nome is null or char_length(trim(nome)) between 2 and 40);

-- nome do cadastro por e-mail, depois o do google/apple
-- menos de 2 letras salva null; nunca falha, senao a conta nao nasce
create or replace function public.criar_perfil()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  dados jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  nome_novo text;
begin
  begin
    nome_novo := trim(left(trim(coalesce(
      nullif(trim(dados ->> 'nome'), ''),
      nullif(trim(dados ->> 'full_name'), ''),
      nullif(trim(dados ->> 'name'), '')
    )), 40));
    if char_length(coalesce(nome_novo, '')) < 2 then
      nome_novo := null;
    end if;
  exception when others then
    raise warning 'criar_perfil: nome ilegivel (%)', sqlerrm;
    nome_novo := null;
  end;

  insert into public.perfis (id, nome)
  values (new.id, nome_novo)
  on conflict (id) do nothing;
  return new;
end;
$$;

revoke execute on function public.criar_perfil() from public, anon, authenticated;
