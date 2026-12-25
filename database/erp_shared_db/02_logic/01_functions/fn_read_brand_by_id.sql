CREATE OR REPLACE FUNCTION public.fn_read_brand_by_id(
    p_tenant_id UUID, p_brand_id BIGINT
)
RETURNS SETOF public.brands
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public, pg_temp
AS $function$
BEGIN
    PERFORM public.assert_tenant_context(p_tenant_id);
    RETURN QUERY
    SELECT record.*
    FROM public.brands AS record
    WHERE record.tenant_id = p_tenant_id AND record.id = p_brand_id;
END;
$function$;
