-- AQUA LAUNCHER MOBILE: sincronização da biblioteca entre Windows e Android.
-- Execute no Supabase SQL Editor do mesmo projeto usado pelo Aqua Launcher.

create table if not exists public.aqua_device_games (
    user_id uuid not null references auth.users(id) on delete cascade,
    device_type text not null check (device_type in ('pc', 'android')),
    game_id text not null,
    name text not null,
    source text not null default '',
    is_favorite boolean not null default false,
    play_seconds bigint not null default 0 check (play_seconds >= 0),
    updated_at timestamptz not null default now(),
    primary key (user_id, device_type, game_id)
);

alter table public.aqua_device_games enable row level security;
revoke all on public.aqua_device_games from anon, authenticated;

create or replace function public.aqua_sync_games(p_device_type text, p_games jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
    v_uid uuid := auth.uid();
    v_item jsonb;
    v_result jsonb;
begin
    if v_uid is null then
        raise exception 'Faça login na conta Aqua.' using errcode = '28000';
    end if;
    if p_device_type not in ('pc', 'android') then
        raise exception 'Tipo de dispositivo inválido.';
    end if;
    if jsonb_typeof(p_games) <> 'array' then
        raise exception 'A lista de jogos precisa ser um array.';
    end if;
    if jsonb_array_length(p_games) > 1000 then
        raise exception 'Limite de 1000 itens por sincronização.';
    end if;

    for v_item in select value from jsonb_array_elements(p_games)
    loop
        if coalesce(v_item->>'game_id', '') = '' or coalesce(v_item->>'name', '') = '' then
            continue;
        end if;
        insert into public.aqua_device_games
            (user_id, device_type, game_id, name, source, is_favorite, play_seconds, updated_at)
        values
            (v_uid, p_device_type,
             left(v_item->>'game_id', 180),
             left(v_item->>'name', 180),
             left(coalesce(v_item->>'source', ''), 80),
             coalesce((v_item->>'is_favorite')::boolean, false),
             greatest(0, coalesce((v_item->>'play_seconds')::bigint, 0)),
             now())
        on conflict (user_id, device_type, game_id) do update set
            name = excluded.name,
            source = excluded.source,
            is_favorite = excluded.is_favorite,
            play_seconds = excluded.play_seconds,
            updated_at = now();
    end loop;

    select coalesce(jsonb_agg(to_jsonb(g) order by g.device_type, g.name), '[]'::jsonb)
      into v_result
      from public.aqua_device_games g
     where g.user_id = v_uid;
    return v_result;
end;
$$;

revoke all on function public.aqua_sync_games(text, jsonb) from public, anon;
grant execute on function public.aqua_sync_games(text, jsonb) to authenticated;
