-- ============================================================================
-- PitchCoach — script à coller dans Supabase : Project > SQL Editor > New query
-- Exécute tout le script d'un coup (bouton "Run").
--
-- Projet partagé avec une autre appli : ne jamais utiliser CREATE OR REPLACE
-- sur un nom existant d'une autre appli.
-- ============================================================================

-- Nécessaire pour gen_random_uuid() si l'extension n'est pas déjà active.
create extension if not exists pgcrypto;

-- ----------------------------------------------------------------------------
-- 1) Table des pitchs enregistrés
-- ----------------------------------------------------------------------------
create table if not exists public.pitchs (
  id            uuid primary key default gen_random_uuid(),
  owner         uuid not null references auth.users(id) on delete cascade,
  titre         text not null,
  parties       jsonb not null,             -- texte/segments/couleurs/intervenants (équivalent de "C")
  reglages      jsonb not null default '{}'::jsonb, -- vitesse, aides, objectif, voix, masquage...
  code_partage  text unique,                -- code court pour le partage en lecture seule
  created_at    timestamptz not null default now()
);

create index if not exists pitchcoach_pitchs_owner_idx on public.pitchs(owner);

alter table public.pitchs enable row level security;

-- Chacun ne voit que ses propres pitchs.
drop policy if exists "pitchcoach_pitchs_select_own" on public.pitchs;
create policy "pitchcoach_pitchs_select_own" on public.pitchs
  for select using (auth.uid() = owner);

-- Chacun ne peut créer des pitchs que pour lui-même.
drop policy if exists "pitchcoach_pitchs_insert_own" on public.pitchs;
create policy "pitchcoach_pitchs_insert_own" on public.pitchs
  for insert with check (auth.uid() = owner);

-- Chacun ne peut modifier que ses propres pitchs (ex. attribuer un code de partage).
drop policy if exists "pitchcoach_pitchs_update_own" on public.pitchs;
create policy "pitchcoach_pitchs_update_own" on public.pitchs
  for update using (auth.uid() = owner);

-- Chacun ne peut supprimer que ses propres pitchs.
drop policy if exists "pitchcoach_pitchs_delete_own" on public.pitchs;
create policy "pitchcoach_pitchs_delete_own" on public.pitchs
  for delete using (auth.uid() = owner);

-- ----------------------------------------------------------------------------
-- 2) Lecture d'un pitch partagé via son code, SANS compte, EN LECTURE SEULE.
--    SECURITY DEFINER : contourne volontairement le RLS ci-dessus, mais ne
--    renvoie que les colonnes nécessaires à l'entraînement (jamais "owner").
-- ----------------------------------------------------------------------------
create function public.get_shared_pitchcoach_pitch(p_code text)
returns table(titre text, parties jsonb, reglages jsonb)
language sql
security definer
set search_path = public
as $$
  select titre, parties, reglages
  from public.pitchs
  where code_partage = p_code
  limit 1;
$$;

revoke all on function public.get_shared_pitchcoach_pitch(text) from public;
grant execute on function public.get_shared_pitchcoach_pitch(text) to anon, authenticated;

-- ----------------------------------------------------------------------------
-- 3) Suppression de compte : supprime les pitchs de l'utilisateur connecté,
--    puis son compte dans auth.users. Réservée aux utilisateurs connectés
--    (un visiteur anonyme ou une autre clé ne peut pas l'appeler pour
--    quelqu'un d'autre : auth.uid() est toujours CELUI du jeton envoyé).
-- ----------------------------------------------------------------------------
create function public.delete_pitchcoach_account()
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null then
    raise exception 'Non authentifié';
  end if;

  delete from public.pitchs where owner = auth.uid();
  -- Phase 2 (futur) : supprimer ici aussi les enregistrements audio de auth.uid().

  delete from auth.users where id = auth.uid();
end;
$$;

revoke all on function public.delete_pitchcoach_account() from public;
grant execute on function public.delete_pitchcoach_account() to authenticated;

-- ============================================================================
-- Pense aussi à désactiver la confirmation par e-mail (les comptes utilisent
-- un e-mail technique pseudo@pitchcoach.app, jamais un vrai e-mail) :
--   Dashboard Supabase > Authentication > Providers > Email
--   > décoche "Confirm email", puis "Save".
-- ============================================================================
