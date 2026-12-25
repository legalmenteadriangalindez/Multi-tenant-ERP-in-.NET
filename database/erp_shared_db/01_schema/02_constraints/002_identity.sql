ALTER TABLE authn.principals ADD CONSTRAINT pk_principals PRIMARY KEY(login_name);
ALTER TABLE authn.permissions ADD CONSTRAINT pk_permissions PRIMARY KEY(login_name,permission_code);
ALTER TABLE authn.permissions ADD CONSTRAINT fk_permissions_principals FOREIGN KEY(login_name) REFERENCES authn.principals(login_name) ON DELETE CASCADE;
