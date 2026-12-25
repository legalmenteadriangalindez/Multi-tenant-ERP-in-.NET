CREATE OR REPLACE FUNCTION public.fn_search_companies(
    p_tenant_id UUID,
    p_search_text TEXT,
    p_page_size INTEGER DEFAULT 50,
    p_page_number INTEGER DEFAULT 1
)
RETURNS SETOF public.companies
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public, pg_temp
AS $function$
BEGIN
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF NULLIF(BTRIM(p_search_text), '') IS NULL THEN
        RAISE EXCEPTION 'p_search_text es obligatorio para una búsqueda'
            USING ERRCODE = '22023';
    END IF;

    IF p_page_size IS NULL OR p_page_size NOT BETWEEN 1 AND 200 THEN
        RAISE EXCEPTION 'p_page_size debe estar entre 1 y 200'
            USING ERRCODE = '22023';
    END IF;

    IF p_page_number IS NULL OR p_page_number < 1 THEN
        RAISE EXCEPTION 'p_page_number debe ser mayor o igual a 1'
            USING ERRCODE = '22023';
    END IF;

    RETURN QUERY
    SELECT record.*
    FROM public.companies AS record
    WHERE record.tenant_id = p_tenant_id
      AND (record.company_code ILIKE '%' || BTRIM(p_search_text) || '%' OR record.legal_name ILIKE '%' || BTRIM(p_search_text) || '%' OR COALESCE(record.trade_name, '') ILIKE '%' || BTRIM(p_search_text) || '%')
    ORDER BY record.company_code, record.id
    LIMIT p_page_size
    OFFSET ((p_page_number::BIGINT - 1) * p_page_size::BIGINT);
END;
$function$;
