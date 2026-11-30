# Fiche de cadrage · séance 8

**Équipe** : à renseigner. **Membres** : à renseigner. **Référent Git** : à renseigner. **Référent AWS et titulaire du lab** : à renseigner. **Suppléant AWS** : à renseigner.

Le support informatique de NovaSphere annonce les fenêtres de maintenance sur un portail public.
Une édition pilote permet à l'équipe de relire l'annonce.
Une édition publique présente la version approuvée aux utilisateurs.
Chaque instance fournit la page racine avec l'édition et l'environnement.
L'application lit son jeton de configuration au démarrage et publie un indicateur de réussite.

**Périmètre** : deux environnements AWS us-east-1, chacun avec deux instances au minimum, un ALB et un paramètre chiffré distinct. Extension proposée : diagnostic par SSM Run Command. Préconditions : agent SSM opérationnel, profil du lab et autorisation SendCommand du référent. Les données persistantes métier, le domaine personnalisé et la NAT sortent du périmètre afin de tenir le budget et la durée de la démo.

**Validation de l'intervenant** : à recueillir avant le premier plan. **Date de gel communiquée** : à compléter.
