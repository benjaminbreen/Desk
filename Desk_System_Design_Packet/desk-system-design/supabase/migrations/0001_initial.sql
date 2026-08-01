-- Desk cloud control plane: initial schema
-- Raw P0 material is intentionally absent from this database.

create extension if not exists pgcrypto;

create type public.privacy_tier as enum (
  'P0_LOCAL_ONLY',
  'P1_DERIVED_PRIVATE',
  'P2_RESEARCH_SHAREABLE',
  'P3_EXPORTABLE'
);

create type public.commitment_status as enum (
  'suggested', 'confirmed', 'in_progress', 'waiting',
  'completed', 'dismissed', 'superseded'
);

create type public.idea_status as enum (
  'proposed', 'triage', 'researching', 'develop',
  'hold', 'used', 'rejected', 'already_covered'
);

create type public.agent_run_status as enum (
  'queued', 'running', 'cancelling', 'completed',
  'partial', 'failed', 'cancelled', 'budget_exceeded'
);

create type public.command_status as enum (
  'queued', 'claimed', 'running', 'completed',
  'failed', 'cancelled', 'expired', 'rejected'
);

create type public.feedback_kind as enum (
  'correct', 'wrong_due_date', 'not_my_commitment', 'already_done',
  'does_not_need_reply', 'important_but_missing', 'wrong_project',
  'duplicate', 'generic_idea', 'develop', 'hold', 'used',
  'already_covered', 'bad_source', 'too_noisy', 'other'
);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create table public.projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  slug text not null,
  name text not null,
  description text,
  priority text not null default 'normal' check (priority in ('high', 'normal', 'low')),
  active boolean not null default true,
  settings jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, slug)
);

