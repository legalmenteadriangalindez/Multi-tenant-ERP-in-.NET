CREATE OR REPLACE FUNCTION public.fn_read_category_by_id(
    p_tenant_id UUID, p_category_id BIGINT
)
RETURNS SETOF public.categories
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public, pg_temp
AS $function$
BEGIN
    PERFORM public.assert_tenant_context(p_tenant_id);
    RETURN QUERY
    SELECT record.*
    FROM public.categories AS record
    WHERE record.tenant_id = p_tenant_id AND record.id = p_category_id;
END;
$function$;
