CREATE OR REPLACE FUNCTION public.assert_company_scope(
    p_tenant_id UUID,
    p_company_id BIGINT
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public, pg_temp
AS $function$
BEGIN
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF p_company_id IS NULL THEN
        RETURN;
    END IF;

    PERFORM 1
    FROM public.companies AS company
    WHERE company.tenant_id = p_tenant_id
      AND company.id = p_company_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La empresa % no existe dentro del tenant indicado', p_company_id
            USING ERRCODE = '23503';
    END IF;
END;
$function$;

REVOKE ALL ON FUNCTION public.assert_company_scope(UUID, BIGINT) FROM PUBLIC;
