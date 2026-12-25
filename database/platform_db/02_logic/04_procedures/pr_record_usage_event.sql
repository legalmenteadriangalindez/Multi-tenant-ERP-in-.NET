-- Registra una medición con una clave de idempotencia obligatoria.
CREATE PROCEDURE public.pr_record_usage_event(
  IN p_tenant_id uuid, IN p_metric_id uuid, IN p_quantity numeric,
  IN p_occurred_at timestamptz, IN p_source_code text, IN p_idempotency_key text,
  IN p_attributes jsonb, IN p_actor_user_id uuid, INOUT p_event_id uuid
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,public,pg_temp
AS $p$ DECLARE existing public.usage_events%ROWTYPE;
BEGIN
  PERFORM authn.fn_assert_actor(p_actor_user_id);
  PERFORM authn.fn_assert_permission('pr_record_usage_event');
  IF p_tenant_id IS NULL OR p_tenant_id IS DISTINCT FROM authn.fn_tenant_id() THEN
    RAISE EXCEPTION 'Tenant no autorizado' USING ERRCODE='42501';
  END IF;
  IF p_metric_id IS NULL OR p_quantity IS NULL OR p_quantity<0 OR
     p_occurred_at IS NULL OR nullif(btrim(p_source_code),'') IS NULL OR
     length(p_source_code)>80 OR nullif(btrim(p_idempotency_key),'') IS NULL OR
     length(p_idempotency_key)>160 OR p_attributes IS NULL OR
     jsonb_typeof(p_attributes)<>'object' OR p_quantity<>round(p_quantity,6) THEN
    RAISE EXCEPTION 'Medición inválida' USING ERRCODE='22023';
  END IF;
  INSERT INTO public.usage_events(tenant_id,metric_id,quantity,occurred_at,source_code,idempotency_key,event_attributes)
    VALUES(p_tenant_id,p_metric_id,p_quantity,p_occurred_at,p_source_code,p_idempotency_key,p_attributes)
    ON CONFLICT (tenant_id,metric_id,idempotency_key) WHERE idempotency_key IS NOT NULL
    DO NOTHING RETURNING id INTO p_event_id;
  IF p_event_id IS NULL THEN
    SELECT * INTO STRICT existing FROM public.usage_events
      WHERE tenant_id=p_tenant_id AND metric_id=p_metric_id AND idempotency_key=p_idempotency_key;
    IF (existing.quantity,existing.occurred_at,existing.source_code,existing.event_attributes)
       IS DISTINCT FROM (p_quantity,p_occurred_at,p_source_code,p_attributes) THEN
      RAISE EXCEPTION 'Clave de idempotencia reutilizada con datos distintos' USING ERRCODE='23505';
    END IF;
    p_event_id:=existing.id;
  END IF;
END $p$;
