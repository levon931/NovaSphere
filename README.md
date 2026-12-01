# NovaSphere · portail de maintenance informatique

Le portail permet au support de vérifier en dev le message d'une intervention avant sa publication en prod. La page racine affiche l'édition, l'environnement et le succès de lecture du secret. Le projet vise AWS Academy Learner Lab, en us-east-1. Toutes les commandes ci-dessous sont en Bash, utilisables sous WSL sur Windows. Les commandes Git du référent ne remplacent pas les contributions individuelles.

## 1 · Préparer les accès

Installer Git, GitHub CLI (gh), AWS CLI v2, Terraform 1.11.4, jq, openssl et curl. Vérifier avec `terraform version`, `aws --version`, `gh auth login` et `gh auth status`. Le titulaire du Learner Lab ouvre sa session dans AWS Academy. Sur son poste uniquement, il copie le bloc de credentials temporaire fourni par « AWS Details → AWS CLI » dans le profil local de son choix. Pour un profil nommé, définir AWS_PROFILE. Ne pas placer ce fichier dans le projet.

```bash
export AWS_REGION=us-east-1 AWS_DEFAULT_REGION=us-east-1
aws sts get-caller-identity
# Charger le triplet temporaire du profil courant pour le script GitHub
eval "$(aws configure export-credentials --format env)"
```

Relever le compte et vérifier qu'il s'agit du lab du référent. L'équipe complète CADRAGE.md et obtient la validation pédagogique avant le premier plan. Noter la date de gel annoncée.

## 2 · Publier le module et figer sa version

Extraire le ZIP. Dans son dossier Projet, choisir l'utilisateur ou l'organisation GitHub réellement propriétaire des deux dépôts. Les commandes supposent ces noms encore disponibles.

```bash
export ORG="votre-identifiant-github"
cd terraform-aws-novasphere-web
git init -b main
git add . && git commit -m "Construire la pile web commune"
git tag -a v1.0.0 -m "Première pile web NovaSphere"
gh repo create "$ORG/terraform-aws-novasphere-web" --public --source=. --remote=origin --push
git push origin v1.0.0
cd ../NovaSphere
sed -i "s/VOTRE-ORGANISATION/$ORG/g" envs/{dev,prod}/main.tf
```

Les deux racines consomment exactement ce tag. La version du VPC vient du registre. Les fichiers .terraform.lock.hcl verrouillent le fournisseur. Ne jamais déplacer un tag publié.

## 3 · Créer le backend avant toute infrastructure

```bash
export STATE_BUCKET="novasphere-state-$(aws sts get-caller-identity --query Account --output text)-us-east-1"
bash scripts/backend.sh
aws s3api get-bucket-versioning --bucket "$STATE_BUCKET"
aws s3api get-bucket-encryption --bucket "$STATE_BUCKET"
aws s3api get-public-access-block --bucket "$STATE_BUCKET"
```

Attendre Status=Enabled, AES256 et quatre protections publiques actives. Le bucket existe avant terraform init. La clé est fixée dans backend.tf et le bucket est fourni à l'initialisation. Les deux clés partagent le bucket, chacune possède son verrou S3 natif. Conserver ce bucket entre les sessions.

## 4 · Créer le dépôt projet et protéger la livraison

```bash
git init -b main
git add . && git commit -m "Initialiser le socle et son backend partagé [skip ci]"
gh repo create "$ORG/NovaSphere" --public --source=. --remote=origin --push
gh variable set STATE_BUCKET --body "$STATE_BUCKET"
bash scripts/ci-secrets.sh
openssl rand -hex 32 | tr -d '\n' | gh secret set APP_SECRET_DEV
openssl rand -hex 32 | tr -d '\n' | gh secret set APP_SECRET_PROD
gh secret list
```

Le premier commit initialise le dépôt sans appliquer l'infrastructure. Les deux commandes openssl créent des valeurs indépendantes directement dans les secrets Actions. Les exécuter une seule fois. À chaque Start Lab, renouveler uniquement le triplet AWS à partir des nouveaux credentials, puis relancer ci-secrets.sh.

Dans GitHub, Settings → Collaborators, inviter les membres avec droit d'écriture. Dans Settings → Rules → Rulesets, créer une règle active sur main, sans acteur pouvant la contourner. Exiger une PR, une approbation indépendante, l'annulation des approbations périmées et bloquer les force-push. Après le premier run, rendre obligatoires les deux contrôles de plan dont GitHub affiche les noms. Settings → Environments → New environment → prod : ajouter les autres membres comme required reviewers, empêcher l'auto-approbation et limiter les branches de déploiement à main. Vérifier visuellement ces protections avant le merge. Le contrôle est appliqué par GitHub, le seul champ YAML environment ne suffit pas.

