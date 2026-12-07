-- ============================================================
-- MIGRACIÓN APLICADA EN PRODUCCIÓN SUPABASE (20261207042042)
-- RED SOCIAL "YOFANS", CALIFICACIÓN BILATERAL, ANTI AUTO-CONTRATACIÓN,
-- RADAR MUNICIPAL DELIMITADO POR KM Y AVISOS DE PRIVACIDAD (LFPDPPP)
-- ============================================================

-- 1. Aviso de Privacidad LFPDPPP en perfiles
alter table public.profiles add column if not exists privacy_accepted_at timestamptz;
alter table public.profiles add column if not exists privacy_version text default '2026.12';

-- 2. Red Social "YoFans" (Seguimiento bidireccional Cliente <-> Yoer)
create table if not exists public.user_follows (
  id            uuid default extensions.uuid_generate_v4() primary key,
  follower_id   uuid not null,
  following_id  uuid not null,
  created_at    timestamptz default now(),
  constraint user_follows_follower_id_fkey foreign key (follower_id) references public.profiles(id) on delete cascade,
  constraint user_follows_following_id_fkey foreign key (following_id) references public.profiles(id) on delete cascade,
  constraint user_follows_no_self check (follower_id <> following_id),
  unique (follower_id, following_id)
);

create index if not exists idx_user_follows_follower  on public.user_follows(follower_id);
create index if not exists idx_user_follows_following on public.user_follows(following_id);

alter table public.user_follows enable row level security;

drop policy if exists "YoFans visibles para todos" on public.user_follows;
create policy "YoFans visibles para todos"
  on public.user_follows for select
  using (true);

drop policy if exists "Usuario sigue a otro perfil (+ ser yo fan)" on public.user_follows;
create policy "Usuario sigue a otro perfil (+ ser yo fan)"
  on public.user_follows for insert
  to authenticated
  with check ((select auth.uid()) = follower_id and follower_id <> following_id);

drop policy if exists "Usuario deja de ser yo fan" on public.user_follows;
create policy "Usuario deja de ser yo fan"
  on public.user_follows for delete
  to authenticated
  using ((select auth.uid()) = follower_id);

grant select on public.user_follows to anon, authenticated;
grant insert, delete on public.user_follows to authenticated;

-- 3. Publicaciones de Comunidad ("social_posts", likes y comentarios)
create table if not exists public.social_posts (
  id              uuid default extensions.uuid_generate_v4() primary key,
  author_id       uuid not null,
  author_role     text default 'YOER',
  content         text not null,
  image_url       text,
  images          text[] default '{}',
  category        text,
  city            text,
  likes_count     integer default 0,
  comments_count  integer default 0,
  created_at      timestamptz default now(),
  constraint social_posts_author_id_fkey foreign key (author_id) references public.profiles(id) on delete cascade
);

create index if not exists idx_social_posts_author  on public.social_posts(author_id);
create index if not exists idx_social_posts_created on public.social_posts(created_at desc);

alter table public.social_posts enable row level security;

drop policy if exists "Publicaciones visibles en comunidad" on public.social_posts;
create policy "Publicaciones visibles en comunidad"
  on public.social_posts for select
  using (true);

drop policy if exists "Autor crea publicacion" on public.social_posts;
create policy "Autor crea publicacion"
  on public.social_posts for insert
  to authenticated
  with check ((select auth.uid()) = author_id);

drop policy if exists "Autor actualiza publicacion" on public.social_posts;
create policy "Autor actualiza publicacion"
  on public.social_posts for update
  to authenticated
  using ((select auth.uid()) = author_id)
  with check ((select auth.uid()) = author_id);

drop policy if exists "Autor elimina publicacion" on public.social_posts;
create policy "Autor elimina publicacion"
  on public.social_posts for delete
  to authenticated
  using ((select auth.uid()) = author_id);

grant select on public.social_posts to anon, authenticated;
grant insert, update, delete on public.social_posts to authenticated;

create table if not exists public.social_post_likes (
  post_id     uuid not null,
  user_id     uuid not null,
  created_at  timestamptz default now(),
  primary key (post_id, user_id),
  constraint social_post_likes_post_id_fkey foreign key (post_id) references public.social_posts(id) on delete cascade,
  constraint social_post_likes_user_id_fkey foreign key (user_id) references public.profiles(id) on delete cascade
);

