# RLS en PLATFORM_DB

No se habilita RLS global en esta versión. PLATFORM_DB es el plano de control y sus operaciones son multi-tenant por naturaleza; la API debe aplicar permisos de plataforma y tenant mediante RBAC. Antes de habilitar RLS se debe definir un modelo explícito que distinga operaciones de soporte/plataforma de operaciones realizadas por propietarios y miembros de tenant.
