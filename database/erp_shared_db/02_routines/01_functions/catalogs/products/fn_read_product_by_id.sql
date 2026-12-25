CREATE OR REPLACE FUNCTION public.fn_read_product_by_id(
    p_tenant_id UUID, p_company_id BIGINT, p_product_id BIGINT
)
RETURNS SETOF public.products
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public, pg_temp
AS $function$
BEGIN
    PERFORM public.assert_company_scope(p_tenant_id, p_company_id);
    RETURN QUERY
    SELECT record.*
    FROM public.products AS record
    WHERE record.tenant_id = p_tenant_id AND (record.company_id IS NULL OR record.company_id = p_company_id) AND record.id = p_product_id;
END;
$function$;
