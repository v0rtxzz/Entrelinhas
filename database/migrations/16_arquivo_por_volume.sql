-- =====================================================================
-- ENTRELINHAS · 16 · ARQUIVO, PROGRESSO E GRIFOS POR VOLUME
-- ---------------------------------------------------------------------
-- Numa série, a pessoa envia o arquivo de um volume por vez
-- (<usuario>/<livro>-v<numero>.json). O ponto da leitura e os grifos
-- passam a ser de cada volume. Volume 0 = obra única (nada muda nela).
-- Rode depois da 15. Pode rodar mais de uma vez.
-- =====================================================================
alter table public.progresso_leitura add column if not exists volume smallint not null default 0;
alter table public.grifos            add column if not exists volume smallint not null default 0;

alter table public.progresso_leitura drop constraint if exists progresso_volume_valido;
alter table public.progresso_leitura add constraint progresso_volume_valido check (volume between 0 and 999);
alter table public.grifos drop constraint if exists grifos_volume_valido;
alter table public.grifos add constraint grifos_volume_valido check (volume between 0 and 999);

alter table public.progresso_leitura drop constraint if exists progresso_leitura_pkey;
alter table public.progresso_leitura add constraint progresso_leitura_pkey primary key (usuario_id, livro_id, volume);

comment on column public.progresso_leitura.volume is 'Volume da série. 0 = obra única.';
comment on column public.grifos.volume is 'Volume da série. 0 = obra única.';
