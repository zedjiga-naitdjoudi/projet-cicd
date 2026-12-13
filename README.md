# Projet CI/CD - Automatiser la mise en production d'une application Docker

Groupe :
- MARTIN Thomas
- BATISTA DOS SANTOS Kevin
- FIERENS Denis
- NAIT DJOUDI Zedjiga

**Application déployée :** http://51.255.170.217:8080

## Application

Petite application Node.js (sans dépendance) (pas de db pas de front) conteneurisée avec Docker.

| Route | Réponse |
|---|---|
| `GET /` | message + version déployée |
| `GET /health` | `{"status":"ok"}`, utilisé par le healthcheck Docker |

## Pipeline

```
push      → tests → build de l'image                                   (ci.yml)
tag v*    → tests → publication ghcr.io → déploiement sur le VPS        (release.yml)
```

### CI (`ci.yml`)

À chaque push : les tests sont lancés, puis l'image Docker est construite.
Si un test échoue, l'image n'est pas construite (`needs: test`).

![CI](docs/ci.png)
![CI bloquée](docs/ci-bloquee.png)

### Publication (`release.yml`)

Quand un tag `vX.Y.Z` est poussé, l'image est publiée sur le registry GitHub avec la version du tag :
`ghcr.io/zedjiga-naitdjoudi/projet-cicd:vX.Y.Z`

![Registry](docs/registry.png)

### Déploiement (`release.yml`)

Après la publication, le job `deploy` se connecte au VPS en SSH et lance `docker stack deploy` (Docker Swarm) avec la nouvelle version. Il vérifie ensuite que l'application répond avec la bonne version.

![Release](docs/release.png)

## Secrets

Aucun identifiant n'est dans le code. Ils sont stockés dans l'Environment GitHub `production`, qui n'accepte que les tags `v*` :

- `SSH_PRIVATE_KEY` : clé SSH utilisée par GitHub Actions pour se connecter au VPS
- `SSH_KNOWN_HOSTS` : empreinte du VPS

La publication sur ghcr.io utilise le `GITHUB_TOKEN` fourni automatiquement par GitHub.

![Secrets](docs/secrets.png)
![Secrets détail](docs/secrets-detail.png)

## Publier une nouvelle version

```bash
git tag v1.4.0
git push origin v1.4.0
```

Le workflow Release fait le reste : tests, publication de l'image, déploiement.

## Retour arrière

Le retour arrière est automatique avec Docker Swarm (`docker-stack.yml`) : si la nouvelle version ne passe pas le healthcheck, Swarm remet la version précédente (`failure_action: rollback`).

Test : la v1.3.0 a été publiée volontairement cassée (mauvais port). Le déploiement a échoué et l'application est restée en v1.2.0.

![Deploy KO](docs/rollback-deploy-ko.png)
![Version toujours en ligne](docs/rollback-version.png)
![Rollback Swarm](docs/rollback-swarm.png)