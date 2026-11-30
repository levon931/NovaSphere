# Travailler en équipe

Chaque étudiant utilise son identité Git et travaille sur une branche du dépôt partagé. Inviter uniquement l'équipe et l'intervenant. Une PR décrit le besoin, les ressources touchées, la vérification prévue et le risque pour prod. Vérifier terraform fmt -check -recursive. Pour validate sans credentials, initialiser une copie propre avec terraform init -backend=false dans la racine concernée après publication du module.

Un autre membre relit le code et les deux plans avant fusion. Une modification après approbation exige une nouvelle revue. Réserver les déploiements au workflow main et la destruction au référent. Protéger les workflows avec le même soin que l'infrastructure : les identifiants du Learner Lab sont accessibles au code d'une branche interne. Les forks ne doivent ni exécuter les jobs AWS ni recevoir les secrets.

Le module évolue dans son dépôt, par PR et par nouveau tag sémantique. Les deux environnements adoptent le même tag dans une PR du projet. Pour le gel, utiliser le commit réellement vérifié. Un suppléant reprend dans son propre lab avec un nouveau bucket et de nouvelles sessions GitHub Actions. Conserver une trace des contributions, revues, corrections et décisions de chacun.
