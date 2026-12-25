-- Dintel · reglas críticas de la base. Propuesta probada en PostgreSQL 16.
-- El servidor abre cada transacción con set_config(..., true) para:
--   app.edificio_id, app.rol ('administracion' | 'vecino') y app.unidad_id (solo vecinos)
create role dintel_app nologin;

create function mi_edificio() returns uuid language sql stable as
$$ select nullif(current_setting('app.edificio_id', true), '')::uuid $$;
create function mi_unidad() returns uuid language sql stable as
$$ select nullif(current_setting('app.unidad_id', true), '')::uuid $$;
create function es_admin() returns boolean language sql stable as
$$ select coalesce(current_setting('app.rol', true), '') = 'administracion' $$;
create function hoy() returns date language sql stable as
$$ select (now() at time zone 'America/Guayaquil')::date $$;

create table edificios (id uuid primary key default gen_random_uuid(), nombre text not null);
create table unidades (
  id uuid primary key default gen_random_uuid(),
  edificio_id uuid not null references edificios(id),
  codigo text not null,
  alicuota numeric(10,2) not null check (alicuota > 0),
  unique (edificio_id, codigo),
  unique (id, edificio_id)
);
-- Tasa activa referencial del Banco Central. Se carga con su fecha; nunca se edita.
create table tasas (desde date primary key, anual numeric(6,3) not null check (anual between 0 and 40));
create table expensas (
  id uuid primary key default gen_random_uuid(),
  edificio_id uuid not null,
  unidad_id uuid not null,
  periodo date not null check (extract(day from periodo) = 1),
  valor numeric(10,2) not null check (valor > 0),
  vence date not null,
  unique (unidad_id, periodo),
  unique (id, edificio_id),
  foreign key (unidad_id, edificio_id) references unidades (id, edificio_id)
);
-- Un cargo por cada mes o fracción, con la tasa y el saldo de ese momento.
create table intereses (
  id uuid primary key default gen_random_uuid(),
  edificio_id uuid not null,
  expensa_id uuid not null,
  mes_n int not null check (mes_n > 0),
  tasa numeric(6,3) not null,
  base numeric(10,2) not null,
  valor numeric(10,2) not null,
  unique (expensa_id, mes_n),
  foreign key (expensa_id, edificio_id) references expensas (id, edificio_id)
);
create table pagos (
  id uuid primary key default gen_random_uuid(),
  edificio_id uuid not null,
  unidad_id uuid,                         -- vacío hasta identificar de quién es
  monto numeric(10,2) not null check (monto > 0),
  referencia text not null check (referencia ~ '^[0-9]{5,16}$'),
  fecha_pago date not null,
  estado text not null default 'en_revision'
    check (estado in ('en_revision', 'registrado', 'rechazado')),
  a_favor numeric(10,2) not null default 0,
  revisado_por uuid,
  revisado_en timestamptz,
  motivo text,
  check (estado <> 'registrado' or (unidad_id is not null and revisado_por is not null)),
  check (estado <> 'rechazado' or motivo is not null),
  unique (id, edificio_id),
  foreign key (unidad_id, edificio_id) references unidades (id, edificio_id)
);
create unique index referencia_una_sola_vez on pagos (edificio_id, referencia) where estado = 'registrado';
create table aplicaciones (
  id uuid primary key default gen_random_uuid(),
  edificio_id uuid not null,
  pago_id uuid not null,
  expensa_id uuid not null,
  concepto text not null check (concepto in ('interes', 'capital')),
  monto numeric(10,2) not null check (monto > 0),
  foreign key (pago_id, edificio_id) references pagos (id, edificio_id),
  foreign key (expensa_id, edificio_id) references expensas (id, edificio_id)
);
create table informes (
  id uuid primary key default gen_random_uuid(),
  edificio_id uuid not null references edificios(id),
  periodo date not null,
  corte date not null,
  contenido jsonb not null,
  emitido_por uuid not null,
  emitido_en timestamptz not null default now(),
  unique (edificio_id, periodo)
);