## 5 · Ouvrir la première pull request et lire le plan

```bash
git switch -c portail/maintenance-r2
sed -i 's/Maintenance pilote R1/Maintenance pilote R2/' envs/dev/terraform.tfvars.example
git add envs/dev/terraform.tfvars.example
git commit -m "Annoncer la maintenance pilote R2"
git push -u origin HEAD
gh pr create --base main --fill
```

Le runner initialise les deux dossiers et copie chaque fichier exemple en terraform.tfvars local. Il contrôle le format, valide le code et calcule le plan avec le secret éphémère de l'environnement. Chaque commentaire liste les adresses et actions du plan. Les valeurs d'attributs restent hors du commentaire public. Un équipier relit le code, les deux plans et approuve. Fusionner dans GitHub.

## 6 · Déployer et vérifier

Le push sur main recalcule le plan du commit fusionné et l'applique depuis release.tfplan sur le même runner. Un plan de PR peut devenir obsolète pendant la revue. Après le succès de dev, le job prod attend son relecteur. Vérifier dev, approuver dans Actions → Review deployments, puis vérifier prod. L'URL ALB figure dans les outputs du job. Vérification depuis le poste du référent :

```bash
for stage in dev prod; do
  bash scripts/init.sh "$stage"
  url=$(terraform -chdir="envs/$stage" output -raw alb_dns_name)
  group=$(terraform -chdir="envs/$stage" output -raw target_group_arn)
  aws elbv2 describe-target-health --target-group-arn "$group" \
    --query 'TargetHealthDescriptions[].[Target.Id,TargetHealth.State]' --output table
  curl -fsS --retry 12 --retry-all-errors --retry-delay 5 "http://$url/"
done
bash scripts/diagnostic-ssm.sh dev
```

Résultat attendu : deux cibles healthy pour chaque environnement, l'édition attendue et « Secret chargé : oui ». À partir du module v1.0.1, une nouvelle version du Launch Template entraîne le remplacement du groupe Auto Scaling. Terraform crée d'abord un groupe doté d'un nom unique et attend sa capacité, avec un seuil de deux cibles ELB, avant de supprimer l'ancien. Le load balancer et son groupe cible conservent leurs identifiants. Le remplacement consomme temporairement deux instances supplémentaires pour l'environnement en cours de déploiement.

## 7 · Détecter la dérive et geler

Actions → Livraison et dérive → Run workflow → main. Le job drift compare les deux environnements sans appliquer. Code 0 : aucune différence. Code 2 : écart à examiner. Code 1 : erreur technique. Un nouveau binaire AMI Amazon Linux sélectionné par most_recent peut également provoquer un changement. Avant gel, obtenir un plan vide sur les deux racines. Compléter les preuves et les fiches d'équipe par PR.

```bash
git switch main
git pull --ff-only
git tag -a rendu-final -m "Version soutenue et vérifiée"
git push origin rendu-final
```

## 8 · Détruire en fin de session

Le référent vérifie son compte et s'assure qu'aucune livraison ni approbation prod n'est en attente. Il initialise chaque racine puis vérifie le plan de destruction avant de confirmer. Terraform demande une entrée éphémère même à la destruction. Le plan de destruction ne crée ni ne met à jour de paramètre : fournir une valeur jetable générée en mémoire.

```bash
aws sts get-caller-identity
for stage in prod dev; do
  bash scripts/init.sh "$stage" || break
  TF_VAR_db_password="$(openssl rand -hex 32)" terraform -chdir="envs/$stage" destroy || break
  terraform -chdir="envs/$stage" state list
done
aws elbv2 describe-load-balancers --query 'LoadBalancers[].LoadBalancerName'
aws autoscaling describe-auto-scaling-groups --query 'AutoScalingGroups[].AutoScalingGroupName'
```

Les deux state list doivent être vides et les ressources nova-dev et nova-prod (y compris les groupes Auto Scaling portant ces préfixes) absentes. Le bucket reste disponible pour la session suivante. Pour redéployer après destruction, ouvrir et fusionner une nouvelle PR. Ne pas exécuter les deux premières commandes de création des secrets applicatifs à chaque session.

Pour comprendre les mécanismes, préparer les incidents et répartir la démo de sept minutes, lire GUIDE_MASTER_2.md. Les résultats Checkov et leur traitement figurent dans SECURITE.md.