create index if not exists idx_social_post_likes_user on public.social_post_likes(user_id);

alter table public.social_post_likes enable row level security;

drop policy if exists "Likes visibles para todos" on public.social_post_likes;
create policy "Likes visibles para todos"
  on public.social_post_likes for select
  using (true);

drop policy if exists "Usuario da like" on public.social_post_likes;
create policy "Usuario da like"
  on public.social_post_likes for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Usuario quita like" on public.social_post_likes;
create policy "Usuario quita like"
  on public.social_post_likes for delete
  to authenticated
  using ((select auth.uid()) = user_id);

grant select on public.social_post_likes to anon, authenticated;
grant insert, delete on public.social_post_likes to authenticated;

create or replace function public.sync_social_post_likes_count()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if TG_OP = 'INSERT' then
    update public.social_posts set likes_count = likes_count + 1 where id = new.post_id;
    return new;
  elsif TG_OP = 'DELETE' then
    update public.social_posts set likes_count = greatest(likes_count - 1, 0) where id = old.post_id;
    return old;
  end if;
  return null;
end;
$$;

drop trigger if exists trg_sync_social_post_likes on public.social_post_likes;
create trigger trg_sync_social_post_likes
  after insert or delete on public.social_post_likes
  for each row execute procedure public.sync_social_post_likes_count();

create table if not exists public.social_post_comments (
  id          uuid default extensions.uuid_generate_v4() primary key,
  post_id     uuid not null,
  author_id   uuid not null,
  content     text not null,
  created_at  timestamptz default now(),
  constraint social_post_comments_post_id_fkey foreign key (post_id) references public.social_posts(id) on delete cascade,
  constraint social_post_comments_author_id_fkey foreign key (author_id) references public.profiles(id) on delete cascade
);

create index if not exists idx_social_post_comments_post   on public.social_post_comments(post_id, created_at);
create index if not exists idx_social_post_comments_author on public.social_post_comments(author_id);

alter table public.social_post_comments enable row level security;

drop policy if exists "Comentarios visibles para todos" on public.social_post_comments;
create policy "Comentarios visibles para todos"
  on public.social_post_comments for select
  using (true);

drop policy if exists "Usuario comenta publicacion" on public.social_post_comments;
create policy "Usuario comenta publicacion"
  on public.social_post_comments for insert
  to authenticated
  with check ((select auth.uid()) = author_id);

drop policy if exists "Autor elimina su comentario" on public.social_post_comments;
create policy "Autor elimina su comentario"
  on public.social_post_comments for delete
  to authenticated
  using ((select auth.uid()) = author_id);

grant select on public.social_post_comments to anon, authenticated;
grant insert, delete on public.social_post_comments to authenticated;

create or replace function public.sync_social_post_comments_count()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if TG_OP = 'INSERT' then
    update public.social_posts set comments_count = comments_count + 1 where id = new.post_id;
    return new;
  elsif TG_OP = 'DELETE' then
    update public.social_posts set comments_count = greatest(comments_count - 1, 0) where id = old.post_id;
    return old;
  end if;
  return null;
end;
$$;

drop trigger if exists trg_sync_social_post_comments on public.social_post_comments;
create trigger trg_sync_social_post_comments
  after insert or delete on public.social_post_comments
  for each row execute procedure public.sync_social_post_comments_count();

-- Bucket público 'social'
insert into storage.buckets (id, name, public)
values ('social', 'social', true)
on conflict (id) do nothing;

drop policy if exists "Lectura pública de imágenes sociales" on storage.objects;
create policy "Lectura pública de imágenes sociales"
  on storage.objects for select
  using (bucket_id = 'social');

drop policy if exists "Usuarios autenticados suben imágenes sociales" on storage.objects;
create policy "Usuarios autenticados suben imágenes sociales"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'social' and (storage.foldername(name))[1] = ((select auth.uid()))::text);

