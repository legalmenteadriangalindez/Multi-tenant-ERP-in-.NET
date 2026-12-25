CREATE OR REPLACE PROCEDURE public.pr_create_unit_conversion(
    IN p_tenant_id UUID,
    IN p_from_unit_id BIGINT,
    IN p_to_unit_id BIGINT,
    IN p_conversion_factor NUMERIC(20, 10),
    IN p_valid_during DATERANGE,
    IN p_is_exact BOOLEAN,
    IN p_actor_user_id UUID,
    OUT p_conversion_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_from_dimension VARCHAR(30);
    v_to_dimension VARCHAR(30);
    v_from_status VARCHAR(20);
    v_to_status VARCHAR(20);
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_create_unit_conversion');
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF p_from_unit_id IS NULL OR p_to_unit_id IS NULL
       OR p_conversion_factor IS NULL OR p_conversion_factor <= 0
       OR p_from_unit_id = p_to_unit_id THEN
        RAISE EXCEPTION 'Las unidades deben ser distintas y el factor debe ser mayor que cero'
            USING ERRCODE = '22023';
    END IF;

    IF p_valid_during IS NOT NULL AND isempty(p_valid_during) THEN
        RAISE EXCEPTION 'El rango de vigencia no puede estar vacío'
            USING ERRCODE = '22023';
    END IF;

    SELECT dimension, status
      INTO v_from_dimension, v_from_status
      FROM public.units_of_measure
     WHERE tenant_id = p_tenant_id
       AND id = p_from_unit_id
     FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La unidad de origen no existe en el tenant actual'
            USING ERRCODE = '23503';
    END IF;

    SELECT dimension, status
      INTO v_to_dimension, v_to_status
      FROM public.units_of_measure
     WHERE tenant_id = p_tenant_id
       AND id = p_to_unit_id
     FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La unidad de destino no existe en el tenant actual'
            USING ERRCODE = '23503';
    END IF;

    IF lower(v_from_status) <> 'active' OR lower(v_to_status) <> 'active' THEN
        RAISE EXCEPTION 'Solo se pueden crear conversiones entre unidades activas'
            USING ERRCODE = '23514';
    END IF;

    IF upper(btrim(v_from_dimension)) <> upper(btrim(v_to_dimension)) THEN
        RAISE EXCEPTION 'Las unidades de origen y destino deben compartir dimensión física'
            USING ERRCODE = '23514';
    END IF;

    INSERT INTO public.unit_conversions (
        tenant_id, from_unit_id, to_unit_id, conversion_factor,
        valid_during, is_exact, created_by_user_id
    )
    VALUES (
        p_tenant_id, p_from_unit_id, p_to_unit_id, p_conversion_factor,
        p_valid_during, COALESCE(p_is_exact, TRUE), p_actor_user_id
    )
    RETURNING id INTO p_conversion_id;
END;
$procedure$;
