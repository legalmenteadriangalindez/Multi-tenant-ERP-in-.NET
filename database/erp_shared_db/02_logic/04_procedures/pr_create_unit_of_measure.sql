CREATE OR REPLACE PROCEDURE public.pr_create_unit_of_measure(
    IN p_tenant_id UUID,
    IN p_unit_code VARCHAR(20),
    IN p_name VARCHAR(100),
    IN p_symbol VARCHAR(20),
    IN p_dimension VARCHAR(30),
    IN p_decimal_precision SMALLINT,
    IN p_status VARCHAR(20),
    IN p_actor_user_id UUID,
    OUT p_unit_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_create_unit_of_measure');
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF NULLIF(btrim(p_unit_code), '') IS NULL
       OR NULLIF(btrim(p_name), '') IS NULL
       OR NULLIF(btrim(p_symbol), '') IS NULL
       OR NULLIF(btrim(p_dimension), '') IS NULL
       OR NULLIF(btrim(p_status), '') IS NULL
       OR p_decimal_precision IS NULL
       OR p_decimal_precision < 0 THEN
        RAISE EXCEPTION 'Los datos de la unidad de medida no son válidos'
            USING ERRCODE = '22023';
    END IF;

    INSERT INTO public.units_of_measure (
        tenant_id, unit_code, name, symbol, dimension,
        decimal_precision, status, created_by_user_id
    )
    VALUES (
        p_tenant_id,
        upper(btrim(p_unit_code)),
        btrim(p_name),
        btrim(p_symbol),
        upper(btrim(p_dimension)),
        p_decimal_precision,
        lower(btrim(p_status)),
        p_actor_user_id
    )
    RETURNING id INTO p_unit_id;
END;
$procedure$;
