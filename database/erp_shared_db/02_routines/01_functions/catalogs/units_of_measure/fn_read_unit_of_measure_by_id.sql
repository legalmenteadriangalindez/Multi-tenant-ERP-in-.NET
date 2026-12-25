CREATE OR REPLACE FUNCTION public.fn_read_unit_of_measure_by_id(
    p_tenant_id UUID, p_unit_id BIGINT
)
RETURNS SETOF public.units_of_measure
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public, pg_temp
AS $function$
BEGIN
    PERFORM public.assert_tenant_context(p_tenant_id);
    RETURN QUERY
    SELECT record.*
    FROM public.units_of_measure AS record
    WHERE record.tenant_id = p_tenant_id AND record.id = p_unit_id;
END;
$function$;
