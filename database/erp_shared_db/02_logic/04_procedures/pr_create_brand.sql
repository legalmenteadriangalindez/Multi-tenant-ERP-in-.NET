CREATE OR REPLACE PROCEDURE public.pr_create_brand(
    IN p_tenant_id UUID,
    IN p_name VARCHAR(160),
    IN p_status VARCHAR(20),
    IN p_brand_code VARCHAR(40),
    IN p_description TEXT,
    IN p_website_url TEXT,
    IN p_actor_user_id UUID,
    OUT p_brand_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_website_url TEXT;
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_create_brand');
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF NULLIF(btrim(p_name), '') IS NULL
       OR NULLIF(btrim(p_status), '') IS NULL THEN
        RAISE EXCEPTION 'Nombre y estado de marca son obligatorios'
            USING ERRCODE = '22023';
    END IF;

    v_website_url := NULLIF(btrim(p_website_url), '');

    IF v_website_url IS NOT NULL
       AND v_website_url !~* '^https?://[^[:space:]]+$' THEN
        RAISE EXCEPTION 'website_url debe ser una URL HTTP o HTTPS válida en formato básico'
            USING ERRCODE = '22023';
    END IF;

    INSERT INTO public.brands (
        tenant_id, brand_code, name, description, website_url,
        status, created_by_user_id
    )
    VALUES (
        p_tenant_id,
        NULLIF(upper(btrim(p_brand_code)), ''),
        btrim(p_name),
        NULLIF(btrim(p_description), ''),
        v_website_url,
        lower(btrim(p_status)),
        p_actor_user_id
    )
    RETURNING id INTO p_brand_id;
END;
$procedure$;