create table public.devices (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  platform text not null check (platform in ('macos', 'ios', 'web')),
  role text check (role in ('primary_mac', 'phone', 'browser', 'other')),
  device_public_key text,
  apns_token text,
  app_version text,
  capabilities jsonb not null default '{}'::jsonb,
  last_seen_at timestamptz,
  revoked_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.source_items (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null check (kind in (
    'email_thread', 'email_message', 'calendar_event', 'screenshot',
    'archive_page', 'note', 'webpage', 'publication', 'manual'
  )),
  title text not null,
  state text not null default 'available' check (state in ('available', 'missing', 'restricted', 'superseded')),
  privacy_tier public.privacy_tier not null,
  origin_device_id uuid references public.devices(id) on delete set null,
  parent_source_id uuid references public.source_items(id) on delete set null,
  external_ref text,
  deep_link text,
  occurred_at timestamptz,
  captured_at timestamptz,
  content_hash text,
  rights text,
  metadata jsonb not null default '{}'::jsonb,
  version integer not null default 1 check (version > 0),
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint source_items_no_p0 check (privacy_tier <> 'P0_LOCAL_ONLY')
);

create table public.project_source_items (
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid not null references public.projects(id) on delete cascade,
  source_item_id uuid not null references public.source_items(id) on delete cascade,
  is_primary boolean not null default false,
  created_at timestamptz not null default now(),
  primary key (project_id, source_item_id)
);

create table public.assets (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  source_item_id uuid not null references public.source_items(id) on delete cascade,
  parent_asset_id uuid references public.assets(id) on delete set null,
  privacy_tier public.privacy_tier not null,
  asset_role text not null check (asset_role in ('original', 'normalized', 'thumbnail', 'pdf', 'export')),
  storage_bucket text,
  storage_path text,
  mime_type text not null,
  byte_size bigint not null check (byte_size >= 0),
  checksum_sha256 text not null,
  width integer check (width is null or width > 0),
  height integer check (height is null or height > 0),
  page_count integer check (page_count is null or page_count > 0),
  local_availability text not null default 'unknown' check (local_availability in ('available', 'unavailable', 'unknown')),
  created_at timestamptz not null default now(),
  constraint assets_no_p0 check (privacy_tier <> 'P0_LOCAL_ONLY'),
  unique (user_id, checksum_sha256, asset_role, source_item_id)
);

create table public.ocr_runs (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  asset_id uuid not null references public.assets(id) on delete cascade,
  engine text not null,
  engine_version text,
  language_hints text[] not null default '{}',
  status text not null check (status in ('queued', 'running', 'completed', 'partial', 'failed')),
  text_excerpt text,
  geometry_summary jsonb,
  confidence_summary jsonb,
  local_full_text_available boolean not null default true,
  created_at timestamptz not null default now(),
  completed_at timestamptz
);

create table public.transcription_revisions (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  ocr_run_id uuid not null references public.ocr_runs(id) on delete cascade,
  revision_number integer not null check (revision_number > 0),
  text_excerpt text,
  correction_summary text,
  corrected_by text not null check (corrected_by in ('user', 'model_suggestion_accepted')),
  local_full_text_available boolean not null default true,
  created_at timestamptz not null default now(),
  unique (ocr_run_id, revision_number)
);

create table public.archive_sessions (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid not null references public.projects(id) on delete restrict,
  privacy_tier public.privacy_tier not null,
  repository text not null,
  collection_name text,
  series_name text,
  box_label text,
  folder_label text,
  call_number text,
  date_range_text text,
  rights text,
  session_notes text,
  session_date date not null,
  origin_device_id uuid references public.devices(id) on delete set null,
  version integer not null default 1 check (version > 0),
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint archive_sessions_no_p0 check (privacy_tier <> 'P0_LOCAL_ONLY')
);

create table public.archive_pages (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  archive_session_id uuid not null references public.archive_sessions(id) on delete cascade,
  source_item_id uuid not null references public.source_items(id) on delete cascade,
  asset_id uuid not null references public.assets(id) on delete cascade,
  sequence integer not null check (sequence > 0),
  page_label text,
  capture_state text not null check (capture_state in ('captured', 'uploading', 'processing', 'ready', 'needs_review', 'failed')),
  preferred boolean not null default true,
  retake_of uuid references public.archive_pages(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (archive_session_id, sequence, id)
);

create table public.agent_runs (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  run_type text not null check (run_type in (
    'ingestion', 'ocr', 'archivist', 'commitment_audit', 'cluster_update',
    'research', 'newsletter_editor', 'morning_editor', 'export'
  )),
  status public.agent_run_status not null default 'queued',
  privacy_ceiling public.privacy_tier not null,
  model text,
  prompt_version text not null,
  input_refs jsonb not null default '[]'::jsonb,
  output_refs jsonb not null default '[]'::jsonb,
  budgets jsonb not null default '{}'::jsonb,
  usage jsonb not null default '{}'::jsonb,
  provider_response_id text,
  idempotency_key text not null,
  error_code text,
  error_summary text,
  started_at timestamptz,
  ended_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, idempotency_key)
);

create table public.commitments (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid not null references public.projects(id) on delete restrict,
  privacy_tier public.privacy_tier not null default 'P1_DERIVED_PRIVATE',
  title text not null,
  description text,
  status public.commitment_status not null default 'suggested',
  certainty text not null check (certainty in ('confirmed', 'likely', 'ambiguous')),
  responsible_party text not null check (responsible_party in ('user', 'other', 'shared', 'unknown')),
  due_at timestamptz,
  due_date date,
  due_semantics text not null check (due_semantics in ('explicit_timestamp', 'explicit_date', 'relative_phrase', 'inferred_date', 'none')),
  due_phrase text,
  urgency text not null default 'normal' check (urgency in ('critical', 'high', 'normal', 'low')),
  importance text not null default 'normal' check (importance in ('high', 'normal', 'low')),
  next_action text not null,
  repair_action text,
  waiting_on text,
  follow_up_at timestamptz,
  origin_type text not null check (origin_type in ('manual', 'extracted', 'imported')),
  source_summary text,
  model_run_id uuid references public.agent_runs(id) on delete set null,
  completed_at timestamptz,
  dismissed_at timestamptz,
  version integer not null default 1 check (version > 0),
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint commitments_no_p0 check (privacy_tier <> 'P0_LOCAL_ONLY')
);

create table public.commitment_sources (
  user_id uuid not null references auth.users(id) on delete cascade,
  commitment_id uuid not null references public.commitments(id) on delete cascade,
  source_item_id uuid not null references public.source_items(id) on delete restrict,
  locator text,
  excerpt text,
  created_at timestamptz not null default now(),
  primary key (commitment_id, source_item_id)
);

create table public.ideas (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid not null references public.projects(id) on delete restrict,
  privacy_tier public.privacy_tier not null default 'P1_DERIVED_PRIVATE',
  working_title text not null,
  premise text not null,
  format text not null check (format in ('short_note', 'links_and_quotes', 'substantive_essay', 'book_lead', 'teaching', 'other')),
  status public.idea_status not null default 'proposed',
  distinctiveness_rationale text,
  evidence_strength text not null check (evidence_strength in ('weak', 'moderate', 'strong')),
  estimated_research_effort text not null check (estimated_research_effort in ('under_1_hour', '1_to_3_hours', 'half_day', 'multiple_days', 'unknown')),
  timeliness text,
  duplicate_of uuid references public.ideas(id) on delete set null,
  score_components jsonb not null default '{}'::jsonb,
  next_action text not null,
  target_publication_date date,
  feedback_reason text,
  model_run_id uuid references public.agent_runs(id) on delete set null,
  version integer not null default 1 check (version > 0),
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint ideas_no_p0 check (privacy_tier <> 'P0_LOCAL_ONLY')
);

create table public.idea_sources (
  user_id uuid not null references auth.users(id) on delete cascade,
  idea_id uuid not null references public.ideas(id) on delete cascade,
  source_item_id uuid not null references public.source_items(id) on delete restrict,
  relationship text not null default 'evidence' check (relationship in ('evidence', 'context', 'counterevidence', 'inspiration')),
  locator text,
  created_at timestamptz not null default now(),
  primary key (idea_id, source_item_id, relationship)
);

create table public.idea_relations (
  user_id uuid not null references auth.users(id) on delete cascade,
  idea_id uuid not null references public.ideas(id) on delete cascade,
  related_idea_id uuid not null references public.ideas(id) on delete cascade,
  relationship text not null check (relationship in ('duplicate', 'near_duplicate', 'related', 'supersedes')),
  rationale text,
  created_at timestamptz not null default now(),
  primary key (idea_id, related_idea_id, relationship),
  check (idea_id <> related_idea_id)
);

create table public.published_posts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid references public.projects(id) on delete set null,
  title text not null,
  url text,
  published_at timestamptz,
  summary text,
  content_hash text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.web_sources (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  url text not null,
  title text not null,
  author_or_publisher text,
  published_at timestamptz,
  source_type text not null check (source_type in ('primary', 'scholarship', 'reference', 'journalism', 'blog', 'repository', 'other')),
  opened_at timestamptz not null,
  relevance text,
  quality_note text,
  content_hash text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  unique (user_id, url)
);

create table public.research_dossiers (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  idea_id uuid not null references public.ideas(id) on delete cascade,
  agent_run_id uuid not null references public.agent_runs(id) on delete restrict,
  privacy_tier public.privacy_tier not null,
  status text not null check (status in ('complete', 'partial', 'insufficient_evidence', 'failed')),
  research_question text not null,
  scope_note text,
  queries jsonb not null default '[]'::jsonb,
  claims jsonb not null default '[]'::jsonb,
  contradictions jsonb not null default '[]'::jsonb,
  unresolved_questions jsonb not null default '[]'::jsonb,
  editorial_assessment text,
  budget jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  constraint research_dossiers_no_p0 check (privacy_tier <> 'P0_LOCAL_ONLY')
);

create table public.dossier_sources (
  user_id uuid not null references auth.users(id) on delete cascade,
  dossier_id uuid not null references public.research_dossiers(id) on delete cascade,
  web_source_id uuid not null references public.web_sources(id) on delete restrict,
  source_order integer not null default 0,
  created_at timestamptz not null default now(),
  primary key (dossier_id, web_source_id)
);

create table public.reports (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  report_type text not null check (report_type in ('morning_brief', 'editorial_review', 'weekly_digest', 'system_health')),
  user_local_date date,
  timezone text not null,
  revision integer not null default 1 check (revision > 0),
  generator_version text not null,
  freshness jsonb not null default '{}'::jsonb,
  headline_warning text,
  status text not null default 'generated' check (status in ('draft', 'generated', 'delivered', 'partial', 'failed')),
  opened_at timestamptz,
  acted_on_at timestamptz,
  created_at timestamptz not null default now(),
  unique (user_id, report_type, user_local_date, revision)
);

create table public.report_items (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  report_id uuid not null references public.reports(id) on delete cascade,
  kind text not null check (kind in ('schedule', 'must_do', 'needs_reply', 'repair', 'waiting', 'editorial', 'system_health')),
  sequence integer not null default 0,
  title text not null,
  rationale text not null,
  next_action text,
  due_at timestamptz,
  certainty text not null check (certainty in ('confirmed', 'likely', 'ambiguous', 'not_applicable')),
  deep_link text,
  source_refs jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  unique (report_id, kind, sequence)
);

create table public.agent_commands (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  requested_by_device_id uuid references public.devices(id) on delete set null,
  target_device_id uuid references public.devices(id) on delete cascade,
  command_type text not null check (command_type in (
    'SYNC_NOW', 'RUN_MORNING_BRIEF', 'RUN_LOCAL_INGESTION',
    'RUN_COMMITMENT_AUDIT', 'RUN_CLUSTER_UPDATE', 'PAUSE_AGENT_CLASS',
    'RESUME_AGENT_CLASS', 'CANCEL_RUN', 'REPROCESS_SOURCE_ITEM',
    'APPROVE_PRIVACY_PROMOTION', 'EXPORT_BUNDLE'
  )),
  payload jsonb not null default '{}'::jsonb,
  status public.command_status not null default 'queued',
  idempotency_key text not null,
  requested_at timestamptz not null default now(),
  expires_at timestamptz not null,
  claimed_at timestamptz,
  claimed_by_device_id uuid references public.devices(id) on delete set null,
  completed_at timestamptz,
  result_summary jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, idempotency_key),
  check (expires_at > requested_at)
);

