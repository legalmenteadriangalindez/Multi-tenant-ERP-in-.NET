CREATE OR REPLACE FUNCTION public.fn_read_branch_by_id(
    p_tenant_id UUID, p_company_id BIGINT, p_branch_id BIGINT
)
RETURNS SETOF public.branches
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public, pg_temp
AS $function$
BEGIN
    PERFORM public.assert_company_scope(p_tenant_id, p_company_id);

    IF p_company_id IS NULL THEN
        RAISE EXCEPTION 'p_company_id es obligatorio para consultar sucursales'
            USING ERRCODE = '22023';
    END IF;
    RETURN QUERY
    SELECT record.*
    FROM public.branches AS record
    WHERE record.tenant_id = p_tenant_id AND record.company_id = p_company_id AND record.id = p_branch_id;
END;
$function$;
