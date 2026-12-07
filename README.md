# SecObserve

This Helm wrapper installs SecObserve and a dedicated CloudNativePG cluster.
It uses upstream SecObserve chart 2.0.0, application 1.68.0, and the organization
CNPG chart. The application uses one pod with frontend and backend containers.
PostgreSQL also stores the background task queue. Redis is not required.

## Security

`activeProfile` defaults to `prod`. `global.activeProfile` takes precedence.
The production profile rejects root containers, privilege escalation, added
capabilities, disabled security contexts, and unconfined seccomp. It allows
application ingress from Traefik and egress to cluster DNS and its database.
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

Provision these Secrets in that namespace through your secret manager or stdin.
Do not put their values in this repository or temporary files:

| Secret | Required keys |
| --- | --- |
| `secobserve-credentials` | `password`, `django_secret_key`, `field_encryption_key` |
| `dev-raulstechtips-tls` | `tls.crt`, `tls.key` |

Use a strong initial admin password, a random Django secret key, and a
URL-safe base64-encoded 32-byte field encryption key. Keep these keys across
upgrades. Changing `password` does not reset an existing administrator account.
CNPG creates `secobserve-cnpg-cluster-app`; do not create this database Secret
manually.

The dev application is served at `https://secobserve.dev.raulstechtips.dev`.
Traefik sends `/api/` and `/django-static/` to port 5000 and other requests
to port 3000. Local login uses username `admin` and the initial password
from `secobserve-credentials`.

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

Production NetworkPolicy currently allows DNS and PostgreSQL only. Before
enabling OIDC, add the specific Keycloak egress rule in the production
configuration. Keycloak sign-in is not configured or tested by this dev setup.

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
