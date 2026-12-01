# Comprendre et défendre NovaSphere

## 1. Partir du besoin

Le service support veut relire une annonce de maintenance avant publication. Dev et prod ont donc le même mécanisme de déploiement, mais deux annonces, deux réseaux et deux secrets indépendants. Ouvre envs/dev/terraform.tfvars.example puis celui de prod. Le CIDR 10.10.0.0/16 de dev est découpé avec cidrsubnet en 10.10.0.0/24 et 10.10.1.0/24. À l'oral, explique que CIDR, environnement et édition sont des données de configuration ; les dupliquer dans le code du module introduirait deux implémentations à maintenir.

## 2. Expliquer ce que Terraform mémorise

Imagine deux membres qui fusionnent chacun un changement. Le state associe une adresse comme module.web.aws_lb.web à l'identifiant AWS réellement créé. Le verrou empêche deux écritures concurrentes sur la même clé. Le versionnement S3 conserve des versions pour une récupération contrôlée. Ces mécanismes traitent deux problèmes différents : concurrence et récupération après erreur. La séparation des clés évite qu'un plan dev gère les ressources prod. Elle ne constitue pas une isolation IAM puisque le lab utilise les mêmes identifiants.

**Démonstration.** Ouvre backend.tf dans chaque racine ; montre la seule différence de clé. Dans S3, vérifie les versions du state. Avec un verrou bloqué, vérifier d'abord les runs actifs et identifier son propriétaire. Toute intervention sur le verrou demande de prouver qu'aucun processus ne travaille encore. [Documentation du backend S3](https://developer.hashicorp.com/terraform/language/backend/s3)

## 3. Suivre une requête et un incident

Le navigateur résout le DNS de l'ALB. Le listener HTTP choisit le target group, qui transmet à une cible saine. Sur EC2, Apache lit index.html. Le SG d'entrée de l'instance référence le SG de l'ALB. Même avec l'IP publique de l'instance, une requête directe sur le port 80 n'a pas cette source. Les instances ont besoin d'atteindre SSM et les dépôts logiciels : route Internet, IP publique et sortie HTTPS le permettent sans NAT.

**Question du jury.** « L'instance est running et le site indisponible. Pourquoi ? » Running indique l'état de la VM. Lire describe-target-health, puis vérifier via SSM le service httpd et les erreurs de cloud-init. Si GetParameter échoue, le script s'arrête et le port 80 reste fermé. Une fois le délai de grâce passé, l'ASG remplace les instances jugées malsaines. Une erreur de profil sur tout le groupe se répète à chaque remplacement ; corriger la cause dans le code. [AWS · contrôles de santé de l'ASG](https://docs.aws.amazon.com/autoscaling/ec2/userguide/health-checks-overview.html)

## 4. Lire le graphe et comprendre un remplacement

Dans main.tf de la racine, module.web reçoit module.vpc.public_subnets et aws_ssm_parameter.application.name. Ces expressions créent des dépendances : Terraform attend les producteurs avant de construire les consommateurs concernés. Le module web encode le script dans le Launch Template. Une annonce modifiée produit une nouvelle version du template. L'ASG référence un numéro de version précis. Depuis le module v1.0.1, Terraform remplace le groupe quand cette version change. Le groupe de remplacement est créé avec le même groupe cible et Terraform attend sa capacité avant de supprimer l'ancien. Cette méthode utilise temporairement deux instances supplémentaires. Le Learner Lab bloque l'API StartInstanceRefresh de la version initiale.

**Question du jury.** « On renomme module.web en module.portal. » L'adresse change. Sans déclaration de déplacement, le plan peut proposer destruction et recréation. Décrire un bloc moved de module.web vers module.portal, puis relire le plan des deux environnements. [Terraform · refactoriser un module](https://developer.hashicorp.com/terraform/language/modules/develop/refactoring)

## 5. Prouver la lecture du secret

Montre successivement variables.tf, secrets.tf et bootstrap.sh. Sensitive masque la sortie utilisateur ; ephemeral exclut la valeur du plan et du state ; value_wo fournit un canal d'écriture au provider. Un numéro de révision ordinaire permet de déclencher la rotation puisque Terraform ne conserve pas de valeur pour la comparer. Le marqueur statique sur la page prouve la réussite au démarrage. Il ne mesure pas en temps réel la disponibilité de Parameter Store.

Pour le contrôle du state, exécuter la commande suivante depuis la racine du dépôt, sur le poste du référent, après déploiement. Elle vérifie les champs de valeur sur le paramètre attendu sans imprimer le state. Un résultat true constitue un contrôle ciblé ; il ne prouve pas à lui seul que toute l'histoire Git est exempte de secrets.

```bash
set -o pipefail
terraform -chdir=envs/dev state pull | jq -e '
  [.resources[] | select(.type=="aws_ssm_parameter" and .name=="application")
   | .instances[].attributes] as $p
  | ($p|length)==1 and ([$p[] | .value, .value_wo, .insecure_value]
    | all(. == null or . == ""))'
```

Vérifier également le script rendu sans y ajouter de commande d'affichage du secret. Dans GitHub, présenter les noms des secrets. Le seul flux de valeur déchiffrée au démarrage relie la CLI AWS au processus de contrôle. [Terraform · gestion des données sensibles](https://developer.hashicorp.com/terraform/language/manage-sensitive-data)

## 6. Distinguer validation, plan et application

Fmt contrôle la présentation ; validate charge les schémas des fournisseurs et vérifie la cohérence structurelle ; plan lit le state et les API pour calculer les changements ; apply exécute les actions du plan sauvegardé. Sur la PR, repérer une adresse et expliquer son action. Le merge produit un autre commit : la CI fabrique un plan pour cette révision. Le job prod est soumis à l'approbation de l'environnement GitHub. Une approbation de PR autorise la fusion du code, une approbation de déploiement autorise l'exécution du job prod. [GitHub · environnements protégés](https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments)

## 7. Diagnostiquer les pannes probables

| Observation | Première vérification | Décision |
|---|---|---|
| ExpiredToken ou InvalidClientTokenId | STS sur le poste du référent, session du lab, présence des trois secrets | Start Lab, renouveler les trois valeurs puis relancer le run |
| Erreur Git « repository not found » à init | URL des deux main.tf, visibilité du module et tag v1.0.0 | Corriger la référence dans les deux racines, vérifier git ls-remote --tags |
| Backend AccessDenied | Identité AWS, bucket et région | Vérifier que le bucket appartient au compte du référent et que la variable GitHub est exacte |
| ALB renvoie 503 | Nombre de cibles healthy, sondes, port HTTP, réussite du bootstrap | Corriger le script ou le profil, surveiller le renouvellement et les cibles |
| Prod démarre sans revue | Settings → Environments → prod → required reviewers | Corriger la protection avant la démonstration |
| SSM indique TargetNotConnected | Region, agent SSM, profil et HTTPS sortant | Attendre l'enregistrement puis vérifier l'état du managed node |
| Code 2 à la dérive | Adresse modifiée, valeurs avant/après, date de l'AMI | Qualifier la dérive ou l'évolution de l'image ; proposer une PR de correction |
| Port ajouté manuellement au SG web | Plan du SG et ses règles ingress déclarées dans le bloc inline | Le plan doit proposer de retirer la règle supplémentaire ; vérifier sur le lab avec une source limitée à l'IP de test |

## 8. Organiser la démonstration de sept minutes

Avant la soutenance, démarrer le lab, renouveler les credentials, déployer et obtenir deux cibles healthy par environnement. Préparer une PR modifiant le libellé dev, garder un run précédent dans un onglet et ouvrir les deux URL. Répartir le clavier entre les membres. Le démarrage d'EC2 et le renouvellement ne tiennent pas obligatoirement dans le temps imparti.

| Temps indicatif | Geste | Explication attendue |
|---|---|---|
| 0:00–1:15 | Ouvrir la PR et lire une ligne du plan dev ; comparer prod | Relier le changement de libellé à la nouvelle version du Launch Template |
| 1:15–2:30 | Fusionner après revue, ouvrir Actions | Suivre le plan du commit fusionné, puis l'apply de son fichier |
| 2:30–4:00 | Montrer le job prod en attente et l'approbation | Identifier le relecteur et la frontière entre les deux environnements |
| 4:00–5:30 | Ouvrir les deux URL, contrôler les cibles | Lire l'édition réellement servie et le marqueur de lecture |
| 5:30–7:00 | Exécuter diagnostic-ssm.sh, montrer le state filtré | Expliquer profil IAM, flux du secret et preuve de démarrage |

Si le run en direct continue, montrer clairement le run précédent identifié par son commit et revenir au run courant. Ne présenter comme réalisé que ce qui est observable. Répéter ensuite les questions individuelles : retrouver le fichier, expliquer le mécanisme, proposer un diagnostic.

## Vérifications réalisées avant livraison

Terraform 1.11.4 a contrôlé le format. Les deux YAML ont été lus, leurs commandes shell et les scripts ont passé le contrôle syntaxique Bash. Le template a été rendu par Terraform pour dev et prod ; six essais simulés ont couvert une valeur présente, une valeur vide et un accès refusé dans chacun des environnements. Seul le premier cas publie la page et démarre le service simulé. Un contrôle de parité a confirmé que seuls backend.tf et terraform.tfvars.example diffèrent entre les deux racines. Le scan du code figure dans SECURITE.md.

La vérification complète terraform validate a été tentée avec des copies locales des modules et le provider AWS 5.100.0. L'environnement de préparation interdit le socket local utilisé par le plugin AWS ; le contrôle des schémas n'a pas abouti. Le workflow exécute validate sur un runner GitHub avant tout plan. Le premier run réel reste nécessaire pour confirmer les permissions du lab, les schémas, les ressources et le démarrage sur EC2.