drop policy if exists "Usuarios autenticados actualizan sus imágenes sociales" on storage.objects;
create policy "Usuarios autenticados actualizan sus imágenes sociales"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'social' and (storage.foldername(name))[1] = ((select auth.uid()))::text)
  with check (bucket_id = 'social' and (storage.foldername(name))[1] = ((select auth.uid()))::text);

drop policy if exists "Usuarios autenticados eliminan sus imágenes sociales" on storage.objects;
create policy "Usuarios autenticados eliminan sus imágenes sociales"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'social' and (storage.foldername(name))[1] = ((select auth.uid()))::text);

-- 4. Calificación bilateral de trabajos (Cliente <-> Yoer, reservas y tareas)
alter table public.reviews add column if not exists task_request_id uuid references public.task_requests(id) on delete cascade;
create index if not exists idx_reviews_task_request_id on public.reviews(task_request_id);

do $$
begin
  alter table public.reviews add constraint reviews_no_self_check check (reviewer_id <> reviewed_id) not valid;
exception when duplicate_object then null;
end $$;

create or replace function public.update_ratings_after_review()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  avg_rating double precision;
  review_count integer;
begin
  if new.service_id is not null then
    select avg(rating), count(*) into avg_rating, review_count
    from public.reviews where service_id = new.service_id;

    update public.services
    set rating = coalesce(round(avg_rating::numeric, 1), 0.0),
        total_reviews = coalesce(review_count, 0)
    where id = new.service_id;
  end if;

  if new.reviewed_id is not null then
    select avg(rating), count(*) into avg_rating, review_count
    from public.reviews where reviewed_id = new.reviewed_id;

    update public.profiles
    set rating = coalesce(round(avg_rating::numeric, 1), 0.0),
        total_reviews = coalesce(review_count, 0)
    where id = new.reviewed_id;
  end if;

  return new;
end;
$$;

-- 5. Candados estrictos contra auto-contratación y auto-postulación (Rol Dual Cliente/Yoer)
do $$
begin
  alter table public.bookings add constraint bookings_no_self_check check (yoer_id <> client_id) not valid;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter table public.task_requests add constraint task_requests_no_self_assign_check
    check (assigned_yoer_id is null or assigned_yoer_id <> client_id) not valid;
exception when duplicate_object then null;
end $$;

create or replace function public.prevent_self_task_application()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_owner_id uuid;
begin
  if new.target_type = 'TASK_REQUEST' and new.task_request_id is not null then
    select client_id into v_owner_id from public.task_requests where id = new.task_request_id;
  elsif new.target_type = 'URGENT_TASK' and new.urgent_task_id is not null then
    select client_id into v_owner_id from public.urgent_tasks where id = new.urgent_task_id;
  end if;

  if v_owner_id is not null and v_owner_id = new.yoer_id then
    raise exception 'No puedes postularte ni realizar una tarea que tú mismo publicaste.';
  end if;

  return new;
end;
$$;

drop trigger if exists trg_prevent_self_task_application on public.task_applications;
create trigger trg_prevent_self_task_application
  before insert or update on public.task_applications
  for each row execute procedure public.prevent_self_task_application();

-- 6. Radar Municipal Delimitado por Kilómetros (SECURITY INVOKER)
create or replace function public.get_nearby_task_requests(
  user_lat double precision,
  user_lng double precision,
  radius_km double precision default 10.0,
  lim integer default 40
)
returns setof public.task_requests
language plpgsql
stable
security invoker
set search_path = public
as $$
begin
  return query
  select t.*
  from public.task_requests t
  where t.status = 'ABIERTA'
    and (t.expires_at is null or t.expires_at > now())
    and (
      t.service_mode = 'EN_LINEA'
      or (
        t.latitude is not null
        and t.longitude is not null
        and (
          6371.0 * 2.0 * asin(
            sqrt(
              power(sin(radians((t.latitude - user_lat) / 2.0)), 2) +
              cos(radians(user_lat)) * cos(radians(t.latitude)) *
              power(sin(radians((t.longitude - user_lng) / 2.0)), 2)
            )
          )
        ) <= radius_km
      )
    )
  order by t.created_at desc
  limit lim;
end;
$$;

notify pgrst, 'reload schema';
