# Fiche de suivi — Groupe 6

Point d’avancement du 30 novembre 2026. Date de la séance 9 à confirmer.
Échéance de rendu : 30 novembre 2026 à 19 h, heure de Paris.

## Travaux vérifiés

| Action | Contribution constatée | Résultat et preuve |
|---|---|---|
| Publier le module Terraform | Garabet Levon | [Module public au tag v1.0.0](https://github.com/levon931/terraform-aws-novasphere-web/tree/v1.0.0), utilisé par dev et prod |
| Tester et relire la modification de l’annonce dev | Garabet Levon a ouvert la PR ; Raphael Lobo a approuvé la modification | [PR n° 1](https://github.com/levon931/NovaSphere/pull/1), deux plans réussis avant fusion |
| Déployer les environnements | Livraison automatique dans le lab de Garabet Levon après fusion, avec approbation avant prod | Workflow « Livraison et dérive » n° 1 ; 21 ressources créées dans chaque environnement |
| Contrôler les instances et le service | Garabet Levon | Deux cibles `healthy` par environnement. Sur dev, le diagnostic SSM a retourné `Success`, `active` et `Service_et_lecture_valides` |
| Vérifier la conformité au code | Garabet Levon | Workflow manuel « Livraison et dérive » n° 2 sur le commit `852080c` ; plans sans changement en dev et prod |

## Actions restantes

La répartition ci-dessous est proposée aux membres pour confirmation. Mettre à jour chaque ligne après exécution.

| Action | Responsable proposé | Critère de clôture |
|---|---|---|
| Confirmer la date de séance 9 et le statut du cadrage | Garabet Levon | Renseigner les informations communiquées par l’intervenant |
| Vérifier les preuves et répéter la démonstration | Taha Benjelloun avec Raphael Lobo et Garabet Levon | Vérifier les liens, répartir les manipulations et chronométrer les sept minutes |
| Tester la destruction et le redéploiement | Garabet Levon, accompagné de Raphael Lobo | Constater les states vides après destruction, puis vérifier les deux pages après redéploiement |
| Geler le rendu avant 19 h | Garabet Levon | Poser le tag `rendu-final` sur le commit relu et fusionné ; vérifier sa présence sur GitHub |
| Détruire les ressources facturées à la fin de la session | Garabet Levon | Vérifier la suppression des deux piles et conserver le bucket S3 de state |

## Signatures à recueillir

- Garabet Levon :
- Raphael Lobo :
- Taha Benjelloun :
