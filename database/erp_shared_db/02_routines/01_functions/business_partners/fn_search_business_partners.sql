CREATE OR REPLACE FUNCTION public.fn_search_business_partners(
    p_tenant_id UUID, p_company_id BIGINT,
    p_search_text TEXT,
    p_page_size INTEGER DEFAULT 50,
    p_page_number INTEGER DEFAULT 1
)
RETURNS SETOF public.business_partners
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public, pg_temp
AS $function$
BEGIN
    PERFORM public.assert_company_scope(p_tenant_id, p_company_id);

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
    FROM public.business_partners AS record
    WHERE record.tenant_id = p_tenant_id AND (record.company_id IS NULL OR record.company_id = p_company_id)
      AND (record.partner_code ILIKE '%' || BTRIM(p_search_text) || '%' OR COALESCE(record.legal_name, '') ILIKE '%' || BTRIM(p_search_text) || '%' OR COALESCE(record.trade_name, '') ILIKE '%' || BTRIM(p_search_text) || '%' OR concat_ws(' ', record.given_name, record.middle_name, record.family_name, record.second_family_name) ILIKE '%' || BTRIM(p_search_text) || '%')
    ORDER BY record.partner_code, record.id
    LIMIT p_page_size
    OFFSET ((p_page_number::BIGINT - 1) * p_page_size::BIGINT);
END;
$function$;
