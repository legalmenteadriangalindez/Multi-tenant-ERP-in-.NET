CREATE OR REPLACE FUNCTION public.fn_read_business_partner_by_id(
    p_tenant_id UUID, p_company_id BIGINT, p_business_partner_id BIGINT
)
RETURNS SETOF public.business_partners
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public, pg_temp
AS $function$
BEGIN
    PERFORM public.assert_company_scope(p_tenant_id, p_company_id);
    RETURN QUERY
    SELECT record.*
    FROM public.business_partners AS record
    WHERE record.tenant_id = p_tenant_id AND (record.company_id IS NULL OR record.company_id = p_company_id) AND record.id = p_business_partner_id;
END;
$function$;
