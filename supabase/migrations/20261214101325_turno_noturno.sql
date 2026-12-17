-- o app lê turno_noturno pra saber quem trabalha à noite (o dia de trabalho
-- dessa pessoa vai do meio-dia às 11:59 do dia seguinte), mas a tabela nunca
-- foi criada: a busca dava PGRST205 e todo mundo ficava no turno do dia.
--
-- a lista se mantém pelo SQL Editor ou pelo Table Editor: uma linha por
-- matrícula, igual à do perfil (perfis_app.matricula). o nome é só pra quem
-- lê a tabela.
--
-- cada um lê a própria linha. supervisor e admin calculam o dia dos outros
-- (equipe, consolidado, registros dos usuários), então leem a lista toda,
-- igual ao gestor do painel.

create table if not exists public.turno_noturno (
  matricula text primary key check (matricula = trim(matricula) and matricula <> ''),
  nome text not null default '',
  criado_em timestamptz not null default now()
);

alter table public.turno_noturno enable row level security;

-- o app só lê.
revoke all on table public.turno_noturno from anon, authenticated;
grant select on table public.turno_noturno to authenticated;

drop policy if exists "le o turno proprio, do supervisor ou do painel" on public.turno_noturno;
create policy "le o turno proprio, do supervisor ou do painel"
  on public.turno_noturno
  for select to authenticated
  using (
    matricula = (select public.matricula_atual())
    or (select public.e_supervisor())
    or (select public.e_admin_do_painel())
    or exists (
      select 1 from public.gestores_painel g where g.user_id = (select auth.uid())
    )
  );