-- Meses o fracción: un día de atraso ya cuenta como un mes.
create function meses_mora(p_vence date, p_corte date) returns int language sql immutable as $$
  select case when p_corte <= p_vence then 0 else
    (extract(year from age(p_corte, p_vence)) * 12 + extract(month from age(p_corte, p_vence)))::int
    + (extract(day from age(p_corte, p_vence)) > 0)::int end
$$;
create function saldo_capital(p_expensa uuid) returns numeric language sql stable as $$
  select e.valor - coalesce((select sum(a.monto) from aplicaciones a
    where a.expensa_id = e.id and a.concepto = 'capital'), 0)
  from expensas e where e.id = p_expensa
$$;
create function saldo_interes(p_expensa uuid) returns numeric language sql stable as $$
  select coalesce((select sum(valor) from intereses where expensa_id = p_expensa), 0)
       - coalesce((select sum(monto) from aplicaciones where expensa_id = p_expensa and concepto = 'interes'), 0)
$$;

-- Corre cada día. Repetirla no duplica cargos.
create function cargar_intereses(p_corte date) returns int language plpgsql as $$
declare v_n int;
begin
  if exists (select 1 from expensas e where e.edificio_id = mi_edificio() and e.vence < p_corte
      and saldo_capital(e.id) > 0 and not exists (select 1 from tasas t where t.desde <= e.vence + 1)) then
    raise exception 'Falta la tasa del Banco Central para una fecha vencida';
  end if;
  insert into intereses (edificio_id, expensa_id, mes_n, tasa, base, valor)
  select e.edificio_id, e.id, n, t.anual, s.saldo, round(s.saldo * t.anual / 1200, 2)
  from expensas e
  cross join lateral (select saldo_capital(e.id) as saldo) s
  cross join lateral generate_series(1, meses_mora(e.vence, p_corte)) n
  cross join lateral (select anual from tasas
    where desde <= (e.vence + make_interval(months => n - 1))::date + 1
    order by desde desc limit 1) t
  where e.edificio_id = mi_edificio() and s.saldo > 0
  on conflict (expensa_id, mes_n) do nothing;
  get diagnostics v_n = row_count;
  return v_n;
end $$;

-- Registra un pago: primero intereses, luego expensas; dentro de cada grupo, lo más antiguo.
create function registrar_pago(p_pago uuid, p_unidad uuid, p_usuario uuid) returns pagos
language plpgsql as $$
declare p pagos; e record; v_queda numeric; v numeric;
begin
  if not es_admin() then raise exception 'Solo la administración registra pagos'; end if;
  perform 1 from unidades where id = p_unidad and edificio_id = mi_edificio() for update;
  if not found then raise exception 'La unidad no existe'; end if;
  select * into p from pagos where id = p_pago and edificio_id = mi_edificio() for update;
  if not found or p.estado <> 'en_revision' then raise exception 'Ese comprobante ya fue revisado'; end if;
  if exists (select 1 from pagos where edificio_id = mi_edificio() and referencia = p.referencia and estado = 'registrado') then
    raise exception 'Esa referencia ya se registró';
  end if;
  perform cargar_intereses(hoy());
  v_queda := p.monto;
  for e in select id from expensas where unidad_id = p_unidad order by periodo loop
    v := least(v_queda, saldo_interes(e.id));
    if v > 0 then
      insert into aplicaciones (edificio_id, pago_id, expensa_id, concepto, monto)
      values (p.edificio_id, p.id, e.id, 'interes', v);
      v_queda := v_queda - v;
    end if;
  end loop;
  for e in select id from expensas where unidad_id = p_unidad order by periodo loop
    v := least(v_queda, saldo_capital(e.id));
    if v > 0 then
      insert into aplicaciones (edificio_id, pago_id, expensa_id, concepto, monto)
      values (p.edificio_id, p.id, e.id, 'capital', v);
      v_queda := v_queda - v;
    end if;
  end loop;
  update pagos set estado = 'registrado', unidad_id = p_unidad, a_favor = v_queda,
    revisado_por = p_usuario, revisado_en = now()
  where id = p.id returning * into p;
  return p;
