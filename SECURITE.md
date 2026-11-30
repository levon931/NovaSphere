# Sécurité et limites du Learner Lab

## Trajet du secret

Le référent génère deux valeurs indépendantes pour les secrets Actions APP_SECRET_DEV et APP_SECRET_PROD. Le job de chaque environnement injecte sa valeur dans TF_VAR_db_password. La variable Terraform est sensitive (masquage) et ephemeral (absence des fichiers persistés). Le fournisseur AWS la reçoit via value_wo. La valeur durable se trouve dans le SecureString /novasphere/dev/app-token ou /novasphere/prod/app-token et dans le coffre de secrets Actions. Le state conserve le chemin et la révision. Il doit rester privé même si la valeur applicative en est absente. Le plan et l'apply reçoivent le même secret éphémère. Exploiter des valeurs de démonstration indépendantes de tout système réel.

Le Launch Template transmet la région, le chemin du paramètre, le nom d'environnement, le libellé et la révision. Au démarrage, le profil d'instance permet un GetParameter avec déchiffrement. Python teste la présence d'une valeur et quitte en erreur si la valeur est vide. Avec pipefail, un échec AWS arrête aussi le script avant la création de la page et le démarrage d'Apache. Ne jamais activer le traçage shell, TF_LOG ou le mode debug AWS sur une exécution contenant les secrets.

Pour une rotation, remplacer le secret Actions de l'environnement, puis incrémenter secret_revision dans le fichier exemple concerné et fusionner via PR. Le fournisseur réécrit le paramètre sur changement de révision ; le Launch Template renouvelle les instances. Changer seulement le secret GitHub laisserait le SecureString existant en place.

## Droits et accès

Dans le lab, le profil existant LabInstanceProfile est imposé. Ses permissions peuvent dépasser les besoins de l'application. Sur compte maîtrisé, utiliser un rôle EC2 distinct par environnement, avec la relation de confiance ec2.amazonaws.com et la politique de lecture ci-dessous (remplacer le numéro de compte). Pour prod, substituer le segment /prod/. Avec une clé KMS client, ajouter kms:Decrypt sur l'ARN exact de cette clé et limiter son usage au service SSM de la région. L'agent de gestion requiert également les permissions de communication SSM, distinctes du droit applicatif. Le droit SendCommand appartient à l'opérateur.

```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Action": "ssm:GetParameter",
    "Resource": "arn:aws:ssm:us-east-1:123456789012:parameter/novasphere/dev/app-token"
  }]
}
```

Dans le Learner Lab, les trois identifiants AWS expirent à chaque session. Les jobs utilisent le lab du référent. Sur un compte classique, GitHub demande un jeton OIDC signé et STS remet des credentials temporaires après contrôle de l'audience et du sujet. Le fichier ci_oidc_compte_classique.tf.exemple illustre la confiance pour main et l'environnement prod. Pour le rendre opérationnel sur ce compte, utiliser un rôle de plan distinct et restreint pour le sujet pull_request, un rôle de livraison à privilèges bornés, id-token: write et aws-actions/configure-aws-credentials avec role-to-assume. Restreindre les branches autorisées de l'environnement prod. Dans le lab, l'exemple reste documentaire.

## Scan effectivement réalisé

Checkov 3.4.11, framework Terraform, deux racines et source du module local, sans téléchargement récursif des modules tiers. Depuis le dossier parent des deux dépôts : `checkov -d . --framework terraform --skip-download`. Résultat sur les sources livrées : **41 contrôles réussis, 16 alertes, 0 ignoré, 0 erreur de parsing**. Les occurrences répétées dans dev et prod sont comptées. Analyse statique du code propriétaire ; les dépendances téléchargées, les règles GitHub, le bucket créé par CLI et les permissions réelles du lab nécessitent des contrôles distincts.

| Contrôle | Occurrences | Traitement et risque résiduel |
|---|---:|---|
| CKV_TF_1 | 4 | Le sujet impose un tag Git pour le module et le registre pour le VPC. Les versions sont fixées. Protéger le tag du module contre le déplacement et contrôler le commit pointé. |
| CKV_AWS_394 | 2 | Tri des zones standard disponibles puis sélection de deux zones. Le lab de secours peut avoir un mappage différent. Relire le plan réseau si la liste évolue, en particulier avant une rotation de lab. |
| CKV_AWS_337 | 2 | SecureString utilise la clé de service AWS. Une clé KMS client donnerait un contrôle plus fin des autorisations et de la rotation sur compte classique. |
| CKV_AWS_260 | 1 | Entrée publique TCP 80 limitée à l'ALB, nécessaire à la lecture de la page. Le SG des instances exige le SG de l'ALB comme source. |
| CKV_AWS_150 | 1 | Protection de suppression ALB désactivée pour la destruction exigée à chaque fin de séance. La revue du plan protège contre une suppression accidentelle. |
| CKV_AWS_91 | 1 | Journaux d'accès ALB non activés. Perte de traçabilité par requête acceptée pour ce portail de démonstration. Utiliser un bucket de logs à politique dédiée en exploitation. |
| CKV_AWS_2, CKV2_AWS_20, CKV_AWS_103 | 3 | Listener HTTP sans certificat, politique TLS ni redirection. Consultation publique fictive uniquement. TLS requis pour transporter des informations personnelles ou authentifier le portail en exploitation. |
| CKV_AWS_378 | 1 | L'ALB relaie en HTTP vers les cibles ; les SG bornent les pairs. L'absence de chiffrement sur ce segment demeure une limite. |
| CKV2_AWS_28 | 1 | Absence de WAF. Le portail sert un document statique sans entrée utilisateur. Exposition aux requêtes abusives à réévaluer avant ouverture durable. |

## Sources à présenter au jury

- [Terraform · valeurs éphémères et arguments write-only](https://developer.hashicorp.com/terraform/language/manage-sensitive-data)
- [Provider AWS · SSM Parameter, version 5.100.0](https://registry.terraform.io/providers/hashicorp/aws/5.100.0/docs/resources/ssm_parameter)
- [GitHub · confiance OIDC avec AWS](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws)
- [AWS · SSM Run Command](https://docs.aws.amazon.com/systems-manager/latest/userguide/run-command.html)
