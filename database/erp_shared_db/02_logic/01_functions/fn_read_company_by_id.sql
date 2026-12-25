CREATE OR REPLACE FUNCTION public.fn_read_company_by_id(
    p_tenant_id UUID, p_company_id BIGINT
)
RETURNS SETOF public.companies
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public, pg_temp
AS $function$
BEGIN
    PERFORM public.assert_company_scope(p_tenant_id, p_company_id);
    RETURN QUERY
    SELECT record.*
    FROM public.companies AS record
    WHERE record.tenant_id = p_tenant_id AND record.id = p_company_id;
END;
$function$;