create table public.feedback (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  entity_type text not null check (entity_type in ('commitment', 'idea', 'report_item', 'source_item', 'research_dossier', 'agent_run')),
  entity_id uuid not null,
  kind public.feedback_kind not null,
  note text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.sync_cursors (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  device_id uuid not null references public.devices(id) on delete cascade,
  connector text not null check (connector in ('desk_cloud', 'gmail', 'calendar', 'photos_import')),
  cursor text,
  state text not null default 'healthy' check (state in ('healthy', 'stale', 'resync_required', 'failed', 'not_configured')),
  as_of timestamptz,
  last_error_code text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (device_id, connector)
);

create table public.notification_log (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  device_id uuid references public.devices(id) on delete set null,
  report_id uuid references public.reports(id) on delete set null,
  channel text not null check (channel in ('apns', 'email')),
  category text not null check (category in ('routine_morning', 'critical_exception', 'manual_test')),
  provider_message_id text,
  status text not null check (status in ('queued', 'sent', 'delivered', 'failed', 'suppressed_budget')),
  error_code text,
  sent_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.privacy_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  source_item_id uuid references public.source_items(id) on delete set null,
  from_tier public.privacy_tier,
  to_tier public.privacy_tier not null,
  destination text,
  approved_by_device_id uuid references public.devices(id) on delete set null,
  reason text,
  created_at timestamptz not null default now(),
  check (to_tier <> 'P0_LOCAL_ONLY')
);

-- Query indexes
create index projects_user_active_idx on public.projects (user_id, active);
create index devices_user_last_seen_idx on public.devices (user_id, last_seen_at desc);
create index source_items_user_kind_updated_idx on public.source_items (user_id, kind, updated_at desc) where deleted_at is null;
create index source_items_user_hash_idx on public.source_items (user_id, content_hash) where content_hash is not null;
create index assets_source_idx on public.assets (source_item_id);
create index archive_pages_session_sequence_idx on public.archive_pages (archive_session_id, sequence);
create index commitments_user_status_due_idx on public.commitments (user_id, status, due_at) where deleted_at is null;
create index commitments_user_follow_up_idx on public.commitments (user_id, follow_up_at) where status = 'waiting';
create index ideas_user_status_updated_idx on public.ideas (user_id, status, updated_at desc) where deleted_at is null;
create index agent_runs_user_status_created_idx on public.agent_runs (user_id, status, created_at desc);
create index reports_user_date_idx on public.reports (user_id, user_local_date desc);
create index commands_target_status_idx on public.agent_commands (target_device_id, status, requested_at) where status = 'queued';
create index notification_user_date_idx on public.notification_log (user_id, created_at desc);

-- updated_at triggers
create trigger projects_set_updated_at before update on public.projects for each row execute function public.set_updated_at();
create trigger devices_set_updated_at before update on public.devices for each row execute function public.set_updated_at();
create trigger source_items_set_updated_at before update on public.source_items for each row execute function public.set_updated_at();
create trigger archive_sessions_set_updated_at before update on public.archive_sessions for each row execute function public.set_updated_at();
create trigger archive_pages_set_updated_at before update on public.archive_pages for each row execute function public.set_updated_at();
create trigger agent_runs_set_updated_at before update on public.agent_runs for each row execute function public.set_updated_at();
create trigger commitments_set_updated_at before update on public.commitments for each row execute function public.set_updated_at();
create trigger ideas_set_updated_at before update on public.ideas for each row execute function public.set_updated_at();
create trigger published_posts_set_updated_at before update on public.published_posts for each row execute function public.set_updated_at();
create trigger agent_commands_set_updated_at before update on public.agent_commands for each row execute function public.set_updated_at();
create trigger sync_cursors_set_updated_at before update on public.sync_cursors for each row execute function public.set_updated_at();

-- Row Level Security. Every table includes user_id so one policy template can be applied.
do $$
declare
  table_name text;
begin
  foreach table_name in array array[
    'projects', 'devices', 'source_items', 'project_source_items', 'assets',
    'ocr_runs', 'transcription_revisions', 'archive_sessions', 'archive_pages',
    'agent_runs', 'commitments', 'commitment_sources', 'ideas', 'idea_sources',
    'idea_relations', 'published_posts', 'web_sources', 'research_dossiers',
    'dossier_sources', 'reports', 'report_items', 'agent_commands', 'feedback',
    'sync_cursors', 'notification_log', 'privacy_events'
  ]
  loop
    execute format('alter table public.%I enable row level security', table_name);
    execute format(
      'create policy owner_all on public.%I for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id)',
      table_name
    );
  end loop;
end;
$$;

revoke all on all tables in schema public from anon;
grant usage on schema public to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table public.devices;
    alter publication supabase_realtime add table public.agent_runs;
    alter publication supabase_realtime add table public.agent_commands;
    alter publication supabase_realtime add table public.reports;
  end if;
exception
  when duplicate_object then null;
end;
$$;
