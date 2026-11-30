# Architecture · NovaSphere

```mermaid
flowchart TD
  P[Pull request] --> C[Plans dev et prod]
  M[Merge main] --> D[Apply dev]
  D --> A[Approbation GitHub]
  A --> B[Apply prod]
  D --> S[(S3 state dev)]
  B --> T[(S3 state prod)]
```

```mermaid
flowchart TD
  U[Visiteur] --> L[ALB public]
  L --> X[EC2 zone A]
  L --> Y[EC2 zone B]
  X --> Q[Parameter Store]
  Y --> Q
  G[Auto Scaling Group] --> X
  G --> Y
```

Le second schéma se répète dans chaque VPC. Dev occupe 10.10.0.0/16 et prod 10.20.0.0/16. Deux /24 publics par VPC donnent une route Internet aux instances pour les paquets et SSM. Un subnet public rend la route possible ; le SG web limite les entrées aux connexions HTTP issues du SG de l'ALB. Le trafic de réponse est admis par le suivi d'état. L'ALB interroge / et retire une cible défaillante. L'ASG utilise ces contrôles et remplace les instances après le délai de grâce. Le minimum et la capacité désirée valent deux. Le maximum de trois donne une marge de capacité ; aucune politique de mise à l'échelle sur charge n'est configurée.

**Décisions.** Deux racines rendent le backend et le plan de chaque environnement explicites. Les workspaces auraient reporté le choix d'environnement sur le contexte actif de la CLI. Le module Git tagué permet une revue avant promotion. Le module VPC du registre évite de réécrire les tables de routage. Des subnets privés avec NAT isoleraient mieux les hôtes mais alourdiraient le coût horaire. Un amorçage court sur AL2023 évite la chaîne de construction d'une image personnalisée. Une nouvelle AMI ou un paquet mis à jour peut toutefois modifier le résultat au prochain lancement.

**Extension unique.** SSM Run Command vérifie le service et le marqueur applicatif sur une instance choisie dans l'ASG, sans paire de clés ni port SSH. L'opérateur conserve l'identifiant de commande pour l'audit. Les données du portail sont fictives et publiques. L'ensemble vise un lab temporaire.
