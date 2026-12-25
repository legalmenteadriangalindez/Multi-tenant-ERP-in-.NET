-- Vinculaciones administradas por un canal protegido.
CREATE TABLE authn.principals (
  login_name name NOT NULL,
  actor_user_id uuid NOT NULL,
  tenant_id uuid NOT NULL,
  tenant_membership_id uuid NOT NULL,
  enabled boolean NOT NULL DEFAULT true
);
CREATE TABLE authn.permissions (
  login_name name NOT NULL,
  permission_code text NOT NULL
);