end $$;

-- Lo registrado y lo emitido no se cambia. Un error se corrige con un asiento nuevo.
create function no_se_edita() returns trigger language plpgsql as $$
begin
  if tg_table_name = 'pagos' and tg_op = 'UPDATE' and old.estado = 'en_revision' then return new; end if;
  raise exception 'Este registro no se modifica';
end $$;
create trigger pagos_fijos before update or delete on pagos for each row execute function no_se_edita();
create trigger aplicaciones_fijas before update or delete on aplicaciones for each row execute function no_se_edita();
create trigger intereses_fijos before update or delete on intereses for each row execute function no_se_edita();
create trigger informes_fijos before update or delete on informes for each row execute function no_se_edita();

-- Informe mensual: por código de unidad, sin nombres.
create function emitir_informe(p_periodo date, p_usuario uuid) returns informes
language plpgsql as $$
declare i informes;
begin
  if not es_admin() then raise exception 'Solo la administración emite el informe'; end if;
  insert into informes (edificio_id, periodo, corte, contenido, emitido_por)
  select mi_edificio(), p_periodo, hoy(), coalesce(jsonb_agg(jsonb_build_object('codigo', u.codigo,
      'vencidas', v.n, 'desde', v.desde, 'capital', v.capital) order by u.codigo), '[]'), p_usuario
  from unidades u cross join lateral (
    select count(*) as n, min(periodo) as desde, coalesce(sum(saldo_capital(id)), 0) as capital
    from expensas where unidad_id = u.id and vence < hoy() and saldo_capital(id) > 0) v
  where u.edificio_id = mi_edificio()
  returning * into i;
  return i;
end $$;

alter table edificios enable row level security;
create policy el_mio on edificios for select using (id = mi_edificio());
alter table tasas enable row level security;
create policy lectura on tasas for select using (true);
alter table unidades enable row level security;
create policy por_rol on unidades using (edificio_id = mi_edificio() and (es_admin() or id = mi_unidad()))
  with check (edificio_id = mi_edificio() and es_admin());
alter table expensas enable row level security;
create policy por_rol on expensas using (edificio_id = mi_edificio() and (es_admin() or unidad_id = mi_unidad()))
  with check (edificio_id = mi_edificio() and es_admin());
alter table intereses enable row level security;
create policy por_rol on intereses using (edificio_id = mi_edificio() and
  (es_admin() or exists (select 1 from expensas e where e.id = expensa_id and e.unidad_id = mi_unidad())))
  with check (edificio_id = mi_edificio() and es_admin());
alter table aplicaciones enable row level security;
create policy por_rol on aplicaciones using (edificio_id = mi_edificio() and
  (es_admin() or exists (select 1 from expensas e where e.id = expensa_id and e.unidad_id = mi_unidad())))
  with check (edificio_id = mi_edificio() and es_admin());
alter table informes enable row level security;
create policy solo_admin on informes using (edificio_id = mi_edificio() and es_admin());
alter table pagos enable row level security;
create policy ver on pagos for select using (edificio_id = mi_edificio() and (es_admin() or unidad_id = mi_unidad()));
create policy enviar on pagos for insert with check (edificio_id = mi_edificio() and estado = 'en_revision'
  and (es_admin() or unidad_id = mi_unidad()));
create policy revisar on pagos for update using (edificio_id = mi_edificio() and es_admin());

grant usage on schema public to dintel_app;
grant select on all tables in schema public to dintel_app;
grant insert on unidades, expensas, intereses, pagos, aplicaciones, informes to dintel_app;
grant update on unidades, pagos to dintel_app;
-- Sin permiso de borrado, y las tasas las carga una tarea aparte.
