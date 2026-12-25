-- Validación estructural de catálogo, sin modificar datos.
DO $v$ DECLARE n integer; BEGIN
 SELECT count(*) INTO n FROM pg_class c JOIN pg_namespace s ON s.oid=c.relnamespace WHERE s.nspname='public' AND c.relkind='r';
 IF n<>139 THEN RAISE EXCEPTION 'Número de tablas inesperado: %',n; END IF;
 SELECT count(*) INTO n FROM pg_constraint c JOIN pg_namespace s ON s.oid=c.connamespace WHERE s.nspname='public' AND c.contype='f';
 IF n<>309 THEN RAISE EXCEPTION 'Número de FK inesperado: %',n; END IF;
END $v$;
