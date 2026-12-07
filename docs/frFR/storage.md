# Mémoire, stockage et nettoyage

L'archive durable utilise des chaînes compactes dans ElvUI_InspectDataDB pour les snapshots, les rapports professionnels et les métriques. Le client charge SavedVariables dans RAM et les écrit sur logout ou /reload. Le service maintient le groupe actuel et les données de premier plan décodées.  Une recherche d'archive non liée peut décoder un enregistrement à la demande sans conserver une seconde archive décodée permanente.

Les statistiques /ec comptent les caractères sauvegardés, les rapports professionnels, les mesures et la taille de charge utile emballée. Par exemple, un chiffre de charge utile de 64 KiB exclut les enregistrements de travail décodés, les tables Lua et les objets UI. Ce n'est ni une mesure complète de la mémoire, ni la taille exacte du fichier.

Effacer les données sauvegardées supprime l'engin de guilde enregistré/talents, les rapports professionnels et les scores ensemble. Les instantanés de groupe actuels demeurent disponibles.  Une capture ultérieure peut reconstruire l'archive.  Utilisez la purge lorsque vous avez l'intention de jeter les données sauvegardées partagées utilisées par les autres modules.
