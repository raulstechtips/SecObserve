# SecObserve

This Helm wrapper installs SecObserve and a dedicated CloudNativePG cluster.
It uses upstream SecObserve chart 2.0.0, application 1.68.0, and the organization
CNPG chart. The application uses one pod with frontend and backend containers.
PostgreSQL also stores the background task queue. Redis is not required.

## Security

`activeProfile` defaults to `prod`. `global.activeProfile` takes precedence.
The production profile rejects root containers, privilege escalation, added
capabilities, disabled security contexts, and unconfined seccomp. It allows
application ingress from Traefik and egress to cluster DNS, its database, and
public HTTPS endpoints. Public HTTPS egress excludes private, loopback, and
link-local IPv4 ranges.
The dev profile disables these NetworkPolicies and production validation, but
keeps the same container security settings.

The upstream chart does not expose a service account or token-mount setting.
This wrapper manages the namespace's `default` ServiceAccount with
`automountServiceAccountToken: false`. Use a dedicated namespace. Before the
first Helm install, adopt that existing account as shown below.

Database connections require TLS through `PGSSLMODE=require`. Dev CNPG uses its
operator-managed certificate; `cnpg-cluster.tls.enabled: false` disables the
wrapper's external certificate setup, not PostgreSQL TLS.

## Deployment prerequisites

The PR pipeline deploys release `secobserve` to namespace `secobserve` using
`charts/overrides.yaml`. Jenkins requires branch names in the form
`<type>/<KEY>-<number>[-text]`, for example
`feature/DEVSECOPS-218-secobserve`. Create the namespace before the pipeline runs:

```sh
kubectl --context dev-k3s create namespace secobserve
kubectl --context dev-k3s -n secobserve label serviceaccount default \
  app.kubernetes.io/managed-by=Helm --overwrite
kubectl --context dev-k3s -n secobserve annotate serviceaccount default \
  meta.helm.sh/release-name=secobserve \
  meta.helm.sh/release-namespace=secobserve --overwrite
kubectl --context dev-k3s -n secobserve patch serviceaccount default \
  --type=merge -p '{"automountServiceAccountToken":false}'
```

Provision the TLS Secret in that namespace. The chart generates the application
credentials. Do not put secret values in this repository or temporary files:

| Secret | Required keys |
| --- | --- |
| `dev-raulstechtips-tls` | `tls.crt`, `tls.key` |

CNPG creates `secobserve-cnpg-cluster-app`; do not create this database Secret
manually.

The dev application is served at `https://secobserve.dev.raulstechtips.dev`.
Traefik sends `/api/` and `/django-static/` to port 5000 and other requests
to port 3000. Local login uses username `admin` and the initial password
from `secobserve-secrets`.

## Production configuration and OIDC

Supply a production hostname, TLS Secret, backend `ALLOWED_HOSTS` and
`CORS_ALLOWED_ORIGINS`, frontend `API_BASE_URL`, and production CNPG storage,
certificate, and backup settings. Defaults are secure chart inputs, not a
complete production environment configuration.

OIDC is included upstream. Enable it with `secobserve.frontend.env` entries for
`OIDC_ENABLE`, `OIDC_AUTHORITY`, `OIDC_CLIENT_ID`, `OIDC_REDIRECT_URI`, and
`OIDC_POST_LOGOUT_REDIRECT_URI`. Set the corresponding authority, client ID,
and claim settings in `secobserve.backend.env`. Helm replaces these lists;
retain the API URL, allowed hosts, CORS origin, admin settings, and
`PGSSLMODE=require` when replacing them.

Set `networkPolicy.oidc.enabled: true` to allow backend access to the configured
OIDC ingress namespace, pod labels, and port. Defaults select Traefik pods on
HTTPS port 8443. Use the public Keycloak realm URL for both backend and frontend
`OIDC_AUTHORITY`. The hostname resolves to the cluster's Traefik load balancer.
This uses the existing Keycloak ingress policy without permitting direct
application access to Keycloak pods.

Set backend `OIDC_GROUPS: groups` and
`OIDC_LOGIN_ALLOWED_GROUPS: raulstechtips-system-admins` to restrict enterprise
login. The public Keycloak client uses PKCE and has no client secret. A login
group does not grant system administration: after the first enterprise login,
the local admin can enable the user's Superuser flag in Access Control.

### Generated application credentials

With `secobserve.backend.existingSecret` empty, the wrapper creates
`secobserve-secrets` containing the initial admin password, Django signing key,
and a URL-safe base64-encoded 32-byte field encryption key. Helm upgrades reuse
the existing Secret. DEV and production both generate credentials on a fresh
installation. Set `secobserve.backend.existingSecret` only when supplying an
externally managed Secret.

For an existing installation that used `secobserve-credentials`, copy its three
data fields into `secobserve-secrets` before upgrading, and give the new Secret
the Helm release ownership labels and annotations. Transfer values through
stdin, not a file. This keeps the administrator password and encryption keys
unchanged while moving to chart-managed credentials.

Argo CD renders Helm without cluster lookups. Its Application must ignore the
three generated data fields in `secobserve-secrets` and set
`RespectIgnoreDifferences=true`. This preserves the first generated values on
later syncs. Back up this Secret with the database; replacing encryption keys
can make stored encrypted fields unreadable. Changing the initial password
does not reset an existing admin account.

The wrapper and initial production deployment use `architecture: single` with
one application pod. HA is a separate, later change.

## Checks

```sh
helm dependency build charts
helm lint charts
helm lint charts -f charts/overrides.yaml
helm unittest charts
sh charts/tests/schema_test.sh
helm template secobserve charts --namespace secobserve -f charts/overrides.yaml
```

Jenkins runs chart checks and security scans, publishes the wrapper to GHCR,
and deploys PR builds to dev. Scanner report imports into SecObserve are a
separate integration.
