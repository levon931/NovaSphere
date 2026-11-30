# Fiche de cadrage — NovaSphere

## Équipe

| Groupe 6 | Rôle |
|---|---|
| Garabet Levon (`levon931`) | Référent Git, référent AWS et titulaire du Learner Lab |
| Raphael Lobo (`Bangalito`) | Suppléant AWS |
| Taha Benjelloun | Membre de l’équipe |

## Contexte métier

Le support informatique de NovaSphere publie les fenêtres de maintenance sur un portail public.
L’équipe relit chaque annonce sur une édition pilote en développement.
Une approbation humaine autorise ensuite le déploiement en production.
La page indique l’édition et l’environnement pour que le support puisse vérifier quelle annonce est en ligne.
Au démarrage, chaque serveur lit son paramètre applicatif chiffré et affiche uniquement un indicateur de réussite.

## Périmètre et choix techniques

L’infrastructure est déployée dans le Learner Lab de Garabet Levon, en région AWS `us-east-1`.
Dev et prod utilisent le même module web versionné. Chaque environnement dispose de son propre VPC,
d’un Application Load Balancer et d’un groupe Auto Scaling d’au moins deux instances réparties sur deux zones.
Le state est stocké dans un bucket S3 partagé, avec une clé et un verrou distincts pour chaque environnement.

L’extension choisie est un diagnostic par AWS Systems Manager Run Command. Elle permet de vérifier
à distance le service Apache et la page locale. Elle nécessite un agent SSM opérationnel,
un profil IAM pour les instances et le droit d’envoyer une commande depuis le compte opérateur.

Le portail sert une annonce statique. Une base de données et un domaine personnalisé sont hors périmètre.
Les instances accèdent aux services nécessaires depuis les subnets publics, ce qui évite le coût d’une NAT Gateway.

## Suivi pédagogique

- Échéance de rendu : lundi 30 novembre 2026 à 19 h, heure de Paris.
- Validation du cadrage par l’intervenant : à confirmer.
