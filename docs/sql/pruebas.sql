-- Se ejecuta después de reglas.sql, en una base vacía. Se detiene en el primer fallo.
\set ON_ERROR_STOP on
create function debe_fallar(p_sql text, p_texto text) returns void language plpgsql as $$
begin
  begin execute p_sql;
  exception when others then
    if sqlerrm ilike '%' || p_texto || '%' then raise notice 'ok   %', p_texto; return; end if;
    raise exception 'Falló por otro motivo: %', sqlerrm;
  end;
  raise exception 'Debía fallar: %', p_texto;
end $$;
create function igual(p_que text, a anyelement, b anyelement) returns void language plpgsql as $$
begin
  if a is distinct from b then raise exception '%: salió % y se esperaba %', p_que, a, b; end if;
  raise notice 'ok   % = %', p_que, a;
end $$;

-- Meses o fracción
select igual('vence hoy', meses_mora('2026-12-10', '2026-12-10'), 0);
select igual('un día', meses_mora('2026-12-10', '2026-12-11'), 1);
select igual('un mes exacto', meses_mora('2026-11-10', '2026-12-10'), 1);
select igual('un mes y un día', meses_mora('2026-11-10', '2026-12-11'), 2);
select igual('cruza el año', meses_mora('2026-11-10', '2027-01-25'), 3);

insert into edificios values ('00000000-0000-0000-0000-00000000000a', 'Mirador'), ('00000000-0000-0000-0000-00000000000b', 'Otro');
insert into unidades values
 ('00000000-0000-0000-0000-000000000402', '00000000-0000-0000-0000-00000000000a', '402', 72),
 ('00000000-0000-0000-0000-000000000203', '00000000-0000-0000-0000-00000000000a', '203', 72),
 ('00000000-0000-0000-0000-000000000999', '00000000-0000-0000-0000-00000000000b', '101', 50);
insert into expensas (edificio_id, unidad_id, periodo, valor, vence)
select '00000000-0000-0000-0000-00000000000a', '00000000-0000-0000-0000-000000000402',
  date_trunc('month', hoy())::date - make_interval(months => n), 72, hoy() - make_interval(months => n) - interval '1 day'
from generate_series(1, 2) n;
insert into expensas (edificio_id, unidad_id, periodo, valor, vence)
values ('00000000-0000-0000-0000-00000000000a', '00000000-0000-0000-0000-000000000203', date_trunc('month', hoy()), 72, hoy() - 3);

set role dintel_app;
select set_config('app.edificio_id', '00000000-0000-0000-0000-00000000000a', false), set_config('app.rol', 'administracion', false);
select debe_fallar('select cargar_intereses(hoy())', 'Falta la tasa');
reset role;
insert into tasas values ('2020-01-01', 6.88);
set role dintel_app;
-- 402: dos expensas con 2 y 3 meses o fracción = 5 cargos; 203: 1 cargo
select igual('cargos', cargar_intereses(hoy()), 6);
select igual('repetir no duplica', cargar_intereses(hoy()), 0);
select igual('interés de 402', (select sum(saldo_interes(id)) from expensas where unidad_id = '00000000-0000-0000-0000-000000000402'), 2.05);

-- El vecino de 402 envía su comprobante
select set_config('app.rol', 'vecino', false), set_config('app.unidad_id', '00000000-0000-0000-0000-000000000402', false);
insert into pagos (id, edificio_id, unidad_id, monto, referencia, fecha_pago) values
 ('00000000-0000-0000-0000-0000000000c1', '00000000-0000-0000-0000-00000000000a', '00000000-0000-0000-0000-000000000402', 80, '7788991', hoy());
select igual('ve solo su unidad', (select count(*) from unidades), 1::bigint);
select igual('no ve la expensa ajena', (select count(*) from expensas where unidad_id = '00000000-0000-0000-0000-000000000203'), 0::bigint);
select igual('no ve informes', (select count(*) from informes), 0::bigint);
select debe_fallar($q$insert into pagos (edificio_id, unidad_id, monto, referencia, fecha_pago) values ('00000000-0000-0000-0000-00000000000a','00000000-0000-0000-0000-000000000203',1,'12345',hoy())$q$, 'row-level security');
select debe_fallar($q$insert into pagos (edificio_id, unidad_id, monto, referencia, fecha_pago, estado, revisado_por) values ('00000000-0000-0000-0000-00000000000a','00000000-0000-0000-0000-000000000402',1,'12345',hoy(),'registrado',gen_random_uuid())$q$, 'row-level security');
select debe_fallar($q$select registrar_pago('00000000-0000-0000-0000-0000000000c1','00000000-0000-0000-0000-000000000402',gen_random_uuid())$q$, 'Solo la administración');

-- La administración lo registra: 2,05 de interés y 77,95 de capital
select set_config('app.rol', 'administracion', false), set_config('app.unidad_id', '', false);
select igual('registrado', (select estado from registrar_pago('00000000-0000-0000-0000-0000000000c1', '00000000-0000-0000-0000-000000000402', gen_random_uuid())), 'registrado');
select igual('a interés', (select sum(monto) from aplicaciones where concepto = 'interes'), 2.05);
select igual('a capital', (select sum(monto) from aplicaciones where concepto = 'capital'), 77.95);
select igual('la más antigua queda en cero', (select saldo_capital(id) from expensas where unidad_id = '00000000-0000-0000-0000-000000000402' order by periodo limit 1), 0.00);
select debe_fallar($q$select registrar_pago('00000000-0000-0000-0000-0000000000c1','00000000-0000-0000-0000-000000000402',gen_random_uuid())$q$, 'ya fue revisado');
insert into pagos (id, edificio_id, unidad_id, monto, referencia, fecha_pago) values
 ('00000000-0000-0000-0000-0000000000c2', '00000000-0000-0000-0000-00000000000a', '00000000-0000-0000-0000-000000000203', 80, '7788991', hoy()),
 ('00000000-0000-0000-0000-0000000000c3', '00000000-0000-0000-0000-00000000000a', null, 80, '7788992', hoy());
select debe_fallar($q$select registrar_pago('00000000-0000-0000-0000-0000000000c2','00000000-0000-0000-0000-000000000203',gen_random_uuid())$q$, 'ya se registró');
select igual('saldo a favor', (select a_favor from registrar_pago('00000000-0000-0000-0000-0000000000c3', '00000000-0000-0000-0000-000000000203', gen_random_uuid())), 7.59);
select debe_fallar($q$update pagos set monto = 1 where id = '00000000-0000-0000-0000-0000000000c1'$q$, 'no se modifica');
select debe_fallar('delete from aplicaciones', 'denied');
select igual('informe sin la unidad ajena', (select jsonb_array_length(contenido) from emitir_informe(date_trunc('month', hoy())::date, gen_random_uuid())), 2);
select debe_fallar($q$select emitir_informe(date_trunc('month', hoy())::date, gen_random_uuid())$q$, 'duplicate');
select set_config('app.edificio_id', '00000000-0000-0000-0000-00000000000b', false);
select igual('otro edificio no ve pagos', (select count(*) from pagos), 0::bigint);
reset role;
