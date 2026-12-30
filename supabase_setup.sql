-- JAY MOTOS: preparar Supabase (pegar y ejecutar en SQL Editor)
create extension if not exists vector;

create table if not exists public.documents_motos (id bigserial primary key, content text, metadata jsonb, embedding vector(768));
alter table public.documents_motos enable row level security;
create or replace function public.match_documents_motos(query_embedding vector(768), match_count int default null, filter jsonb default '{}') returns table (id bigint, content text, metadata jsonb, similarity float) language plpgsql as $$ begin return query select documents_motos.id, documents_motos.content, documents_motos.metadata, 1 - (documents_motos.embedding <=> query_embedding) as similarity from documents_motos where documents_motos.metadata @> filter order by documents_motos.embedding <=> query_embedding limit match_count; end; $$;
grant all on table public.documents_motos to service_role;
grant usage, select on sequence public.documents_motos_id_seq to service_role;
grant execute on function public.match_documents_motos(vector, int, jsonb) to service_role;
